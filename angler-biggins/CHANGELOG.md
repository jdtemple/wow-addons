# Angler Biggins v2.4.3 (2026-12-28)

### Fixed
- **Action Button Alignment, Hover Glow & Pushed Halo (`Modules/Drawer.lua`, `LibBigginsSuite.lua v1.3.0`)**: Migrated the floating pole button and Favorite Toys Drawer buttons to the shared `LibBigginsSuite:StyleActionButton(btn)` helper, fixing right/bottom icon bleed via `TOPLEFT`-aligned native Blizzard action-bar atlases, adding a squircle-masked hover glow and bright gold click-and-hold halo with automatic `OnLeave`/`OnDragStart`/`OnHide` cleanup, and keeping `UIBiggins` flattening consistent across anchor and drawer buttons.

# Angler Biggins v2.4.2 (2026-12-28)

### Fixed
- **Minimap / Secret-String Tooltip Error (`Modules/Macro.lua`)**: Added an `issecretvalue` / `canaccessvalue` guard in `IsAnglerBigginsTooltip()` so WoW 12.x `<secret string>` tooltips (such as `SetMinimapMouseover`) return `false` immediately without throwing `attempt to compare local 'title'` Lua errors.

# Angler Biggins v2.4.1 (2026-12-28)

### Fixed
- **Options Tooltip `SetText` Error (`Core/Options.lua`)**: Added the missing `alpha = 1` argument before `wrap = true` in `GameTooltip:SetText(..., 1, 1, 1, 1, true)`, resolving `bad argument #5 to 'SetText'` Lua errors when hovering over settings with `scriptErrors` enabled.

# Angler Biggins v2.4.0 (2026-12-18)

### Added
- **Magnetic Button Snapping (Modules/Drawer.lua, LibBigginsSuite.lua v1.2.0)**: Wired `AnglerBigginsDrawerButton` to the shared **Biggins AddOns** magnetic snap engine during `Shift + Drag` (snaps cleanly to other Biggins floating buttons and visible, non-empty Blizzard action bar buttons with a `4px` gap; hold `Alt` to bypass).

# Angler Biggins v2.3.2 (2026-12-18)

### Changed
- **Unified Floating Button UX (Modules/Drawer.lua, README.md)**: Flipped the floating button to drawer-first (**Left-Click** opens the Favorite Fishing Toys drawer, **Right-Click** swaps fishing poles) and standardized moving the button to **Shift + Left-Click Drag** when unlocked.

# Angler Biggins v2.3.1 (2026-12-17)

### Changed
- **LibBigginsSuite v1.1.0 (LibBigginsSuite.lua)**: Updated embedded shared suite library with the new **Biggins AddOns** minimap button (Left-Click opens Suite Settings, Right-Click opens quick-jump menu, Drag repositions, plus **Show Minimap Button** toggle on the parent panel).

# Angler Biggins v2.3.0 (2026-12-17)

### Added
- **Floating Pole Button & Favorite Fishing Toys Drawer (`Modules/Drawer.lua`, `Core/Options.lua`)**: Added an opt-in, draggable, and lockable `45x45` floating button (`AnglerBigginsDrawerButton`) alongside the existing action bar macro option:
  - **Left-Click:** Swaps fishing poles (`Underlight Angler` <-> pinned pole).
  - **Right-Click:** Opens a compact `TooltipBackdropTemplate` drawer of your favorite reusable fishing toys (`SecureActionButtonTemplate` `type = "toy"`, with cooldown sweeps).
  - Drag fishing toys from the Toy Box onto the button (or empty-state `+` slot) to add, `Shift + Drag` in the drawer for live reordering, `Shift + Right-Click` to remove, or manage order via the **Up / Down / Remove** list in Options.
  - Configurable **Horizontal / Vertical** drawer orientation and **Drawer Background Opacity** (`0%` - `100%`) slider, with automatic combat lockdown hiding (`PLAYER_REGEN_DISABLED`).

# Angler Biggins v2.2.9 (2026-12-16)

### Fixed
- **Action Button Tooltip False Match (`Modules/Macro.lua`)**: Fixed `IsAnglerBigginsTooltip` using `TooltipDataProcessor`'s 1-based `data.id` (`1` for Character Macro #1) with `GetMacroInfo()`, which collided with Account Macro #1 (`AnglerBiggins`) and appended the pole-swap tooltip onto unrelated character macros like Plumber's `Outfit Collection`. Now resolves by tooltip title (`GetMacroIndexByName`) and exact action-slot macro matching.

