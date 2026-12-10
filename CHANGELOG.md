# Changelog

The newest numbered entry must match `Version` in `theme/theme.yaml`; `tools/check.ps1` enforces it.

## 1.2.2

Released 2026-12-10.

### Added

- **Live Steam player count on Grid covers.** A pill on the hovered cover, from Steam News and Players Viewer. On by default; switch it off under Grid in ThemeModifier.
- **Info ("i") button on Grid covers.** Beside Play; opens and closes the details panel. On by default; switch it off under Grid in ThemeModifier.

### Changed

- **Centred top bar.** The view and extension buttons now sit together in the middle, with search on the left and notifications on the right.

### Fixed

- **No more dark line beside the Play button** on rounded covers with Windows display scaling.

### Removed

- **"Playing Now" in the details page stats strip.** The player count moved to the Grid cover; Universal Steam Player Count is no longer used.

All existing settings carry over.

## 1.2.1

Released 2026-12-04.

### Added

- A button under the logo in the sidebar that expands it to show the name of each extension and quick control beside its icon, and collapses it again. The sidebar starts collapsed; ThemeModifier can make it start expanded (General). It returns to that setting each time Playnite starts, because a theme cannot save the last state
- An option to show HowLongToBeat's time-to-beat bar under the stats strip, above the links: main story, main + extras and completionist as coloured segments with your play time marked on them. Off by default; switch it on under Details in ThemeModifier

### Changed

- The time-to-beat bar is no longer in the Activity tab, which now shows only when GameActivity has data for the game. A page can host the bar only once, so it moved to its own row above the links
- The title, Play button and the controls beside it start at the left, in line with the fields below, instead of being centred

## 1.2

Released 2026-11-30.

### Added

- Animated images in game descriptions, from PlayGif
- A store icon beside the Play button for each copy of a game held on several stores, from DuplicateHider. Click one to switch to that copy, double-click to launch it. A copy that is not installed is dimmed and says so in its tooltip
- Age rating in the stats strip, from Playnite's own age ratings. It replaces the age rating field under More
- Feature icons in the stats strip, from Library Management, in the icon set chosen in its settings. They follow its setting for showing them, so switching them off there removes the cell too
- A Languages tab for games Check Localizations has language data for. The README explains where to make its table taller

### Changed

- The stats strip has a row of its own under the title and actions, starts in line with the fields, and wraps onto another line when it runs out of room

### Fixed

- In Grid view, the details panel ran under the filter panel when the window was narrow, cutting off the stats, the tabs and the description. It now fits the space and wraps instead
- In Grid view with ImageRotater, a cover lost its play button and right-click menu once ImageRotater's rotating cover had taken over from Playnite's, which happens after the game is selected. The whole card now takes the pointer
- `tools\check.ps1` catches a Playnite markup extension inside a style setter, a mistake that stops the theme from loading
- `tools\pack.ps1` finds `Toolbox.exe` next to a portable Playnite instead of assuming `C:\Games\Playnite`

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
