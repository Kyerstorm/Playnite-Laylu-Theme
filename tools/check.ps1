# Checks the repository before a commit or a release. Run by tools\pack.ps1 and by CI.
#
#   1. every theme XAML file is well-formed;
#   2. Views\GridViewGameOverview.xaml is what tools\sync-grid-page.ps1 generates;
#   3. the version and the add-on Id agree across theme.yaml, installer.yaml, the add-on
#      manifest and CHANGELOG.md;
#   4. Playnite can read installer.yaml and the add-on manifest. Toolbox's own "verify" decides
#      when Toolbox is found (-Toolbox, PLAYNITE_TOOLBOX or the usual places). Without it, as in
#      CI, a stricter text check stands in and says so: a release still needs a Toolbox run.
#
# Exits with 1 and lists every problem found.

param([string]$Toolbox)

$ErrorActionPreference = 'Stop'

$root = Split-Path $PSScriptRoot -Parent
$theme = Join-Path $root 'theme'
$problems = New-Object Collections.Generic.List[string]

function Get-Field([string]$file, [string]$pattern, [string]$what) {
    $match = [regex]::Match([IO.File]::ReadAllText((Join-Path $root $file)), $pattern, 'Multiline')
    if (-not $match.Success) {
        $problems.Add("${file}: no $what found")
        return $null
    }
    return $match.Groups[1].Value.Trim()
}

# 1. Well-formed XAML. Build output under obj and bin is not part of the theme.
$xamlFiles = Get-ChildItem -LiteralPath $theme -Recurse -Filter *.xaml |
    Where-Object { $_.FullName -notmatch '\\(obj|bin)\\' }
foreach ($file in $xamlFiles) {
    try {
        (New-Object Xml.XmlDocument).Load($file.FullName)
    } catch {
        $problems.Add("$($file.FullName.Substring($root.Length + 1)): not well-formed. $($_.Exception.InnerException.Message)")
    }
}
Write-Host ("{0,3} XAML files parsed" -f $xamlFiles.Count)

# 1b. WPF accepts only DynamicResource, StaticResource and Binding in a Setter value. Playnite's
# own markup extensions (PluginStatus, PluginSettings, Settings) throw there, and the failure
# takes the whole theme down at load: "'PluginStatus' is not valid for Setter.Value". Cases like
# that belong in a DataTrigger, with the extension used as a Binding.
foreach ($file in $xamlFiles) {
    $text = [IO.File]::ReadAllText($file.FullName)
    foreach ($match in [regex]::Matches($text, '<Setter[^>]*Value="\{(PluginStatus|PluginSettings|Settings|ThemeOptions)\b')) {
        $line = ($text.Substring(0, $match.Index) -split "`n").Count
        $problems.Add("$($file.FullName.Substring($root.Length + 1)): line $($line) puts $($match.Groups[1].Value) in a Setter value. WPF allows only DynamicResource, StaticResource and Binding there; use a DataTrigger instead.")
    }
}

# 2. The generated grid page. Line endings are ignored: they depend on the checkout.
$gridPage = Join-Path $theme 'Views\GridViewGameOverview.xaml'
$before = [IO.File]::ReadAllBytes($gridPage)
& (Join-Path $PSScriptRoot 'sync-grid-page.ps1') *> $null
$utf8 = New-Object Text.UTF8Encoding($false)
$beforeText = $utf8.GetString($before).Replace("`r`n", "`n")
$afterText = [IO.File]::ReadAllText($gridPage).Replace("`r`n", "`n")
if ($beforeText -eq $afterText) {
    [IO.File]::WriteAllBytes($gridPage, $before)
    Write-Host '    grid page matches its source'
} else {
    $problems.Add('theme\Views\GridViewGameOverview.xaml was out of date with DetailsViewGameOverview.xaml. It has been regenerated; review and commit it.')
}

