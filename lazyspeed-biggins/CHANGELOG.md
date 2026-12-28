# Speed Biggins v4.6.3 (2026-12-28)

### Fixed
- **Options Tooltip `SetText` Error (`Core/Options.lua`)**: Added the missing `alpha = 1` argument before `wrap = true` in `GameTooltip:SetText(..., 1, 1, 1, 1, true)`, resolving `bad argument #5 to 'SetText'` Lua errors when hovering over settings with `scriptErrors` enabled.

# Speed Biggins v4.6.2 (2026-12-17)

### Changed
- **LibBigginsSuite v1.1.0 (LibBigginsSuite.lua)**: Updated embedded shared suite library with the new **Biggins AddOns** minimap button (Left-Click opens Suite Settings, Right-Click opens quick-jump menu, Drag repositions, plus **Show Minimap Button** toggle on the parent panel).

# Speed Biggins v4.6.1 (2026-12-15)

### Changed
- **WoW 12.2.0 Interface Update (LazySpeedBiggins.toc)**: Added 120200 interface version support for World of Warcraft 12.2.0.

# Speed Biggins v4.6.0 (2026-12-13)

### Added
- **Trip Meter Right-Click Unit Cycling (`Modules/Odometer.lua`)**: Right-click the Trip Meter widget to cycle through **Miles (`mi`)**, **Yards (`yd`)**, and **Kilometers (`km`)**, resizing 6/7 drums and syncing Options/tooltip immediately.
- **Unrolled Distance Readout & `/speedb trip` (`Modules/Odometer.lua`, `LazySpeedBiggins.lua`, `Core/Options.lua`)**: Added `/speedb trip` (and `/speedb odo`), a Trip Meter summary line to `/speedb status`, and a live `Cumulative Total` / `Trip` readout in the Trip Meter section of Options, with comma-formatted numbers at `1,000.0+` in your active unit.

### Fixed
- **Trip Meter Tooltip & Reset Rebrand (`Modules/Odometer.lua`)**: Updated the Trip Meter tooltip title (`Speed Biggins - Trip Meter`) and reset chat messages (`Speed Biggins:`) to match the rebrand.

# Speed Biggins v4.5.3 (2026-12-13)