# Angler Biggins v2.2.8 (2026-12-15)

### Changed
- **WoW 12.2.0 Interface Update (AnglerBiggins.toc)**: Added 120200 interface version support for World of Warcraft 12.2.0.

# Angler Biggins v2.2.7 (2026-12-12)

### Documentation
- **Changelog Date Backfill (`CHANGELOG.md`)**: Backfilled release dates across historical changelog entries from git tags.

# Angler Biggins v2.2.6 (2026-12-12)

### Fixed
- **Slash Command Help Cleanup (`AnglerBiggins.lua`)**: Updated `/anglerb ?` / `help` output to accurately state `"Show settings menu path"` instead of `"Open settings panel"` following the removal of `Settings.OpenToCategory()`.

# Angler Biggins v2.2.5 (2026-12-10)

### Fixed
- **Suite Overview Taint Fix (`LibBigginsSuite.lua`)**: Updated embedded `LibBigginsSuite` (`MINOR = 12`) to remove the **Configure** buttons (`Settings.OpenToCategory()`) from the **Biggins AddOns** overview panel, preventing `SettingsPanel` / `UIParentPanelManager` taint (`"Interface action failed because of an AddOn"`). Use the left-hand **Options -> AddOns -> Biggins AddOns** sidebar tree to select individual addons.

# Angler Biggins v2.2.4 (2026-12-09)

### Fixed
- **Slash Command Taint Fix (`AnglerBiggins.lua`, `LibBigginsSuite.lua`)**: Removed `Settings.OpenToCategory()` from `/anglerb` (plus `/biggins` and the Addon Compartment entry in `LibBigginsSuite`) so running slash commands no longer taints Blizzard's `SettingsPanel` / `UIParentPanelManager`. Settings remain accessible via **Esc -> Options -> AddOns -> Biggins AddOns -> Angler**.

# Angler Biggins v2.2.3 (2026-12-06)

### Fixed
- **Fish Form Gear-Swap Loop (`Core/State.lua`, `AnglerBiggins.lua`)**: Updated `HasSurfaceTensionBuff()` to recognize both `"Surface Tension"` (water walking) and `"Underlight Blessing"` (fish form), preventing an infinite unequip/re-equip loop while swimming or wading in fish form. Also prevented `UNIT_SPELLCAST_STOP` from forcing `isAwake = false` when the Underlight Angler buff is still active.

# Angler Biggins v2.2.2 (2026-11-27)

### Refactor
- **Architecture Modularization:** Refactored monolithic codebase into dedicated `Core/` and `Modules/` subsystems (`Core/State.lua`, `Core/Options.lua`, `Modules/Equipment.lua`, `Modules/Macro.lua`), aligning with Biggins Suite architectural standards while preserving 100% identical runtime behavior and zero combat taint.

# Angler Biggins v2.2.1 (2026-11-25)

### Polish
- **Options Slash Command Footer:** Elevated slash command documentation in the options panel with highlighted Blizzard Gold styling (`/anglerb`) to enhance visual hierarchy and readability across the Biggins Suite.

# Angler Biggins v2.2.0 (2026-11-15)

### Added & Polish
- **Mounted Rod Swapping Allowed:** Enabled manual rod swapping via the action bar button or `/anglerb swap` while mounted. Players can now freely toggle between their fishing rods while riding or flying without encountering "Cannot swap fishing poles while busy" restrictions, while automated trait activation remains cleanly suppressed until dismounted.
- **In-Tooltip "Equipped" Indicator & Action Hint:** When hovering over the Angler Biggins swap macro on any action bar, the tooltip now includes a native green `Equipped` line confirming the displayed rod is currently in use, followed by a `Click to swap to: [Other Pole]` hint showing exactly which rod will be equipped upon clicking.
- **Consistent Chat Equipment Feedback:** Updated the chat output when equipping the Underlight Angler to print `Equipped [Underlight Angler].` with a full, clickable item link, matching the format of pinned pole equipment messages.

# Angler Biggins v2.1.3

### Polish & Bug Fixes
- **Action Bar Macro as Current Gear Indicator:** The swap macro button now displays the icon and tooltip of the rod you **currently have equipped** (e.g. Sin'dorei Reeler's Rod icon when holding your pinned rod, Underlight Angler icon when holding the Underlight Angler). Clicking the button executes the swap, immediately flipping the button icon to show your newly equipped rod.
- **Fixed Zone Transition & Teleporter Macro Reset:** Resolved an issue where loading screens, zone changes, or teleporters reset the macro button to the Underlight Angler icon regardless of what was equipped. The immediate synchronous macro query on `PLAYER_ENTERING_WORLD` (which ran before WoW initialized character inventory) has been replaced with a 0.5s settle timer, and uninitialized inventory queries now safely fall back to your pinned rod instead of defaulting to the Underlight Angler.

