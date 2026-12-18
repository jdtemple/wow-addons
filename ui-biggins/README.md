# UI Biggins

A sleek, lightweight action bar and interface visual enhancer for *World of Warcraft: Midnight* (Patch 12.1+) and *The War Within*.

Part of the **Biggins Suite**, **UI Biggins** modernizes your default action buttons and companion addons with clean, flat chamfered geometry, soft drop shadows matching Blizzard's Cooldown Manager, signature gold telemetry status bar framing, and intelligent contextual text management.

---

## Key Features

### 1. Flatten Action Bar Buttons
* **Bulky Frame Stripping:** Strips heavy metallic bezels, background slot art, and decorative bevels across all 8 standard action bars, pet bar, stance bar, possess bar, extra action buttons, and spell flyouts (leaving the circular vehicle exit button untouched).
* **Knowledge Biggins Integration:** Automatically flattens the floating popup consumer button in **Knowledge Biggins**, harmonizing your profession consumables with your action bars.
* **45-Degree Chamfered Corners:** Preserves native icon sizing, aspect ratio, and modern 45-degree chamfered corners.
* **Soft Depth Shadows:** Adds a soft, subtle drop shadow behind each button, matching modern Blizzard Cooldown Manager aesthetics.
* **Leak-Free Safety:** Requires a clean UI reload to apply or revert, ensuring zero combat taint or frame reference leaks.

