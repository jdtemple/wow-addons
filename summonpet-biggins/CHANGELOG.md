# SummonPet Biggins v1.7.2 (2026-12-28)

### Fixed
- **Action Button Alignment, Hover Glow & Pushed Halo (`Modules/Drawer.lua`, `LibBigginsSuite.lua v1.3.0`)**: Migrated the floating Pinned Pets anchor button and drawer buttons to the shared `LibBigginsSuite:StyleActionButton(btn)` helper, fixing right/bottom icon bleed via `TOPLEFT`-aligned native Blizzard action-bar atlases, adding a squircle-masked hover glow and bright gold click-and-hold halo with automatic `OnLeave`/`OnDragStart`/`OnHide` cleanup, and keeping `UIBiggins` flattening consistent across anchor and drawer buttons.

# SummonPet Biggins v1.7.1 (2026-12-28)

### Fixed
- **Options Tooltip `SetText` Error (`Core/Options.lua`)**: Added the missing `alpha = 1` argument before `wrap = true` in `GameTooltip:SetText(..., 1, 1, 1, 1, true)`, resolving `bad argument #5 to 'SetText'` Lua errors when hovering over settings with `scriptErrors` enabled.

# SummonPet Biggins v1.7.0 (2026-12-18)

### Added
- **Magnetic Button Snapping (Modules/Drawer.lua, LibBigginsSuite.lua v1.2.0)**: Wired `SummonPetBigginsDrawerButton` to the shared **Biggins AddOns** magnetic snap engine during `Shift + Drag` (snaps cleanly to other Biggins floating buttons and visible, non-empty Blizzard action bar buttons with a `4px` gap; hold `Alt` to bypass).

# SummonPet Biggins v1.6.5 (2026-12-18)

### Changed
- **Unified Floating Button Dragging (Modules/Drawer.lua)**: Standardized moving `SummonPetBigginsDrawerButton` to **Shift + Left-Click Drag** when unlocked (matching the rest of the suite) and updated the hover tooltip.

# SummonPet Biggins v1.6.4 (2026-12-18)

### Fixed
- **Pinned Pet Anchor Icon on Login (`Modules/Drawer.lua`, `SummonPetBiggins.lua`)**: `UpdateDrawerAnchorIcon()` now checks `db.drawerPets` for the pinned pet's cached icon before falling back to `drawerPets[1]`, and refreshes automatically on `PET_JOURNAL_LIST_UPDATE` and `COMPANION_UPDATE` (`CRITTER`), preventing the floating button from showing the first drawer pet on login when another pet is pinned.

# SummonPet Biggins v1.6.3 (2026-12-18)

### Changed
- **Options Text**: Small change to the text on the Options screen.

# SummonPet Biggins v1.6.2 (2026-12-17)

### Changed
- **LibBigginsSuite v1.1.0 (LibBigginsSuite.lua)**: Updated embedded shared suite library with the new **Biggins AddOns** minimap button (Left-Click opens Suite Settings, Right-Click opens quick-jump menu, Drag repositions, plus **Show Minimap Button** toggle on the parent panel).

# SummonPet Biggins v1.6.1 (2026-12-17)

### Fixed
- **Floating Button Layering (`Modules/Drawer.lua`)**: Set `FrameLevel 10` + `SetToplevel(true)` on `SummonPetBigginsDrawerButton` and raised it to `HIGH` strata while dragging so overlapping floating buttons no longer z-fight or interleave drop shadows.

# SummonPet Biggins v1.6.0 (2026-12-17)

### Added
- **Pinned Pets Drawer (`Modules/Drawer.lua`, `Core/Engine.lua`, `Core/Options.lua`)**: Added an opt-in, draggable, and lockable floating button (with `TooltipBackdropTemplate` drawer styling and UI Biggins action bar skinning) that opens a compact drawer of your pinned favorite pets:
  - Drag pets directly from the Pet Journal onto the floating button (or empty-state `+` slot), click **Add Current Pet** in Options, or use `/summonpetb add [name]`.
  - Left-Click a pet in the drawer to summon it immediately and pin it for auto-resummon.
  - `Shift + Drag` in the drawer for live drag-and-drop reordering, `Shift + Right-Click` to remove, or manage order via the **Up / Down / Remove** list in Options.
  - Configurable **Horizontal / Vertical** drawer orientation and **Drawer Background Opacity** (`0%` - `100%`) slider in Options.

