# AutoSummon

A World of Warcraft addon that automatically accepts summon requests after a configurable countdown. Never miss a summon while tabbed out, and never get yanked into a fight you didn't mean to join.

**Author:** icey2488  
**Interface:** 12.1.7 and 12.2.0 (Midnight)  
**Version:** 1.2.1

---

## Installation

1. Download and extract the zip.
2. Copy the `AutoSummon` folder into:
   ```
   World of Warcraft/_retail_/Interface/AddOns/
   ```
3. Restart the game or type `/reload` if it is already running.

---

## Features

- **Configurable delay** — waits a set number of seconds before accepting, giving you time to cancel if needed.
- **Slider + text input** — set your delay by dragging or typing, whichever you prefer.
- **Summoner and destination info** — prints who is summoning you and to which zone the moment it is detected, so you can confirm it is intentional before the timer fires.
- **Sound alert** — plays the Ready Check sound on summon detection so you hear it even if you are tabbed out.
- **Cancel on combat** — automatically aborts a pending acceptance if you enter combat before the countdown finishes.
- **Cancel on death** — automatically aborts a pending acceptance if you die before the countdown finishes.
- **Summon expiry handling** — if the summon expires or is cancelled on the other end, the countdown is cleaned up immediately.
- **Delay capped to summon time** — if your configured delay is longer than the remaining summon window, it is automatically shortened so the accept always fires in time.
- **Per-character delay override** — set a different delay per character while keeping a global default for the rest of your roster.
- **Minimap button** — small circular icon on the minimap edge; click to open settings, drag to reposition. Can be hidden on the Appearance page.
- **WoW Options integration** — has a page in the AddOns tab of the game's Options panel (ESC → Options → AddOns) with a button that opens the settings.
- **Themes** — Ice, Frost, High contrast and Clear Sight (colorblind-safe), or Auto to follow the game's Colorblind Mode. Shared with ReadyCheck Loadouts and MilestoneKeys.
- **Slash commands** — full control from the chat box if you prefer.

---

## Options Panel

Open with `/as` or click the minimap button. The game's own Options panel also has a button for it.

| Option | Description |
|---|---|
| **Delay before accepting** | Seconds to wait before accepting (0–60). 0 accepts instantly. |
| **Separate delay for this character** | When on, this character uses its own delay value instead of the global one. Useful for alts with different playstyles. |
| **Enable AutoSummon** | Master switch. Turn it off to disable all auto-accepting without changing other settings. |
| **Play a sound** | Plays the Ready Check sound when a summon is detected. |
| **Show who and where in chat** | Prints the caster's name and target zone in the countdown chat message. |
| **If you enter combat** | Aborts the countdown when you pull a mob or get attacked. |
| **If you die** | Aborts the countdown if you die before it finishes. |
| **Theme** | Ice, Frost, High contrast, Clear Sight, or Auto. |
| **Show the minimap button** | Shows or hides the AutoSummon icon on the minimap edge. |

---

## Slash Commands

Both `/autosummon` and `/as` work.

| Command | Effect |
|---|---|
| `/as` | Toggle the standalone settings window. |
| `/as options` | Open the WoW Options panel directly to the AutoSummon AddOns tab. |
| `/as delay <N>` | Set delay to N seconds (0–60). |
| `/as enable` | Enable the addon. |
| `/as disable` | Disable the addon. |
| `/as cancel` | Cancel a currently running countdown. |
| `/as status` | Print all current settings to chat. |

---

## How It Works

When an `INCOMING_SUMMON_CHANGED` event fires, AutoSummon:

1. Calls `C_SummonInfo.GetSummonConfirmTimeLeft()` to determine if a new summon just arrived (time > 0) or if one expired/was cancelled (time == 0).
2. Caps your configured delay to the remaining summon window so the accept always fires in time.
3. Optionally plays a sound and prints the summoner's name and destination zone.
4. Starts a countdown ticker that prints remaining seconds to chat each second.
5. Calls `C_SummonInfo.ConfirmSummon()` when the timer expires and hides the static popup so it does not linger on screen.

If combat, death, or manual cancellation occurs before the countdown finishes, the timers are cancelled cleanly.

---

## Changelog

### 1.2.1
- TOC now lists both 12.1.7 (`120107`) and 12.2.0 (`120200`), so the addon loads without the out-of-date flag on live and on patch 12.2.
- New look, shared with ReadyCheck Loadouts and MilestoneKeys, with four themes (Ice, Frost, High contrast, Clear Sight) and Auto, which follows the game's Colorblind Mode. All settings carry over.
- The settings window has two pages, General and Appearance, can be resized, closes with Escape and follows the game's Text Size setting. The page in the game's own Options panel is now a short one with a button that opens it.
- Fixed `/as options`, which failed instead of opening the Options panel.
- Fixed the minimap button toggle: it takes effect at once, and a hidden button stays hidden after you log back in.
- Fixed an error when dragging the minimap button.

### 1.2.0
- Minimap button resized to standard small circular style (20px icon, gold ring border) matching other addons.
- Added "Show minimap button" toggle in the options panel.
- Fixed widget name collision that caused the delay text box to be invisible in the WoW Options panel.
- Replaced deprecated `SUMMON_PENDING_DIALOG` / `CANCEL_SUMMON` events with `INCOMING_SUMMON_CHANGED` for Midnight compatibility.
- Settings now appear in WoW Options > AddOns tab via `Settings.RegisterCanvasLayoutCategory`.

### 1.1.0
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

### 1.0.0
- Initial release: configurable delay, slider + text input, enable/disable toggle.

---

## Credits

The fonts in `Libs/IcehunterTheme-1.0/Fonts` (Geist, Geist Mono and Fraunces) are under the SIL Open Font License; the license texts are next to them.