### 2. Skin TellMeWhen (Icons & Bars)
* **Square Icons:** Applies matching 45-degree chamfered masks and soft drop shadows to TellMeWhen icon groups while suppressing clunky stock square borders.
* **Telemetry Status Bars:** Wraps TMW status bars (such as Rogue Energy bars) in the signature Biggins Suite gold tooltip border with a smooth status bar fill texture.
* **Concealed Chamfers:** Borders cleanly frame the outside of the bar, covering raw 90-degree square corners with 45-degree metallic corner bevels.
* **Reveal Labels in Edit Mode & Dragging:** Macro names and keybind labels are hidden during normal gameplay and automatically reveal when dragging abilities, in Edit Mode, or in Quick Keybind Mode.
* **Spell Flyout Labels:** Displays clean, tooltip-styled side labels next to open Blizzard SpellFlyout buttons (Hero's Path dungeon teleports, Poisons, Skyriding, etc.) with smart dungeon name display.
* **Adjustable Background Opacity:** Real-time live preview matching Speed and Perf Biggins dark telemetry tracks over solid slate backing.

### 3. Gold-Framed Chat Input Box
* **Metallic Frame Removal:** Strips the stock bulky silver borders and metallic textures from all chat edit boxes (including temporary chat windows).
* **Signature Suite Styling:** Wraps the active chat input in the Biggins Suite metallic gold border and dark slate backdrop, perfectly matching the geometry, thickness, and color of companion status bars (Speed, Perf Biggins, TellMeWhen).
* **Zero Combat Overhead:** Smooth, lightweight styling with instant live toggling.

### 4. Favorite Outfits Drawer
* **Floating Transmog Switcher:** Opt-in, draggable, and lockable floating button (`UIBigginsOutfitDrawerButton`) that opens a compact drawer of your favorite transmog outfits.
* **Drag-and-Drop Management:** Drag outfits straight from the Appearances UI onto the button to add, Shift+Drag inside the drawer to reorder, Shift+Right-Click to remove, and see the 3s outfit-swap cooldown sweep right on the icons.

### 5. Global Typography & Modern Font Replacement
* **Zero-Allocation Font Engine:** Replaces standard Blizzard UI fonts across core interface elements, system labels, numeric cooldown counts, tooltips, quests, chat, and nameplates without layout distortion.
* **Preserves Native Hierarchy:** Retains native font sizes, outlines, and shadow offsets for crisp rendering at any UI scale.
* **Curated Open-Source Typefaces:** Includes IM Fell English, Fira Code, Roboto, Fira Sans, Oxanium, Share Tech, or Blizzard Default (completely disables font replacement).

### 5. Smart Macro Name Hiding
* **Clutter-Free Gameplay:** Macro name text labels are completely hidden during normal gameplay for a clean, minimalist HUD.
* **Instant Drag Reveal:** Automatically reveals macro labels the instant you pick up an ability, macro, or item so you always know where you are placing macros.

### 6. Smart Keybind Text Hiding
* **Clean Action Slots:** Hotkey labels are hidden during normal play.
* **Dynamic Binding Assist:** Automatically reveals keybinding text whenever you drag spells or reorganize buttons, giving you immediate layout awareness.

### 7. Master Volume Control, Nixie Tube Clock & Playtime Counter
* **Master Volume Control:** Toggleable floating 3-digit rolling mechanical `%` readout with click-to-mute speaker, mouse-wheel adjustment, Compact (Hover Slider) or Expanded Slider display modes, and **Biggins** or **Blizzard** themes.
* **Nixie Tube Clock:** Toggleable 4-tube Nixie clock with pulsing center neon colon bulb, Blizzard Time Manager sync, and optional integrated Playtime Counter overlay on the clock base.
* **Playtime Counter:** Toggleable 10-drum mechanical `/played` counter (`DDDD:HH:MM:SS`) with **Biggins** or **Blizzard** themes and optional clock-base docking.

### 8. 100% Non-Invasive Architecture
* Does not alter Edit Mode, unit frames, nameplates, chat, CVars, or keybindings.
* Buff and debuff frames remain 100% untouched to preserve stock Blizzard dispel type color indicators (Magic blue, Curse purple, Poison green, Disease brown, Physical red).

---

## Blizzard Settings Integration

UI Biggins integrates directly into the official game menu (`Escape -> Options -> AddOns -> Biggins AddOns -> UI`):

| Setting                        | Type     | Description                                                                                                           |
| ------------------------------ | -------- | --------------------------------------------------------------------------------------------------------------------- |
| **Flatten Action Bar Buttons** | Checkbox | Strips bulky metallic frames on action bars and standalone buttons (including Knowledge Biggins).                     |
| **Hide Macro Names**           | Checkbox | Hides macro text labels; automatically reveals them while dragging abilities, in Edit Mode, or in Quick Keybind Mode. |
| **Hide Keybind Labels**        | Checkbox | Hides hotkey labels; automatically reveals them while dragging abilities, in Edit Mode, or in Quick Keybind Mode.     |
| **Show Spell Flyout Labels**   | Checkbox | Displays clean side labels next to open SpellFlyout buttons (such as Hero's Path dungeon teleports).                  |
| **Typography & Fonts**         | Dropdown | Selects global UI font: Blizzard Default, Roboto, Fira Sans, Oxanium, Share Tech, IM Fell English, or Fira Code.      |
| **TellMeWhen**                 | Header   | Dedicated section grouping TellMeWhen visual enhancements.                                                            |
| **Skin Icons & Bars**          | Checkbox | Applies 45-degree chamfered masks to TMW icons and signature gold tooltip borders to status bars.                     |
| **Bar Background Opacity**     | Slider   | Adjusts TellMeWhen status bar background opacity.                                                                     |
| **Master Volume Control**      | Section  | Floating master volume widget (display mode, Biggins/Blizzard theme, scale, lock, and reset position).                |
| **Nixie Tube Clock**           | Section  | Draggable 4-tube Nixie clock (scale, lock, integrate Playtime Counter into clock base, and reset position).           |
| **Playtime Counter**           | Section  | Standalone 10-drum `/played` counter (attach to clock base, Biggins/Blizzard theme, scale, lock, and reset position). |
| **Defaults**                   | Button   | Restores all UI Biggins settings back to default.                                                                     |
| **Reload UI**                  | Button   | Sticky footer button to reload your interface and apply pending reload-required changes.                              |

---

## Slash Commands

Slash commands are available via `/uibiggins`:

| Command                      | Action                                                                                |
| ---------------------------- | ------------------------------------------------------------------------------------- |
| `/uibiggins`                 | Prints the Settings path (`Biggins AddOns -> UI`)                                     |
| `/uibiggins font <choice>`   | Sets global UI font (default, roboto, firasans, oxanium, sharetech, imfell, firacode) |
| `/uibiggins opacity <0-100>` | Sets TellMeWhen status bar background opacity (or shows current opacity)              |
| `/uibiggins ?`               | Displays available slash commands in chat                                             |