# SummonPet Biggins v1.5.11 (2026-12-15)

### Changed
- **WoW 12.2.0 Interface Update (SummonPetBiggins.toc)**: Added 120200 interface version support for World of Warcraft 12.2.0.

# SummonPet Biggins v1.5.10 (2026-12-12)

### Fixed
- **Slash Command Help Cleanup (`SummonPetBiggins.lua`)**: Updated `/summonpetb ?` / `help` output to accurately state `"Show settings menu path"` instead of `"Open settings panel"` following the removal of `Settings.OpenToCategory()`.

# SummonPet Biggins v1.5.9 (2026-12-11)

### Fixed
- **Filter-Independent Pet Pinning (`Core/Engine.lua`)**: `FindPetByName()` (`/summonpetb pin <name>`) now uses Blizzard's direct `C_PetJournal.FindPetIDByName()` C++ lookup (ignoring all Pet Journal filters) and falls back to `C_PetJournal.SetDefaultFilters()` + `ClearSearchFilter()` for custom pet nicknames when Pet Journal filters are wiped/blank, without adding any overhead to `Summon()`.

# SummonPet Biggins v1.5.8 (2026-12-10)

### Fixed
- **Suite Overview Taint Fix (`LibBigginsSuite.lua`)**: Updated embedded `LibBigginsSuite` (`MINOR = 12`) to remove the **Configure** buttons (`Settings.OpenToCategory()`) from the **Biggins AddOns** overview panel, preventing `SettingsPanel` / `UIParentPanelManager` taint (`"Interface action failed because of an AddOn"`). Use the left-hand **Options -> AddOns -> Biggins AddOns** sidebar tree to select individual addons.

# SummonPet Biggins v1.5.7 (2026-12-09)

### Fixed
- **Slash Command Taint Fix (`Core/Options.lua`, `LibBigginsSuite.lua`)**: Removed `Settings.OpenToCategory()` from `/summonpetb` (plus `/biggins` and the Addon Compartment entry in `LibBigginsSuite`) so running slash commands no longer taints Blizzard's `SettingsPanel` / `UIParentPanelManager`. Settings remain accessible via **Esc -> Options -> AddOns -> Biggins AddOns -> SummonPet**.

# SummonPet Biggins v1.5.6 (2026-12-06)

### WoW Forever Compatibility (Experimental)
- **WoW Forever (`16001`) Support (`SummonPetBiggins.toc`, `SummonPetBiggins.lua`, `Core/Constants.lua`):** Added `16001` to `## Interface:`, guarded Retail-only event registrations (`SCENARIO_UPDATE`, `CHALLENGE_MODE_*`, `PLAYER_MOUNT_DISPLAY_CHANGED`, `ZONE_CHANGED_NEW_AREA`) with `SafeRegisterEvent`, added `C_PetJournal` availability guard in `CanSummon()`, and enabled automated WoW Forever CurseForge tagging alongside Retail (`120107`, `120105`). Experimental WoW Forever support - please report any issues!

# SummonPet Biggins v1.5.5 (2026-11-27)

### Architecture Modularization & Settings Decoupling
- **Modular File Structure:**
  - Extracted shared defaults, grace period timing constants, and state guards into `Core/Constants.lua`.
  - Extracted companion summoning, debounced safe dismissal, pet pinning, and journal search into `Core/Engine.lua`.
  - Extracted mount touchdown watcher ticker, debounce timers, and movement hooks into `Modules/Watcher.lua`.
  - Extracted Blizzard Settings options canvas and control toggles into `Core/Options.lua`.
  - Streamlined `SummonPetBiggins.lua` as lifecycle event orchestrator and slash command router.
- **Suite-Wide Architectural Consistency:**
  - Standardized load order: `LibBigginsSuite.lua` -> `Core\*.lua` -> `Modules\*.lua` -> `<AddonName>.lua`.

# SummonPet Biggins v1.5.4

