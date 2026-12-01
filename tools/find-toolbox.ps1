# Finds Playnite's Toolbox.exe. Dot-sourced by tools\pack.ps1 and tools\check.ps1.
#
# Playnite runs from wherever it was unpacked, so there is no one place to look. Tries, in order:
# the path given, PLAYNITE_TOOLBOX, then the usual install and portable locations. Returns the
# first that exists, or $null, and leaves the list it tried in $ToolboxCandidates; the caller
# decides whether a missing Toolbox is an error.

function Find-Toolbox([string]$Toolbox) {
    $candidates = New-Object Collections.Generic.List[string]
    if ($Toolbox) { $candidates.Add($Toolbox) }
    if ($env:PLAYNITE_TOOLBOX) { $candidates.Add($env:PLAYNITE_TOOLBOX) }
    foreach ($folder in 'C:\Games\Playnite',
                        (Join-Path $env:USERPROFILE 'Playnite'),
                        (Join-Path $env:LOCALAPPDATA 'Playnite'),
                        (Join-Path $env:ProgramFiles 'Playnite'),
                        (Join-Path ${env:ProgramFiles(x86)} 'Playnite')) {
        $candidates.Add((Join-Path $folder 'Toolbox.exe'))
    }
    $script:ToolboxCandidates = $candidates
    return $candidates | Where-Object { $_ -and (Test-Path -LiteralPath $_) } | Select-Object -First 1
}
