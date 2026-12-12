# UI Biggins

**UI Biggins** is an ultra-clean, lightweight action bar and interface visual enhancer for *World of Warcraft: Midnight* and *The War Within* (with **experimental support for *World of Warcraft: Forever* (`16001`)**).

> **WoW Forever Note:** Forever (`16001`) compatibility is experimental and currently being tested. Fonts, Chat Box, Nixie Clock, `/played` Odometer, and Hide Macro/Keybind Text should work out of the box; please report any visual quirks with **Flatten Action Bar Buttons**!

Part of the **Biggins Suite**, it modernizes your default action buttons and companion addons with clean, flat chamfered geometry, soft drop shadows matching Blizzard's Cooldown Manager, signature gold telemetry status bar framing, and intelligent contextual text management.

---

## Key Features

### 1. Flatten Action Bar Buttons
* **Bulky Frame Stripping:** Strips heavy metallic bezels, background slot art, and decorative bevels across all 8 standard action bars, pet bar, stance bar, possess bar, extra action buttons, and spell flyouts (leaving the circular vehicle exit button untouched).
* **Knowledge Biggins Integration:** Automatically flattens the floating popup consumer button in `Knowledge Biggins`, harmonizing your profession consumables with your action bars.
* **45-Degree Chamfered Corners:** Preserves native icon sizing, aspect ratio, and modern 45-degree chamfered corners.
* **Soft Depth Shadows:** Adds a soft, subtle drop shadow strictly behind each button on the `BACKGROUND` layer, matching modern Blizzard Cooldown Manager aesthetics.
* **Leak-Free Safety:** Requires a clean UI reload to apply or revert, ensuring zero combat taint or frame reference leaks.

### 2. Skin TellMeWhen (Icons & Bars)
* **Square Icons:** Applies matching 45-degree chamfered masks and soft drop shadows to TellMeWhen icon groups while suppressing clunky stock square borders.
* **Telemetry Status Bars:** Wraps TMW status bars (such as Rogue Energy bars) in the signature Biggins Suite gold tooltip border (`UI-Tooltip-Border`, edgeSize 12) with a smooth `UI-StatusBar` fill texture.
* **Concealed Chamfers:** Borders cleanly sit on the outside of the bar at frame level `+2`, covering raw 90-degree square corners with 45-degree metallic corner bevels.
* **Adjustable Background Opacity:** Features a 1% step slider (0% - 100%, default 25%) with real-time live preview matching LazySpeed and Perf Biggins dark telemetry tracks over solid slate backing.

### 3. Gold-Framed Chat Input Box
* **Metallic Frame Removal:** Strips the stock bulky silver borders and metallic textures from all chat edit boxes (`ChatFrame1EditBox` through `ChatFrame10EditBox` and temporary windows).
* **Signature Suite Styling:** Wraps the active chat input in the Biggins Suite metallic gold border and dark slate backdrop, perfectly matching companion status bars (LazySpeed, Perf Biggins, TellMeWhen).

### 4. Global Typography & Modern Font Replacement
* **Zero-Allocation Font Engine:** Replaces standard Blizzard UI fonts across core interface elements, system labels, numeric cooldown counts, tooltips, quests, chat, and nameplates without layout distortion.
* **Preserves Native Hierarchy:** Retains native font sizes, outlines, and shadow offsets for crisp rendering at any UI scale.
* **Curated Open-Source Typefaces:** Includes IM Fell English, Fira Code, Roboto, Fira Sans, Oxanium, Share Tech, or Blizzard Default (completely disables font replacement).

### 5. Smart Macro Name Hiding
* **Clutter-Free Gameplay:** Macro name text labels are completely hidden during normal gameplay for a clean, minimalist HUD.
* **Instant Drag Reveal:** Automatically reveals macro labels the instant you pick up an ability, macro, or item (`ACTIONBAR_SHOWGRID` / cursor pickup) so you always know where you are placing macros.

### 6. Smart Keybind Text Hiding
* **Clean Action Slots:** Hotkey labels are hidden during normal play.
* **Dynamic Binding Assist:** Automatically reveals keybinding text whenever you drag spells or reorganize buttons, giving you immediate layout awareness.