### Changed
- **Mounted Summoning Stealth Warning:** Added an explicit warning to the "Summon Companion While Mounted (Ground Only)" setting tooltip informing users that this setting can disrupt stealth abilities when stealth is used immediately upon landing. The option remains disabled by default for maximum combat stability.

# SummonPet Biggins v1.5.3

### Polish
- **Options Slash Command Footer:** Elevated slash command documentation in the options panel with highlighted Blizzard Gold styling (`/summonpetb`) to enhance visual hierarchy and readability across the Biggins Suite.

# SummonPet Biggins v1.5.2

### Fixed
- **TOC Keybindings Optimization:** Removed `Bindings.xml` from the `.toc` manifest. The game client automatically loads `Bindings.xml` natively for keybindings; removing it from the `.toc` eliminates FrameXML parse warnings.

# SummonPet Biggins v1.5.1

### Fixed
- **Settings Keybinding Category Label:** Standardized the Blizzard keybindings category and header label to "SummonPet Biggins" with proper word spacing.

# SummonPet Biggins v1.5.0

### Fixed
- **Chained Spellcast and Channeling Race Conditions:** Eliminated pet summoning interruptions during rapid chained casts (e.g. repeated Fishing casts after breaking stealth). Replaced the periodic 1.0s unstealth polling loop with native, player-filtered spellcast events (`UNIT_SPELLCAST_START`, `UNIT_SPELLCAST_STOP`, `UNIT_SPELLCAST_CHANNEL_START`, `UNIT_SPELLCAST_CHANNEL_STOP`). Any active cast or channel immediately suppresses summoning, and completing a cast or channel engages an event-driven 1.5s idle debounce (`CAST_IDLE_DEBOUNCE_DELAY`). Chained casts seamlessly reset the timer before a pet can be summoned, ensuring subsequent casts are never clipped.

# SummonPet Biggins v1.4.4

### Changed
- **Tuned Debounce Timers:** Reduced `DISMOUNT_DEBOUNCE_DELAY` and `TOUCHDOWN_DEBOUNCE_DELAY` from 2.0s down to a responsive, uniform 1.0s. This cuts pet summon delay in half upon dismounting or touching down on foot, while preserving a safe 1.0s buffer to protect concurrent casts, gathering channels (mining/herbalism), and defensive buffs without risking race conditions.

# SummonPet Biggins v1.4.3

### Fixed
- **Grounded Mount Jump Flickering:** Removed `IsFalling()` from the active flight detection check (`IsInFlightActive()`). Jumping on flat ground with a Skyriding or ground mount previously triggered the flight dismissal cycle because WoW's physics engine temporarily flags jump arcs as falling, causing companion pets to despawn mid-jump and reappear seconds later. The addon now exclusively relies on genuine flight state (`isGliding == true` or `IsFlying() == true`).

# SummonPet Biggins v1.4.2

### Fixed
- **In-Flight Pet Dismissal & Stealth Protection:** Companions are now actively dismissed upon taking flight in Skyriding or steady flight (`IsInFlightActive()`). Previously, pets remained registered as active in the journal while airborne, causing `autoDismissInStealth` to fire a pet dismissal action (`C_PetJournal.SummonPetByGUID`) upon landing and stealthing simultaneously, which Blizzard's spellcast engine treated as an active player action that broke Stealth. Dismissing upon takeoff ensures 0 active pets exist when touching down, allowing seamless landing-stealth dismounts with zero stealth interruption.

# SummonPet Biggins v1.4.1

### Fixed
- **Unstealth Cast Interruption:** Added a snappy 1.0s debounced grace period (`UNSTEALTH_DEBOUNCE_DELAY = 1.0s`) and active cast/channel guards when breaking stealth. Companion pet auto-summoning will no longer interrupt active channels (such as Fishing) or spellcasts initiated from stealth.

# SummonPet Biggins v1.4.0

### Breaking Changes
- **Standardized Slash Commands:** Replaced `/togglepet` and `/spb` with `/summonpetb` across the addon to establish a collision-free suite namespace and prevent conflicts with other addons. Please update any macros to `/summonpetb`.
- **Aligned Slash Command Behavior:** The bare `/summonpetb` command now opens the settings panel in the game menu (aligning with all other addons in the Biggins suite), while `/summonpetb toggle` toggles companion auto-summoning on or off.
