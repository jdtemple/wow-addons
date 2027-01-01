# UI Biggins Changelog

## v1.9.3 (2027-01-01)
### Fixed
- **Objective Tracker Refresh Freeze (`Modules/Fonts.lua`, `UIBiggins.lua`)**: Removed the direct `ObjectiveTrackerFrame:Update()` call from `Fonts:ApplyFont()` and scoped the `ADDON_LOADED` font re-apply to `arg1 == "Blizzard_ObjectiveTracker"` instead of running on every Load-On-Demand addon, preventing taint/silent errors that could freeze the on-screen Objective Tracker until `/reload` in both Retail and Forever.

## v1.9.2 (2026-12-28)
### Fixed
- **Action Button Alignment, Hover Glow & Pushed Halo (`Modules/OutfitDrawer.lua`, `LibBigginsSuite.lua v1.3.0`)**: Migrated the Favorite Outfits anchor button and drawer buttons to the shared `LibBigginsSuite:StyleActionButton(btn)` helper, fixing right/bottom icon bleed via `TOPLEFT`-aligned native Blizzard action-bar atlases, adding a squircle-masked hover glow and bright gold click-and-hold halo with automatic `OnLeave`/`OnDragStart`/`OnHide` cleanup, and keeping `UIBiggins` flattening and cooldown sweeps consistent across anchor and drawer buttons.

## v1.9.1 (2026-12-28)
### Fixed
- **Options Tooltip `SetText` Error (`Core/Options.lua`)**: Added the missing `alpha = 1` argument before `wrap = true` in `GameTooltip:SetText(..., 1, 1, 1, 1, true)`, resolving `bad argument #5 to 'SetText'` Lua errors when hovering over settings with `scriptErrors` enabled.

## v1.9.0 (2026-12-18)
### Added
- **Magnetic Button Snapping (Modules/OutfitDrawer.lua, LibBigginsSuite.lua v1.2.0)**: Wired `UIBigginsOutfitDrawerButton` to the shared **Biggins AddOns** magnetic snap engine during `Shift + Drag` (snaps cleanly to other Biggins floating buttons and visible, non-empty Blizzard action bar buttons with a `4px` gap; hold `Alt` to bypass).

## v1.8.2 (2026-12-18)
### Changed
- **Unified Floating Button Dragging (Modules/OutfitDrawer.lua)**: Standardized moving `UIBigginsOutfitDrawerButton` to **Shift + Left-Click Drag** when unlocked (matching the rest of the suite) and updated the hover tooltip.

## v1.8.1 (2026-12-17)
### Changed
- **LibBigginsSuite v1.1.0 (LibBigginsSuite.lua)**: Updated embedded shared suite library with the new **Biggins AddOns** minimap button (Left-Click opens Suite Settings, Right-Click opens quick-jump menu, Drag repositions, plus **Show Minimap Button** toggle on the parent panel).

## v1.8.0 (2026-12-17)
### Added
- **Favorite Outfits Drawer (`Modules/OutfitDrawer.lua`, `Core/Options.lua`)**: Added an opt-in, draggable, and lockable floating button (`UIBigginsOutfitDrawerButton`) that opens a compact drawer of your per-character favorite transmog outfits:
  - Drag outfits directly from Blizzard's Transmog UI onto the floating button (or empty-state `+` slot), or click **Add Active Outfit** in Options.
  - Left-Click an outfit in the drawer to equip or toggle it anywhere out of combat via `SecureActionButtonTemplate` (`type = "outfit"`, `action = "toggle"`, `outfit-index`), with a `3s` `CooldownFrameTemplate` radial cooldown sweep on `TRANSMOG_DISPLAYED_OUTFIT_CHANGED`.
  - `Shift + Drag` in the drawer for live drag-and-drop reordering, `Shift + Right-Click` to remove, or manage order via the **Up / Down / Remove** list in Options.
  - Configurable **Horizontal / Vertical** drawer orientation and **Drawer Background Opacity** (`0%` - `100%`) slider, with automatic combat lockdown hiding (`PLAYER_REGEN_DISABLED`).