# Angler Biggins v2.1.2 (2026-11-14)

### Architectural Streamline & Polish
- **Exclusive Surface Tension Trait Tracking:** Trait state detection (`IsUnderlightAwake`) now relies exclusively on the **`Surface Tension`** buff, the unique and sole buff responsible for water walking, fish form, swim speed, and underwater breathing. Completely removed all dependencies on the cosmetic `Fishing for Attention` (spell 394009) aura, eliminating false positives where lingering cosmetic visuals prevented dormant traits from waking up, and guaranteeing reliable trait recovery in Delves and indoor instances where cosmetic visuals are suppressed by Blizzard.

# Angler Biggins v2.1.1 (2026-11-14)

### Fixed
- **Underwater Mining & Gathering Trait Recovery:** Fixed an issue where mining or gathering nodes while submerged stripped Underlight Angler traits (`Surface Tension` and `Fishing for Attention`) without the addon waking them back up. Completion of spellcasting or gathering in water (`UNIT_SPELLCAST_STOP` / `UNIT_SPELLCAST_CHANNEL_STOP`) now re-evaluates active traits immediately and clears any stale cached awake flags, cleanly re-seating the Underlight Angler to restore water walking and fish form without requiring players to exit and re-enter the water.
- **Aura & Trait Tracking Streamlining:** Removed obsolete legacy artifact trait references (`Underlight Blessing`), aligning trait tracking strictly with the two active auras present in modern WoW: `Surface Tension` and `Fishing for Attention` (spell 394009).

# Angler Biggins v2.1.0 (2026-11-14)

### Architectural Streamline & Polish
- **Deterministic Manual Rod Swapping:** Transitioned rod swapping to a 100% manual, deterministic model via the dynamic action bar button and `/anglerb swap`. The addon will now never unexpectedly swap fishing tools out of your bags while swimming, walking on beaches, or fighting mobs. Equipment swap hitches now occur strictly and exclusively when you intentionally click your swap button.
- **Removed Lifejacket Mode:** Completely eliminated background "Lifejacket" bag-pulling automation and all associated override flags and timers (`manualPinnedActive`, `landGraceTimer`, etc.).
- **Underlight Angler Trait Management:** When the Underlight Angler is equipped in slot 28, Angler Biggins continues to manage its traits automatically: waking up dormant traits in water and seamlessly restoring fish form and `Surface Tension` whenever underwater mining or gathering temporarily overrides them.
- **Hands-Off Secondary Pole Operation:** When your pinned primary rod (or any other pole) is equipped, the addon operates in a completely passive, hands-off state, never interfering with your fishing or movement.

# Angler Biggins v2.0.6 (2026-11-14)

### Fixed
- **Shoreline Surf Manual Override Preservation:** Resolved an issue where walking out of water onto a sloped beach while holding a manually equipped pinned pole triggered an unintended swap to the Underlight Angler. Previously, the momentary instant feet touched sand cleared the manual override flag (`manualPinnedActive = false`), causing subsequent water state flickers in the shoreline surf to be treated as a brand new water entry. Added a 5-second sustained dry land grace period so emerging from the water preserves your equipped pinned rod without gear swap stutter.

# Angler Biggins v2.0.5 (2026-11-14)

### Fixed
- **Post-Combat Lifejacket Swapping & Unseat Order:** Resolved an issue where auto-equipping the Underlight Angler after combat while holding a secondary rod (such as Sin'dorei Reeler's Rod) attempted to swap the rod directly without unseating first. Because container slots are locked during single-frame cursor swaps, the secondary rod was colliding and causing activation retries. Lifejacket Mode now explicitly unseats any existing rod to bags before seating the Underlight Angler into slot 28.
- **Removed Self-Sustaining Retry Timer:** Removed a recursive deferred timer in `ActivateUnderlightAngler()` that caused repeating activation loops. Cooldown enforcement is now strictly passive.
- **Strict Server Confirmation on Equip Queue:** Updated `StepEquipSlot()` to only mark equipment swaps as complete once `GetInventoryItemID("player", 28)` is confirmed by the server, eliminating transient "Equipped Pole: None" states.

# Angler Biggins v2.0.4 (2026-11-14)