### Fixed
- **Trip Meter Frame Layering (`Modules/Odometer.lua`)**: Set `LazySpeedBigginsOdometerFrame` to `FrameLevel 30` with `SetToplevel(true)` so it no longer interleaves with other `MEDIUM`-strata HUD widgets (such as UI Biggins' Playtime Counter).

# Speed Biggins v4.5.2 (2026-12-13)

### Changed
- **Minimal Opt-In Trip Meter Default (`Core/Constants.lua`)**: Set `enableOdometer` to `false` by default for fresh installs (preserving existing users' SavedVariables; `odometerTheme` already defaults to `"blizzard"`).

# Speed Biggins v4.5.1 (2026-12-12)

### Documentation
- **Changelog Date Backfill (`CHANGELOG.md`)**: Backfilled release dates across historical changelog entries from git tags.

# Speed Biggins v4.5.0 (2026-12-12)

### Breaking Changes
- **Replaced `/lazyspeedb` with `/speedb` (`LazySpeedBiggins.lua`, `Core/Options.lua`)**: Removed `/lazyspeedb` in favor of `/speedb` to match the **Speed Biggins** rebrand. Please update any existing macros from `/lazyspeedb` to `/speedb`.

### Changed
- **Rebranded Display Name -> `Speed Biggins` (`LazySpeedBiggins.toc`, `Core/Options.lua`, `LazySpeedBiggins.lua`, `LibBigginsSuite.lua`, `logo.jpg`)**: Updated all user-facing titles, options labels, logo artwork, chat prefixes, and suite ordering (alphabetically below `SafeRelease Biggins`) to **Speed Biggins**. Preserved folder name (`LazySpeedBiggins`) and `SavedVariables` (`LazySpeedBigginsDB`) so existing settings, positions, and odometer mileage carry over seamlessly.

### Fixed
- **Slash Command Help Cleanup (`LazySpeedBiggins.lua`)**: Updated `/speedb ?` help text to accurately state `"Show settings menu path"` instead of `"Open options menu"` following the removal of `Settings.OpenToCategory()` taint triggers.

# LazySpeed Biggins v4.4.3 (2026-12-10)

### Fixed
- **Suite Overview Taint Fix (`LibBigginsSuite.lua`)**: Updated embedded `LibBigginsSuite` (`MINOR = 12`) to remove the **Configure** buttons (`Settings.OpenToCategory()`) from the **Biggins AddOns** overview panel, preventing `SettingsPanel` / `UIParentPanelManager` taint (`"Interface action failed because of an AddOn"`). Use the left-hand **Options -> AddOns -> Biggins AddOns** sidebar tree to select individual addons.

# LazySpeed Biggins v4.4.2 (2026-12-09)

### Fixed
- **Slash Command Taint Fix (`LazySpeedBiggins.lua`, `LibBigginsSuite.lua`)**: Removed `Settings.OpenToCategory()` from `/lazyspeedb` (plus `/biggins` and the Addon Compartment entry in `LibBigginsSuite`) so running slash commands no longer taints Blizzard's `SettingsPanel` / `UIParentPanelManager`. Settings remain accessible via **Esc -> Options -> AddOns -> Biggins AddOns -> LazySpeed**.

# LazySpeed Biggins v4.4.1 (2026-12-06)

### WoW Forever Compatibility (Experimental)
- **WoW Forever (`16001`) Support (`LazySpeedBiggins.toc`, `LazySpeedBiggins.lua`):** Added `16001` to `## Interface:`, guarded Retail-only event registrations (`SPELL_UPDATE_CHARGES`, `CHALLENGE_MODE_*`, `PLAYER_MOUNT_DISPLAY_CHANGED`) with `SafeRegisterEvent`, and enabled automated WoW Forever CurseForge tagging alongside Retail (`120107`, `120105`). Experimental WoW Forever support - please report any issues!

# LazySpeed Biggins v4.4.0 (2026-12-05)

### Added
- **Character Trip Meter (`Modules/Odometer.lua`, `Media/odometer_biggins.tga`, `Media/odometer_biggins_7.tga`):**
  - Added an independent, freely draggable, lockable, and scalable mechanical Trip Meter tracking distance traveled per character (`SavedVariablesPerCharacter: LazySpeedBigginsCharDB`), integrating smoothly with `Engine.lua`'s 20 FPS loop (plus a 20 FPS fallback when the speedometer bar is hidden).
  - Dynamically switches between **6 drums (`5+1`, `00000.0`)** for Miles/Kilometers and **7 drums (`6+1`, `000000.0`)** for Yards!
  - Click the textured round red reset button to zero the Trip Meter (`Shift-Click` to also reset Cumulative Total; Left-Click the body to toggle between Trip and Cumulative).
  - Supports **two selectable themes**: **Biggins** (weathered brass & riveted dark-iron housing with inverted cream tenths wheel and textured red reset button) and **Blizzard** (native gold tooltip border & dark slate styling).
  - Supports independently selectable distance units: **Miles (`mi`)**, **Yards (`yd`, default)**, and **Kilometers (`km`)**.

# LazySpeed Biggins v4.3.2 (2026-11-27)

### Changed
- **Dynamic Bar Typography:** Status bar font strings now dynamically query active engine font configuration (`STANDARD_TEXT_FONT` / `GameFontHighlight`) on creation and layout updates, automatically inheriting global typography changes from UIBiggins or suite settings.

# LazySpeed Biggins v4.3.1 (2026-11-27)

### Refactor
- **Architecture Modularization:** Refactored monolithic codebase into dedicated `Core/` and `Modules/` subsystems (`Core/Constants.lua`, `Core/Engine.lua`, `Core/Options.lua`, `Modules/HUD.lua`), aligning with Biggins Suite architectural standards while preserving 100% identical runtime behavior and zero-allocation 20 FPS telemetry loop.

# LazySpeed Biggins v4.3.0 (2026-11-27)

### Added
- **Background Opacity Slider:** Added a dedicated 1% step slider (0% - 100%, default 25%) to customize the opacity of the dark container backdrop and depleted status bar tracks. Supports anywhere from fully transparent floating bars (showing only the gold border, active bar fill, and text) to a completely opaque dark plate.
- **New Slash Command:** Added `/lazyspeedb opacity <0-100>` (aliases `/lazyspeedb alpha`, `/lazyspeedb bg`) to configure background opacity directly from chat.

# LazySpeed Biggins v4.2.0 (2026-11-25)

### Added
- **Configurable Bar Spacing:** Added a new Bar Spacing slider (0 - 50 px, default 4 px) to adjust the distance between HUD bars in both vertical and horizontal stacking modes. Allows seamless spacing adjustment to avoid overlap with custom UI skins (such as Clockwork Biggins).
- **New Slash Command:** Added `/lazyspeedb spacing <0-50>` (alias `/lazyspeedb gap`) to adjust bar spacing directly from chat.

### Polish
- **Options Slash Command Footer:** Elevated slash command documentation in the options panel with highlighted Blizzard Gold styling (`/lazyspeedb`) to enhance visual hierarchy and readability across the Biggins Suite.

# LazySpeed Biggins v4.1.1 (2026-11-21)

### Fixed
- **Settings Panel Two-Column Layout:** Reorganized the Blizzard Settings options panel into a clean two-column grid. Visibility and behavioral checkboxes are anchored on the left column, while Stacking Mode, Speed Measurement Units, Bar Dimensions sliders, and Reset Position occupy the right column. This eliminates vertical overflow and prevents controls from bleeding past the bottom frame border.
- **Slash Commands Note Spacing:** Repositioned the slash commands footer note cleanly below the Reset Position button across the entire panel width, preventing text overlap with right-column controls.

# LazySpeed Biggins v4.1.0 (2026-11-20)

### Added
- **Hide Vigor Bar When Full:** Added a new setting to automatically hide the Skyriding Vigor bar when charges are at maximum (e.g. 6/6), collapsing the HUD to the speedometer alone. As soon as Vigor is spent (e.g. on Surge Forward or Skyward Ascent), the Vigor bar smoothly reappears and tracks recharge until full again.
- **Nested Options UI:** Nested the "Hide Vigor Bar When Full" checkbox directly as an indented child option under "Show Skyriding Vigor Bar" in the Blizzard Settings panel, dynamically dimming alongside the glow option when Vigor is disabled.
- **New Slash Command:** Added `/lazyspeedb vigorfull` (alias `/lazyspeedb hidefull`) to quickly toggle the full-charge auto-hide feature from chat.

# LazySpeed Biggins v4.0.0 (2026-11-10)

### Added
- **Skyriding Vigor HUD:** Added a dedicated second telemetry bar tracking 1-6 Surge Forward / Skyward Ascent Vigor charges with smooth fractional recharge progress and live cooldown timers.
- **Accelerated Recharge Aura Glow:** Vigor bar illuminates with an intuitive color-coded aura glow: Blue during *Thrill of the Skies*, Red during *Ground Skimming*, and Violet when both buffs are active. Displays strictly during accelerated recharge with zero glow during normal flight.
- **Dynamic Multi-Bar Stack Layout:** Integrated PerfBiggins-style stacking engine supporting Vertical (default: Speedometer above Vigor bar) and Horizontal (side-by-side) stacking modes.
- **Dynamic Single-Bar Collapse:** Vigor bar displays strictly while mounted in active Skyriding mode; collapses smoothly to a single bar with zero gaps when swimming, grounded, or in steady flight.
- **Unified Dragging:** Dragging either bar moves the entire stack as a single locked unit.
- **New Settings & Slash Commands:** Added Stacking Mode radio controls, Vigor toggle, Glow toggle, and `/lazyspeedb stack [horiz|vert]` and `/lazyspeedb vigor` slash commands.

# LazySpeed Biggins v3.9.0 (2026-11-08)

### Breaking Changes
- **Standardized Slash Commands:** Replaced `/lazyspeed` and `/lsb` with `/lazyspeedb` across the addon to establish a collision-free suite namespace and prevent conflicts with other addons. Please update any macros to `/lazyspeedb`.

### Added
- **Help Command & Alias:** Added `/lazyspeedb help` and `/lazyspeedb ?` slash commands with formatted in-game command documentation in chat.

# LazySpeed Biggins v3.8.2 (2026-11-07)

### Changed
- **Compatibility:** Updated for World of Warcraft Retail 12.1.5 and 12.1.7 compatibility.
