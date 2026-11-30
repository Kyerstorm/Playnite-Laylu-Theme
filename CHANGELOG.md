# Changelog

The newest numbered entry must match `Version` in `theme/theme.yaml`; `tools/check.ps1` enforces it.

## Unreleased

### Fixed

- The stats strip now always has a line of its own under the title and actions. In 1.2 it was still inside the title's row, so a game with only a few values (four or five cells) showed the strip beside the Play button instead of under it. It is also left-aligned now, starting where the fields column does; the left alignment in 1.2 had no effect for the same reason
- The Languages tab (Check Localizations) only appears for a game the extension has languages for. In 1.2 it keyed off the extension's setting alone, so every game without data showed an empty tab
- The age rating is shown once. 1.2 added it to the stats strip but kept Playnite's own age rating field under **More** as well; that field is gone, and the strip's cell, always in view, is the one place for it
- In Grid view, the game details panel no longer runs past the library area in a narrow window. It keeps the width saved in Playnite's settings, which is often saved with the window maximized, and in a smaller window it went on under the filter panel, cutting off the stats, the tabs and the description. It is now never wider than the area it sits in, so the stats and tabs wrap onto further lines instead

### Changed

- The DuplicateHider chip of a copy that is not installed says so in its tooltip ("Epic / Not installed"), in Playnite's own words for the user's language, so the drawn-back chip is not the only sign of it

## 1.2

Released 2026-11-08.

### Added

- Animated descriptions from PlayGif. The game description sits in a Grid inside the page's ScrollViewer, which is where PlayGif places its renderer, and PlayGif hides the plain description while its own is showing, so only one is ever on screen
- A chip per copy of a game from DuplicateHider, beside the Play button. Clicking a chip selects that copy, double-clicking launches it, and a copy that is not installed is drawn back. The chips use the theme's tone steps: nothing at rest, the hover tone under the pointer, the selected tone for the copy on screen
- An age rating in the stats strip, from Playnite's own age ratings
- Feature icons from Library Management in the stats strip, in the dark or white set chosen in that extension's settings
- A Languages tab for Check Localizations, listing the languages the game is localized in

### Changed

- The stats strip is a wrapping row under the title and actions, so the cells extensions add drop onto a further line when the strip is wider than the page

### Fixed

- `tools\check.ps1` now rejects Playnite markup extensions such as `PluginStatus` inside a `Setter` value, where WPF accepts only `DynamicResource`, `StaticResource` and `Binding`. One of those took the whole theme down at load
- `tools\pack.ps1` looks for `Toolbox.exe` next to a portable Playnite (`%USERPROFILE%\Playnite` and the usual install folders) instead of assuming `C:\Games\Playnite`

## 1.1.1

Released 2026-10-20.

### Added

- A place at the top of the game details for the Pokémon team strip from PokeTeams, an unreleased generic plugin. It shows only when PokeTeams is installed and has a team for the game, so nothing changes without it

### Fixed

- Playnite crashed on startup when the top bar auto-hide option was switched off, from ThemeModifier or by editing the theme. With the option off the top bar now stays open as intended

## 1.1

Released 2026-10-13.

### Added

- Sidebar button that clears all filters and the active filter preset. It appears only while a filter is active
- Three accent presets documented in the README: Ember, Aurora and Orchid

### Changed

- Reduce motion now also covers the trailer fade: the title strip and logo dim and return without fading
- The glow around covers follows the Accent setting; it used to stay off-white

### Fixed

- The top bar disappeared for good when Reduce motion was switched on while Playnite was running, and came back only after a restart

## 1.0.1

Released 2026-10-07.

- New Laylu logo for the window and tray icons
- Fixed the package so ThemeModifier finds the theme settings (1.0 shipped `thememodifier.yaml` under the wrong name)

## 1.0

Released 2026-10-06.

- First release: a dark, cinematic Desktop theme for Playnite 10 (Theme API 2.10.0)