### Fixed
- **Post-Combat Underwater Lifejacket Recovery:** Resolved an issue where engaging in combat in the water while holding a pinned pole prevented Lifejacket Mode from auto-equipping the Underlight Angler after combat ended. Dropping combat (`PLAYER_REGEN_ENABLED`) while in water now automatically clears the manual pinned override and safely waits for combat lockdown to clear before activating the Underlight Angler.
- **Breath Meter Lifejacket Override:** Added an emergency guard on `MIRROR_TIMER_START` ("BREATH") so that if your breath meter begins ticking down while in water, any manual pole override is immediately cleared to auto-equip the Underlight Angler and prevent drowning.
- **Water Exit Transition Listener:** Explicitly registered and handled `MIRROR_TIMER_STOP` alongside `MOUNT_JOURNAL_USABILITY_CHANGED` to ensure responsive state evaluations when leaving the water.

# Angler Biggins v2.0.3 (2026-11-14)

### Fixed
- **Action Bar Rod Toggle Failure:** Resolved an issue where using `/anglerb swap` or the action bar toggle button failed with "Failed to equip pinned pole into fishing slot." The cursor swap logic was executing synchronously without waiting for server acknowledgment, and unseating logic previously hardcoded the Underlight Angler item ID when checking cursor contents. Both manual toggling and automatic activations now route through the unified asynchronous queue engine (`HandleQueue`), ensuring clean, collision-free slot-28 swaps.
- **Surface Tension Aura Detection:** Updated Underlight Angler trait detection to look for the real, definitive "Surface Tension" buff rather than generic cosmetic auras. In modern WoW, ordinary fishing rods grant "Fishing for Attention" (Spell 394009) while the Underlight Angler uniquely grants "Surface Tension".
- **Mining & Profession Gear Auto-Recovery:** When mining or gathering underwater, Blizzard's profession gear temporarily overrides the character model and suppresses fishing auras. Angler Biggins now automatically detects the loss of "Surface Tension" when swimming in water and triggers an instant wake cycle to dismiss mining gear and restore fish form without requiring manual slash commands or leaving the water.
- **Activation Cooldown & Retry Queue:** Added a deferred retry timer to `ActivateUnderlightAngler()` so that gathering channels finishing during the activation cooldown window are never dropped, ensuring 100% reliable wakeups upon gathering completion.
- **Telemetry & Status Display:** Updated the settings panel and `/anglerb status` command to display real-time "Surface Tension Buff" status alongside environment and equipped tool info.

# Angler Biggins v2.0.2 (2026-11-14)

### Fixed
- **Submerged Gathering & Lakebed Unseating:** Resolved an issue where gathering nodes (mining or herbing) while underwater caused fish form to temporarily pause, falsely flagging the Underlight Angler as dormant. This previously triggered an unwanted unseat cycle that failed while channeling, leaving the rod in bags.
- **Casting & Channeling Protection (`IsPlayerBusy`):** Added strict state guards preventing automatic equipment unseating and swaps while the player is actively casting or channeling (e.g. mining, herbing, or crafting).
- **Session Awakening Persistence:** Once the Underlight Angler is awakened in slot 28, it remains marked awake for the session while slotted, eliminating needless unseat/reseat loops when feet touch lakebeds.
- **Spellcast Completion Reactivity:** Added listeners for `UNIT_SPELLCAST_STOP` and `UNIT_SPELLCAST_CHANNEL_STOP` to cleanly evaluate water state and re-equip fishing gear immediately upon finishing a gather.

# Angler Biggins v2.0.1 (2026-11-14)

### Fixed
- **Settings Panel Subtitle Layout:** Added explicit width bounding and word wrapping to the options panel subtitle to prevent long descriptive text from overflowing into the suite logo icon in the top right.

# Angler Biggins v2.0.0 (2026-11-14)

### Major Release Overview
- **Dual-Rod Fishing Suite:** Upgraded Angler Biggins from a standalone Underlight Angler utility into a complete dual-rod fishing suite. Pin any high-stat primary fishing rod (such as an engineered or expansion-specific rod) and seamlessly toggle between it and the Underlight Angler.