# 3. Version and Id
$version = Get-Field 'theme\theme.yaml' '^Version:\s*(\S+)' 'Version'
$id = Get-Field 'theme\theme.yaml' '^Id:\s*(\S+)' 'Id'
$packageVersion = Get-Field 'installer.yaml' '^\s*-\s*Version:\s*(\S+)' 'package Version'
$packageUrl = Get-Field 'installer.yaml' '^\s*PackageUrl:\s*(\S+)' 'PackageUrl'
$installerId = Get-Field 'installer.yaml' '^AddonId:\s*(\S+)' 'AddonId'
$manifestId = Get-Field 'manifests\Kyerstorm_Laylu.yaml' '^AddonId:\s*(\S+)' 'AddonId'
$changelogVersion = Get-Field 'CHANGELOG.md' '^## (\d\S*)' 'version heading'

if ($version -and $id) {
    if ($packageVersion -ne $version) {
        $problems.Add("installer.yaml: newest package is $packageVersion, theme.yaml says $version")
    }
    $expectedUrl = "/releases/download/v$version/${id}_$($version.Replace('.', '_')).pthm"
    if ($packageUrl -and -not $packageUrl.EndsWith($expectedUrl)) {
        $problems.Add("installer.yaml: PackageUrl should end with $expectedUrl")
    }
    foreach ($other in @(@('installer.yaml', $installerId), @('manifests\Kyerstorm_Laylu.yaml', $manifestId))) {
        if ($other[1] -and $other[1] -ne $id) {
            $problems.Add("$($other[0]): AddonId $($other[1]) is not the theme Id $id")
        }
    }
    if ($changelogVersion -and $changelogVersion -ne $version) {
        $problems.Add("CHANGELOG.md: newest entry is $changelogVersion, theme.yaml says $version")
    }
    Write-Host "    version $version"
}

# 4. Manifests Playnite can read. A list item with ": " in it, such as a changelog line, is a
# YAML mapping, not a string: Playnite then fails to read the whole installer manifest and
# nobody can install the theme. That is what went wrong in the first 1.2 manifest.
$manifests = @(@('Installer', 'installer.yaml'), @('Addon', 'manifests\Kyerstorm_Laylu.yaml'))
. (Join-Path $PSScriptRoot 'find-toolbox.ps1')
$foundToolbox = Find-Toolbox $Toolbox
if ($Toolbox -and $foundToolbox -ne $Toolbox) {
    $problems.Add("Toolbox.exe not found at $Toolbox")
}
if ($foundToolbox) {
    # The Addon check downloads the installer manifest from its InstallerManifestUrl, so it tests
    # what Playnite users get now: the installer.yaml on GitHub's main, not the local one. Run the
    # checks again after pushing a new installer.yaml.
    $before = $problems.Count
    foreach ($manifest in $manifests) {
        $output = & $foundToolbox verify $manifest[0] (Join-Path $root $manifest[1]) 2>&1 | Out-String
        if ($LASTEXITCODE -ne 0) {
            $detail = ($output -split "`r?`n" | Where-Object { $_ -and $_ -notmatch '^(Toolbox |Copyright|Verifying )' }) -join ' '
            $where = if ($manifest[0] -eq 'Addon') { ' (this reads the published installer.yaml on GitHub)' } else { '' }
            $problems.Add("$($manifest[1]): Toolbox verify failed$where. $detail")
        }
    }
    if ($problems.Count -eq $before) { Write-Host '    manifests pass Toolbox verify' }
} else {
    # Plain scalars only: no ": " or " #" inside an item, and no YAML indicator at its start
    foreach ($manifest in $manifests) {
        $lines = [IO.File]::ReadAllLines((Join-Path $root $manifest[1]))
        for ($i = 0; $i -lt $lines.Count; $i++) {
            if ($lines[$i] -match '^\s+-\s+(?!\w+:\s)(.*)$') {
                $item = $Matches[1]
                if ($item -match ':\s|:$|\s#' -or $item -match '^[\[\]{}&*!|>''"%@`,?:-]') {
                    $problems.Add("$($manifest[1]): line $($i + 1) is not a plain YAML string, so Playnite cannot read the manifest. Reword it without ': ', ' #' or a leading symbol.")
                }
            }
        }
    }
    Write-Host '    manifests checked as text (Toolbox not found; run tools\check.ps1 with Toolbox before a release)'
}

if ($problems.Count -gt 0) {
    Write-Host ''
    foreach ($problem in $problems) { Write-Host "FAILED: $problem" }
    exit 1
}
Write-Host 'All checks passed.'
# Explicit, so a caller testing $LASTEXITCODE does not read a stale or empty value
exit 0
