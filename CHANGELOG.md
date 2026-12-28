# AutoSummon

## 1.3.0

A new look, shared with MilestoneKeys and ReadyCheck Loadouts. Your settings carry over. Restart the game after updating so the new fonts load.

### Added

- **Four themes:** Ice (dark), Frost (light), High contrast and Clear Sight (colorblind-safe). Auto, the default, uses Ice and switches to Clear Sight when the game's Colorblind Mode is on.
- The settings window can be resized, and it follows the game's Text Size setting.

### Changed

- The settings window has two pages, General and Appearance. Escape closes it.
- The page in the game's own Options panel is now a short one with a button that opens the settings window.
- Marked for patch 12.1.7 and 12.2.0.

### Fixed

- `/as options` opens the game's Options panel instead of failing.
- The minimap button setting takes effect at once, and a hidden button stays hidden after you log back in.
- Dragging the minimap button no longer causes an error.

## 1.2.0
- Minimap button resized to standard small circular style (20px icon, gold ring border) matching other addons.
- Added "Show minimap button" toggle in the options panel.
- Fixed widget name collision that caused the delay text box to be invisible in the WoW Options panel.
- Replaced deprecated `SUMMON_PENDING_DIALOG` / `CANCEL_SUMMON` events with `INCOMING_SUMMON_CHANGED` for Midnight compatibility.
- Settings now appear in WoW Options > AddOns tab via `Settings.RegisterCanvasLayoutCategory`.

## 1.1.0
- Added summoner and destination info in countdown message.
- Added sound alert on summon detection.
- Added cancel-on-combat and cancel-on-death options.
- Added per-character delay override (`SavedVariablesPerCharacter`).
- Added minimap button (draggable).
- Added tooltips on all settings panel options.
- Delay is now automatically capped to the remaining summon window.
- Static popup is now dismissed after accepting.
- Upgraded `ConfirmSummon()` to `C_SummonInfo.ConfirmSummon()` for Midnight compatibility.
- Expanded `/as status` to show all settings at once.

## 1.0.0
- Initial release: configurable delay, slider + text input, enable/disable toggle.