## v1.7.5 (2026-12-17)
### Changed
- **Standalone Button Skinning (`Modules/ActionBars.lua`)**: Added `SummonPetBigginsDrawerButton` to `STANDALONE_BUTTONS` so SummonPet Biggins' Pinned Pets Drawer button inherits UI Biggins' flat action bar skinning.

### Fixed
- **Unnamed Frame Nil Guard (`Modules/ActionBars.lua`)**: Guarded `btn:GetName()` in `FlattenButton` and `UpdateButtonText` so unnamed frames in `trackedButtons` cannot abort `UpdateAllText()` while dragging action bar icons.

## v1.7.4 (2026-12-15)
### Changed
- **WoW 12.2.0 Interface Update (UIBiggins.toc)**: Added 120200 interface version support for World of Warcraft 12.2.0.

## v1.7.3 (2026-12-13)
### Fixed
- **Playtime Counter Frame Layering (`Modules/NixieClock.lua`)**: Set standalone `UIBigginsStandaloneOdometerFrame` to `FrameLevel 10` with `SetToplevel(true)` when detached so it no longer interleaves with other `MEDIUM`-strata HUD widgets (such as Speed Biggins' Trip Meter).

## v1.7.2 (2026-12-13)
### Changed
- **Minimal Opt-In Defaults (`UIBiggins.lua`)**: Set `enableVolumeControl`, `enableNixieClock`, and `enableStandaloneOdometer` to `false` by default for fresh installs (existing users' SavedVariables are preserved), and changed default `volumeTheme` and `odometerTheme` to `"blizzard"` so the steampunk widgets and themes are opt-in.

## v1.7.1 (2026-12-12)
### Fixed
- **Volume Control Drum Spin Direction (`Modules/VolumeSlider.lua`)**: Volume percentage drums now roll upward when increasing volume and downward when decreasing volume or muting, with an in-flight animation guard so redundant `CVAR_UPDATE` + `RefreshDisplay` calls don't reset the spin direction.

## v1.7.0 (2026-12-12)
### Added
- **Floating Master Volume Control (`Modules/VolumeSlider.lua`, `Core/Options.lua`, `UIBiggins.lua`, `Media/volume_*.tga`)**: Added a toggleable floating Master Volume widget with a 3-digit animated rolling mechanical `%` drum readout (`0%` - `100%`), click-to-mute speaker toggle (`Sound_EnableAllSound`), mouse-wheel step adjustment (`5%` per notch, `1%` with `Shift`/`Ctrl`), live `CVAR_UPDATE` sync, two display modes (**Compact (Hover Slider)** and **Expanded Slider**), two themes (**Biggins** with custom weathered brass-and-iron chassis, steampunk speaker horn, and 12-tooth brass gear knob; **Blizzard** with native `UI-Tooltip-Border` styling), scale slider with center-anchored scaling, and position lock/reset.
- **Spell Flyout Side Labels (`Modules/ActionBars.lua`, `Core/Options.lua`, `UIBiggins.lua`)**: Added a toggleable **Show Spell Flyout Labels** option (enabled by default) rendering clean, `TooltipBackdropTemplate`-styled non-interactive side labels next to open Blizzard `SpellFlyout` buttons (Hero's Path teleports, Poisons, Skyriding, etc.) with auto-side placement. For `"Path of ..."` dungeon teleports, smartly displays the destination dungeon name instead of repeating *"Path of the..."*.
- **Edit Mode & Quick Keybind Text Reveal (`Modules/ActionBars.lua`, `Core/Options.lua`)**: When **Hide Macro Names** or **Hide Keybind Labels** are enabled, both macro names and keybind labels now automatically reveal while in **Edit Mode** or **Quick Keybind Mode**, in addition to spell/macro dragging.

### Improved
- **Taller Center Nixie Colon Tube (`Media/nixie_chassis.tga`, `Modules/NixieClock.lua`)**: Replaced the tiny center bulb on the Nixie Clock chassis with a taller, slender dark-glass colon tube and enlarged the flashing colon sprite (`26/512 x 52/218` at `y = 95/218`) so both glowing colon dots are clearly visible.
- **Scrollable Options Panel & Sticky Reload Footer (`Core/Options.lua`)**: Wrapped the UI Biggins settings panel in a native `ScrollFrameTemplate` and pinned the **Reload UI** button and reload notice to a sticky footer at the bottom of the window.

### Fixed
- **Suite Overview & Slash Command Cleanup (`LibBigginsSuite.lua`, `UIBiggins.lua`)**: Updated embedded `LibBigginsSuite` (`MINOR = 13`) to remove the **Configure** buttons (`Settings.OpenToCategory()`) from the **Biggins AddOns** overview panel (preventing `SettingsPanel` taint), rebranded **LazySpeed Biggins** -> **Speed Biggins**, updated `/uibiggins ?` help output to `"Show settings menu path"`, and fixed `/uibiggins font` option list formatting (`<default/roboto/...>`).

## v1.6.5 (2026-12-09)
### Fixed
- **Slash Command Taint Fix (`UIBiggins.lua`, `LibBigginsSuite.lua`)**: Removed `Settings.OpenToCategory()` from `/uibiggins` (plus `/biggins` and the Addon Compartment entry in `LibBigginsSuite`) so running slash commands no longer taints Blizzard's `SettingsPanel` / `UIParentPanelManager`. Settings remain accessible via **Esc -> Options -> AddOns -> Biggins AddOns -> UI**.

## v1.6.4 (2026-12-06)

### Release Tagging
* Re-released with **WoW Forever (`16001`)** CurseForge game version tagging enabled alongside Retail (`12.1.7`, `12.1.5`). Experimental WoW Forever support — please report any visual quirks with **Flatten Action Bar Buttons**!

## v1.6.3 (2026-12-06)

### WoW Forever Compatibility (Experimental)
* **WoW Forever (`16001`) Interface Support (`UIBiggins.toc`):** Added `16001` to `## Interface:` for **experimental** WoW Forever support alongside Retail (`120107`, `120105`). Fonts, Chat Box, Nixie Clock, `/played` Odometer, and Hide Macro/Keybind Text are expected to work cleanly; **Flatten Action Bar Buttons** may have minor visual quirks depending on Forever's button layering and is marked experimental while testers verify it.
* **Graceful Mask Atlas Fallback (`Core/Skinning.lua`):** Guarded `GetSquircleMaskAtlas()` with `C_Texture.GetAtlasInfo()` so missing Retail squircle mask atlases skip masking cleanly instead of applying an invalid atlas.

## v1.6.2 (2026-12-05)

### Time Played Odometer Skins, Font Inheritance & UI Polish
* **Blizzard Odometer Skin (`Modules/NixieClock.lua`, `Core/Options.lua`):**
  * Added **Odometer Style** (`Biggins` / `Blizzard`) for the Time Played Odometer, matching `LazySpeed`'s gold `UI-Tooltip-Border` and dark slate drum styling. Works both standalone and while attached to the Nixie clock baseplate.
* **Dynamic Typography (`Modules/NixieClock.lua`):**
  * Time Played Odometer numerals and separators now dynamically inherit your active **UI Biggins** font selection (falling back cleanly to Blizzard's default font).
* **Options & Addon Compartment (`Core/Options.lua`, `LibBigginsSuite.lua`):**
  * Moved the **Reload UI** button, reload notice, and slash command note below both option columns to prevent text overlap.
  * Updated `LibBigginsSuite` (`MINOR = 10`) to register **Biggins AddOns** in Blizzard's Addon Compartment dropdown.

## v1.6.1 (2026-12-05)

### Nixie Clock & Odometer Fixes
* **Screen-Edge Clamping (`Modules/NixieClock.lua`):**
  * Fixed horizontal drift when dragging the attached Nixie Clock + Odometer unit against the left or right screen edges (`standaloneFrame:SetClampedToScreen(not attached)`).

## v1.6.0 (2026-12-05)

### Time Played Odometer & Nixie Clock Polish
* **Time Played Odometer (`Modules/NixieClock.lua`, `Media/nixie_odometer_base.tga`):**
  * Added an animated mechanical Time Played counter (`DDDD:HH:MM:SS`) with smooth rolling drum wheels synced silently on login without chat spam.
  * Added two display modes (use either, both, or neither):
    * **Clock Base Overlay:** Animated Time Played counter overlaid inside a dark recessed strip on the Nixie clock baseplate.
    * **Standalone Time Played Odometer:** Separate, freely draggable and independently scalable riveted brass-and-iron 10-drum mechanical odometer.
* **Docking, Locking & Tube Refinement (`Modules/NixieClock.lua`, `Media/nixie_chassis.tga`, `Core/Options.lua`):**
  * Shortened the Nixie glass tubes in `nixie_chassis.tga` to eliminate wasted vertical space above the digits.
  * Added **Attach Odometer to Clock Base** so the 10-drum odometer docks seamlessly onto the Nixie clock baseplate, moves and scales with it as one unit, and clamps cleanly to the bottom edge of the screen.
  * Added **Lock Clock Position** and **Lock Odometer Position** checkboxes, plus wider Reset Position buttons.
  * Added Time Played to the hover tooltip.

## v1.5.0 (2026-12-04)

### Nixie Tube Clock
* **New Module (`Modules/NixieClock.lua`, `Media/nixie_chassis.tga`, `Media/nixie_digits.tga`):**
  * Added a freely draggable 4-tube Nixie Tube clock with custom brass/dark-iron housing and glowing wire-filament digit textures (`0`-`9` and pulsing `:`).
  * Automatically hides only Blizzard's stock minimap clock (`TimeManagerClockButton`) when enabled, leaving the minimap zone label (`The Bazaar`, etc.) untouched.
  * Supports 12h/24h and Server/Local time matching Blizzard's Time Manager settings, Left-Click to toggle Time Manager, and hover tooltip showing Server and Local time.
* **Options (`Core/Options.lua`):**
  * Added **Enable Nixie Tube Clock**, **Nixie Clock Scale** slider (60%-160%), and **Reset Clock Position** button.

## v1.4.2 (2026-11-29)

### Typography & Encounter Warning Fixes
* **Boss Warnings & Encounter Alerts (`Modules/Fonts.lua`):**
  * Added Blizzard's modern encounter warning Slug font objects to the typography replacement engine:
    * `SystemFont_Outline_Slug_Huge2` (Critical / High severity boss warnings)
    * `SystemFont_Huge1_Outline_Slug` (Medium severity boss warnings)
    * `SystemFont_Outline_Slug_Large2` (Minor / Low severity boss warnings)
  * Added classic and raid alert font objects:
    * `RaidWarningFont`, `RaidBossEmoteFont`, `BossBannerTitleFont`, `BossBannerSubtitleFont`, `BossEmoteNormalHuge`, `GameFontNormalHuge2`, `GameFontNormalHugeOutline`, and `GameFontNormalHuge2Outline`.
  * Added direct font string refreshing for modern encounter alert frames (`CriticalEncounterWarnings`, `MediumEncounterWarnings`, `MinorEncounterWarnings`) and legacy raid notice message slots (`RaidWarningFrame`, `RaidBossEmoteFrame`).
  * Resolves the issue where encounter alerts and boss warnings during raid and dungeon encounters (as well as Edit Mode previews) were not receiving the chosen typeface.

## v1.4.1 (2026-11-28)

### Typography & 3D World Name Fixes
* **3D World Space Overhead Names (`Modules/Fonts.lua`):**
  * Added missing Blizzard world-space font objects `SystemFont_World` and `SystemFont_World_ThickOutline` to the typography replacement registry.
  * Added `SystemFont_NamePlate_Outlined` and `SystemFont_NamePlateLevel` to complete full coverage across all Blizzard nameplate variants.
  * Added `_G.UNIT_NAME_FONT_ROMAN` alongside `_G.UNIT_NAME_FONT` so the modern engine Roman font definitions update in lockstep.
  * Resolves the issue where non-nameplate floating 3D world overhead names (such as Jeeves, minions, pets, NPCs, and friendly players without nameplate healthbars) were not receiving selected font updates or were remaining stuck on previously active monospace fonts (Fira Code).
  * Expanded system font registry coverage to include tooltip text, combat text, and specialized outline variants.
* **Clear User Notifications (`Core/Options.lua`, `UIBiggins.lua`):**
  * Updated typography settings description and reload status notices to explicitly inform users that while 2D interface text updates with `/reload`, 3D world overhead names require a character relog due to Blizzard's C++ graphics pipeline caching.

## v1.4.0 (2026-11-28)

### Chat Frame Customization & Biggins Suite Styling
* **Gold-Framed Chat Input Box (`Modules/Chat.lua`):**
  * Strips the default bulky metallic and silver border art from Blizzard's chat input edit box (`ChatFrame1EditBox` through `ChatFrame10EditBox` and temporary chat windows).
  * Wraps the active chat edit box in the signature Biggins Suite gold border (`UI-Tooltip-Border`) with dark slate background (`WHITE8x8`), visually unifying the chat input with LazySpeed, Perf Biggins, and TellMeWhen status bars.
  * Suppresses stock focus glow overlays while keeping channel text, header labels, prompts, and text cursor fully functional and legible.
  * Built-in signature styling: cleanly applied by default as part of the core UI package without cluttering your settings menu.

## v1.3.0 (2026-11-28)

### Typography & Font Additions
* **IM Fell English (`IMFellEnglish-Regular.ttf`):**
  * Added Igino Marini's distinguished 17th-century Oxford revival typeface to the global typography selector.
  * Perfect for classic fantasy aesthetics, story dialogue, immersive quest tracking, and ornate UI styling.
* **Fira Code (`FiraCode-Medium.ttf`):**
  * Added Nikita Prokopov's renowned monospaced programming typeface in medium weight.
  * Delivers razor-sharp telemetry, numeric cooldown readability, and modern technical HUD presentation.
* **Font Registry Expansion:**
  * Updated font registry and slash command options (`/uibiggins font imfell`, `/uibiggins font firacode`).
  * Updated `Fonts/LICENSE-FONTS.md` with upstream font licensing and attribution.

## v1.2.1 (2026-11-27)

### Settings & Usability
* **Context-Aware TellMeWhen Settings:** Option controls dynamically detect whether TellMeWhen is actively loaded, disabled in character select, or uninstalled, cleanly locking and dimming settings with informative status tags when unavailable.

## v1.2.0 (2026-11-27)

### Global Typography & Modern Font Replacement
* **Global Font Replacement Engine (`Modules/Fonts.lua`):**
  * Seamlessly swaps core Blizzard UI typefaces across standard interface text, system labels, numeric cooldown counts, tooltips, quests, chat, and nameplates.
  * Preserves native Blizzard font scaling, outlines, and shadow offsets for crisp rendering without layout distortion.
  * Extensible drop-in architecture: easily drop additional `.ttf` font files into `Fonts/` and register them with a single line of Lua.
* **Open-Source Font Bundling:**
  * Sourced and bundled a curated selection of open-source typefaces (Roboto, Fira Sans, Oxanium, Share Tech) alongside native Blizzard Default.
  * Included `Fonts/LICENSE-FONTS.md` citing upstream authors, licenses, and repositories.
* **Blizzard Settings Integration:**
  * Added a dedicated "Typography & Fonts" section with modern dropdown selector rendering each font choice in its respective typeface.
  * Fully integrated into the "Reset Defaults" action and UI reload warning system.
  * Added `/uibiggins font` chat commands for direct typography switching.

## v1.1.1 (2026-11-27)

### Architecture Modularization & Settings Decoupling
* **Dedicated Settings Module (`Core/Options.lua`):**
  * Extracted options panel, interactive checkboxes, opacity sliders, and reload notification logic into `Core/Options.lua` to match suite-wide architecture.
  * Streamlined `UIBiggins.lua` to serve as a focused lifecycle orchestrator and slash command router.
  * Standardized load order across the Biggins Suite: `LibBigginsSuite.lua` -> `Core\*.lua` -> `Modules\*.lua` -> `<AddonName>.lua`.

## v1.1.0 (2026-11-27)

### TellMeWhen Customization & UI Options Polish
* **Customizable Status Bar Background Opacity:**
  * Added a 1% step slider (0% - 100%, default 25%) for TellMeWhen status bar background opacity, matching LazySpeed and Perf Biggins visual styling.
  * Real-time live updates immediately apply opacity changes without requiring a UI reload.
  * Automatically dims and disables when TellMeWhen skinning is unchecked.
* **Reorganized Options Panel:**
  * Added a dedicated "TellMeWhen" parent section header.
  * Neatly indented "Skin Icons & Bars" and the new "Bar Background Opacity" slider under the TellMeWhen section.
  * Action bar options are cleanly grouped at the top.
* **Slash Commands:**
  * Added `/uibiggins opacity <0-100>` to inspect or configure TellMeWhen bar background opacity directly from chat.

## v1.0.0 (2026-11-26)

### Initial Release
* **Flatten Action Bar Buttons:**
  * Strips bulky metallic bezels, background slot art, and decorative bevels across all 8 standard action bars, pet action bar, stance bar, possess bar, extra action buttons, and spell flyouts (leaving the circular vehicle exit button untouched).
  * Preserves native icon sizing, proportions, and 45-degree chamfered squircle corners.
  * Adds a soft, subtle drop shadow strictly behind each button on the `BACKGROUND` layer matching modern Blizzard Cooldown Manager buttons.
* **Knowledge Biggins Integration:**
  * Automatically flattens the floating popup consumer button in `Knowledge Biggins`, removing the metallic bezel, expanding the icon to fill the frame, applying squircle masking, and adding matching drop shadows.
* **Skin TellMeWhen (Icons & Bars):**
  * Applies 45-degree chamfer squircle masks and soft drop shadows to square TellMeWhen icons while suppressing stock square borders.
  * Wraps TMW status bars (e.g. Rogue Energy bar) in the signature Biggins Suite gold tooltip border (`UI-Tooltip-Border`) with smooth `UI-StatusBar` fill and dark telemetry tracks (`COLOR_TRACK_BG = { 0.05, 0.05, 0.05, 0.75 }`).
  * Seamlessly covers 90-degree square corners with 45-degree chamfered corner bevels.
* **Smart Macro & Keybind Text Management:**
  * Hides macro name and keybind labels during normal gameplay for an uncluttered screen.
  * Automatically reveals text labels whenever abilities, macros, or items are dragged (`ACTIONBAR_SHOWGRID` / cursor pickup).
* **Blizzard Settings Integration:**
  * Integrated into Game Menu -> Options -> AddOns -> Biggins Suite -> UI (or `/uibiggins`).
  * Features live toggle callbacks and an explicit reload notification/button for frame-altering switches.
* **Architecture:**
  * Clean modular architecture split into `Core/Skinning.lua`, `Core/Options.lua`, `Modules/ActionBars.lua`, `Modules/TellMeWhen.lua`, and `UIBiggins.lua`.