### Added
- **Dual-Pole Pinning & Action Bar Swapping:** Added support for pinning a secondary high-stat fishing pole and toggling between it and the Underlight Angler using a dynamic action bar button.
- **Dedicated Pin Command & Settings:** Equip your desired secondary rod and use `/anglerb pin` or click [ Pin Currently Equipped Pole ] in Options -> AddOns -> Biggins AddOns -> Angler.
- **Action Bar Toggle Macro:** Added [ Put Swap Button on Cursor ] in options (and `/anglerb button`) to place a one-click toggle macro directly onto your action bars. The macro dynamically flips its icon and tooltip to show whichever pole will be equipped on the next click.
- **Manual Swap Command:** Added `/anglerb swap` to toggle between Underlight Angler and your pinned pole via slash command or keybinding.
- **Lifejacket Mode Option:** Added an explicit toggle in settings (and `/anglerb lifejacket`) to control whether the addon automatically equips the Underlight Angler when entering water while holding a secondary rod (enabled by default).
- **Native Slot 28 Container Swapping:** Replaced fragile Blizzard API calls with native 1-to-1 container-to-inventory equipment swapping (`EquipItemToFishingSlot`) to ensure fishing tools are never abandoned in bags during unseat/reseat handshakes.
- **Dungeon & Raid Setting Clarification:** Updated the in-game settings checkbox to "Enable in Dungeons & Raids (Mythic+ Excluded)" with an expanded tooltip clarifying Blizzard's equipment lockdown during timed keystones.

### Fixed
- **Cosmetic Fishing Aura False-Positive:** Resolved a bug where casting with any third-party or vendor fishing pole applied the "Fishing for Attention" cosmetic buff (Spell ID 394009), causing `IsUnderlightAwake()` to falsely flag the Underlight Angler as active while sitting unequipped in bags. Underlight Angler slot verification is now strictly enforced before aura evaluation.
- **Action Bar Macro Execution:** Updated the action bar macro to execute `/anglerb swap` directly rather than through insecure `/click` frames, ensuring reliable cross-client execution in Dragonflight and The War Within.
- **Header Font Glyph Display:** Replaced non-ASCII arrow characters in options headers with standard ASCII to prevent missing-glyph boxes (`[]`) in the game client font.

# Angler Biggins v1.1.2 (2026-11-14)

### Fixed
- **Mythic+ Challenge Mode Suppression:** Added challenge mode and difficulty guards (`C_ChallengeMode.IsChallengeModeActive()` and difficulty ID 8) to suppress automatic fishing tool unseating and reseating during timed Mythic+ runs. This prevents equipment lockdown chatter and gear swap sounds caused by Blizzard blocking item modifications during active keys, while preserving automatic fish form and water walking in raids and open-world water.

# Angler Biggins v1.1.1 (2026-11-08)

### Fixed
- **Mounted Water Entry Stutter:** Added mount state suppression guards (`IsMounted()`). Entering water or skimming water surfaces while mounted previously triggered rapid activation queue cycles because mounts naturally suppress the Underlight Angler fish form aura, causing micro-stutters and unnecessary equipment unseating.

# Angler Biggins v1.1.0 (2026-11-08)

### Breaking Changes
- **Standardized Slash Commands:** Replaced `/angb`, `/angler`, `/anglerbiggins`, and `/ab` with `/anglerb` across the addon to establish a collision-free suite namespace and prevent conflicts with other addons. Please update any macros to `/anglerb`.

### Added
- **Help Command & Alias:** Added `/anglerb help` and `/anglerb ?` slash commands with formatted in-game command documentation in chat.

# Angler Biggins v1.0.1

### Changed
- **Aura Synchronization:** Refined dual-buff state detection (`394009` and `201944`) with instant `UNIT_AURA` player event reactivity for seamless re-activation if buffs are canceled.
- **Manual Control:** Added `/angb wake` and `/angb reset` slash commands to force manual wake cycles on demand.
- **Standalone Release:** Streamlined project metadata and package documentation for standalone release.

# Angler Biggins v1.0.0 (2026-11-07)

### Added
- **Initial Release:** Complete Underlight Angler automation for World of Warcraft Retail (The War Within / Midnight).
- **Zero Bag Juggling:** Directly integrates with Fishing Profession Tool slot 28 (and main hand weapon slot 16).
- **Dragonflight Passive-Slot Wakeup:** Resolves Blizzard's dormant profession equipment trait bug cleanly when entering water.
- **Instance & Delve Resilience:** Fully supported across Dungeons, Raids, and underwater Delves without gear swapping loops.
- **Persistent Water Walking:** Never strips the rod on dry land or water surface, allowing uninterrupted water walking and fishing on water surfaces.
- **Modern Blizzard Canvas Settings:** Options -> AddOns -> Biggins AddOns -> Angler with master enable toggle, instance controls, and live telemetry diagnostics.