### 7. Nixie Tube Clock & Playtime Counter
* **Custom Brass & Dark-Iron Housing:** Replaces the stock minimap clock with a freely draggable 4-tube Nixie clock featuring real glowing wire-filament digit textures (`0`-`9` and a pulsing center neon colon bulb).
* **Two Playtime Counter Modes (Use Either, Both, or Neither):**
  * **Clock Base Overlay:** Displays an animated `/played` counter directly inside the dark-iron front panel of the Nixie clock base.
  * **Standalone Playtime Counter:** A separate, freely draggable and independently scalable riveted brass-and-iron 10-drum mechanical counter (`DDDD:HH:MM:SS`) synced silently on login without chat spam.
* **Zone Label Preserved:** Automatically hides only Blizzard's stock minimap clock (`TimeManagerClockButton`) when enabled, leaving your minimap zone text untouched.
* **Time Manager Sync:** Mirrors your Blizzard Time Manager settings (Server/Local Time and 12h/24h mode), opens the Time Manager on Left-Click, and displays Server Time, Local Time, and Time Played in the hover tooltip.
* **Independent Scale & Position:** Separate scale sliders (`60%`-`160%`) and reset position buttons for both the Nixie Clock and Standalone Playtime Counter.

### 8. 100% Non-Invasive Architecture
* Does not alter Edit Mode, unit frames, nameplates, chat, CVars, or keybindings.
* Buff and debuff frames remain 100% untouched to preserve stock Blizzard dispel type color indicators (Magic blue, Curse purple, Poison green, Disease brown, Physical red).

---

## In-Game Configuration

Configure your preferences via the native Blizzard Settings panel (**Game Menu -> Options -> AddOns -> Biggins AddOns -> UI**) or use slash commands:

```
/uibiggins font imfell
/uibiggins opacity 25
/uibiggins ?
```

### Configurable Options:
1. **Flatten Action Bar Buttons:** Strips bulky metallic frames on action bars and standalone buttons (including Knowledge Biggins). *(Requires UI Reload)*
2. **Hide Macro Names:** Hides macro text labels; automatically reveals them while dragging abilities.
3. **Hide Keybind Labels:** Hides hotkey labels; automatically reveals them while dragging abilities.
4. **Typography & Fonts:** Selects global UI font: Blizzard Default, Roboto, Fira Sans, Oxanium, Share Tech, IM Fell English, Fira Code. *(Requires UI Reload)*
5. **TellMeWhen:**
   * **Skin Icons & Bars:** Applies 45-degree chamfered masks to TMW icons and signature gold tooltip borders to status bars. *(Requires UI Reload)*
   * **Bar Background Opacity:** Adjusts TellMeWhen status bar background opacity (0% - 100%, default 25%).
6. **Nixie Tube Clock & Playtime Counter:**
   * **Enable Nixie Tube Clock:** Toggles the draggable 4-tube Nixie clock and hides the stock minimap clock.
   * **Lock Clock Position:** Prevents accidental dragging of the Nixie clock.
   * **Integrate Playtime Counter into Clock Base:** Overlays the animated Playtime Counter onto the Nixie clock baseplate.
   * **Nixie Clock Scale:** Adjusts the Nixie clock size (60% - 160%, default 100%).
   * **Reset Clock Position:** Snaps the Nixie clock back to its default anchor below the minimap.
   * **Standalone Playtime Counter:** Toggles the independent, draggable 10-drum brass-and-iron playtime counter.
   * **Attach Counter to Clock Base:** Docks the 10-drum playtime counter directly onto the Nixie clock baseplate so they move and scale together as one unified unit.
   * **Lock Counter Position:** Prevents accidental dragging of the standalone playtime counter.
   * **Playtime Counter Scale:** Adjusts the standalone playtime counter size (60% - 160%, default 100%).
   * **Reset Counter Position:** Resets the standalone playtime counter position.
7. **Defaults:** Restores all settings back to default.
8. **Reload UI:** Dedicated button to immediately reload your interface and apply pending skin changes.
