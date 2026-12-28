# Knowledge Biggins v2.10.0 (2026-12-28)

### Added
- **Professions Drawer Background Opacity (`Modules/ProfessionDrawer.lua`, `Core/Options.lua`, `KnowledgeBiggins.lua`)**: Added a **Drawer Background Opacity** (`0%` - `100%`, default `45%`) slider in Settings right below **Professions Drawer Orientation** to match `Angler`, `SummonPet`, and `UI Outfits`.

### Changed
- **Unified Professions Drawer Styling (`Modules/ProfessionDrawer.lua`)**: Upgraded the Professions Drawer from `BackdropTemplate` (`0.94` opacity, `36x36` buttons, `8px` padding) to Blizzard's `TooltipBackdropTemplate` (`GAME_TOOLTIP_BACKDROP_STYLE_DEFAULT`, `0.45` default opacity, `38x38` buttons, `4px` gap, `6px` padding) so all four Biggins drawers match seamlessly.

# Knowledge Biggins v2.9.2 (2026-12-28)

### Fixed
- **Action Button Alignment, Hover Glow & Pushed Halo (`Modules/Button.lua`, `Modules/ProfessionDrawer.lua`, `LibBigginsSuite.lua v1.3.0`)**: Migrated the floating button and Professions Drawer buttons to the shared `LibBigginsSuite:StyleActionButton(btn)` helper, fixing right/bottom icon bleed via `TOPLEFT`-aligned native Blizzard action-bar atlases, adding a squircle-masked hover glow and bright gold click-and-hold halo with automatic `OnLeave`/`OnDragStart`/`OnHide` cleanup, and applying `UIBiggins` flattening consistently across both the anchor and drawer buttons.

# Knowledge Biggins v2.9.1 (2026-12-28)

### Fixed
- **Options Tooltip `SetText` Error (`Core/Options.lua`, `Modules/BlockList.lua`)**: Added the missing `alpha = 1` argument before `wrap = true` in `GameTooltip:SetText(..., 1, 1, 1, 1, true)`, resolving `bad argument #5 to 'SetText'` Lua errors when hovering over settings with `scriptErrors` enabled.

# Knowledge Biggins v2.9.0 (2026-12-27)

### Added
- **Professions Drawer Orientation (`Modules/ProfessionDrawer.lua`, `Core/Options.lua`, `KnowledgeBiggins.lua`)**: Added a **Professions Drawer Orientation** (`Horizontal` / `Vertical`) radio option in Settings (`drawerOrientation = "HORIZONTAL"` by default) matching `Angler`, `SummonPet`, and `UI Outfits`.

### Fixed
- **Floating Button Strata & Dragging Over Hidden Action Bars (`Modules/Button.lua`)**: Raised `KnowledgeBigginsButton` to `FrameStrata("HIGH")`, `FrameLevel(20)`, and `SetToplevel(true)` so hidden `MEDIUM`-strata Blizzard action bar buttons cannot intercept clicks or `Shift + Drag` after `/reload`.

# Knowledge Biggins v2.8.2 (2026-12-27)

### Fixed
- **Permanent Skill-Up Item Detection (`Core/Detection.lua`)**: Relaxed the tooltip pattern from `"increase your .- skill"` to `"increase .- skill"` so permanent skill-up items that omit `"your"` (such as Warbound `Soaked Journal Entry` - `"Use: Increase Khaz Algar Fishing skill by 10, up to a max of 300."`) are detected while still excluding temporary `"Increases ..."` buffs.

# Knowledge Biggins v2.8.1 (2026-12-25)

### Changed
- **Configurable & Filter-Independent Skill-Up Progress (`KnowledgeBiggins.lua`, `Core/Options.lua`)**: Added a **Show Skill-Up Progress in Chat** checkbox in Options (`showSkillProgress = true` by default) and switched output to `PrintMsg()` independent of Blizzard's Skill chat filter, so you can disable the redundant stock skill-up messages without silencing Knowledge Biggins.

# Knowledge Biggins v2.8.0 (2026-12-25)

### Added
- **Profession Skill-Up Progress in Chat (`KnowledgeBiggins.lua`)**: Listens to `CHAT_MSG_SKILL` and prints a lightweight secondary line showing your current progress against that expansion bracket's cap (e.g., `Knowledge Biggins: Shadowlands Fishing 45/200`, or `200/200 (Maxed!)` in green) across all primary and secondary professions (including Fishing sub-brackets), respecting active/docked chat tabs with `"SKILL"` enabled.

# Knowledge Biggins v2.7.0 (2026-12-25)

### Changed
- **Compact Maxed Profession Display (`Core/Weekly.lua`)**: Once a profession's Midnight specialization tree is completely maxed out (`treeNeeded == 0`), both the tooltip and `/knowledgeb weekly` collapse the profession and its weekly/catch-up sub-lines into a single **`Maxed (X/X)`** summary line (preserving any `(X to spend)` indicator if unspent points remain), while professions that are only caught up for the week continue showing their full weekly checklist.

# Knowledge Biggins v2.6.0 (2026-12-23)

### Changed
- **Tree-Capped Weekly Catch-Up Display (`Core/Weekly.lua`)**: Inspects each profession's Midnight specialization tree via `C_ProfSpecs` and `C_Traits.GetNodeInfo()` to cap displayed catch-up points to what the tree can actually still spend (minus unspent KP), showing **`Maxed`** in green once a profession's specialization trees are complete instead of counting unused Blizzard catch-up headroom.

# Knowledge Biggins v2.5.0 (2026-12-19)

### Added
- **Queued Item Button Glow (`Modules/Button.lua`, `Core/Options.lua`, `KnowledgeBiggins.lua`)**: Added a native action-bar proc glow (`UI-HUD-ActionBar-Proc-Loop-Flipbook`) around `KnowledgeBigginsButton` whenever unconsumed items are queued and ready to use, plus a **Glow When Items Queued** checkbox in Options (`glowWhenQueued = true` by default).

# Knowledge Biggins v2.4.0 (2026-12-18)

### Added
- **Magnetic Button Snapping (Modules/Button.lua, LibBigginsSuite.lua v1.2.0)**: Wired `KnowledgeBigginsButton` to the shared **Biggins AddOns** magnetic snap engine during `Shift + Drag` (snaps cleanly to other Biggins floating buttons and visible, non-empty Blizzard action bar buttons with a `4px` gap; hold `Alt` to bypass).

# Knowledge Biggins v2.3.4 (2026-12-18)

### Fixed
- **Safe Shift + Drag Positioning (Modules/Button.lua)**: Changed click registration to `LeftButtonUp` with `useOnKeyDown = false` so **Shift + Left-Click Drag** moves the button without accidentally consuming the queued item on mouse-down.

# Knowledge Biggins v2.3.3 (2026-12-17)

### Changed
- **LibBigginsSuite v1.1.0 (LibBigginsSuite.lua)**: Updated embedded shared suite library with the new **Biggins AddOns** minimap button (Left-Click opens Suite Settings, Right-Click opens quick-jump menu, Drag repositions, plus **Show Minimap Button** toggle on the parent panel).

# Knowledge Biggins v2.3.2 (2026-12-15)

### Changed
- **WoW 12.2.0 Interface Update (KnowledgeBiggins.toc)**: Added 120200 interface version support for World of Warcraft 12.2.0.

# Knowledge Biggins v2.3.1 (2026-12-12)

### Performance
- **Zero-Allocation Bag Pre-Check & Scan Debouncing (`Core/Detection.lua`, `KnowledgeBiggins.lua`)**: `ScanBagsForKnowledge()` now checks `C_Container.GetContainerItemID(bag, slot)` first to skip `nonMatchCache` and `blacklist` items without allocating `GetContainerItemInfo` tables, and coalesces multi-drop `CHAT_MSG_LOOT` / `BAG_UPDATE_DELAYED` bursts into single debounced scans.

# Knowledge Biggins v2.3.0 (2026-12-12)

### Added
- **Zero-Config Profession Drawer (`Modules/ProfessionDrawer.lua`, `Modules/Button.lua`)**: `Ctrl + Left-Click` the floating Knowledge Biggins button to open a compact drawer of your learned professions (Primary 1 & 2, Cooking, Fishing Journal, and Archaeology) using `GetProfessions()` + `C_TradeSkillUI.OpenTradeSkill()` / `ToggleArchaeologyFrame()`, with automatic outside-click dismissal and skill tooltips.

# Knowledge Biggins v2.2.11 (2026-12-12)

### Documentation
- **Changelog Date Backfill (`CHANGELOG.md`)**: Backfilled release dates across historical changelog entries from git tags.

# Knowledge Biggins v2.2.10 (2026-12-12)

### Fixed
- **Slash Command Help Cleanup (`KnowledgeBiggins.lua`)**: Updated `/knowledgeb ?` / `help` output to accurately state `"Show settings menu path"` instead of `"Open settings panel"` following the removal of `Settings.OpenToCategory()`.

# Knowledge Biggins v2.2.9 (2026-12-11)

### Fixed
- **Loot-Event Pickup Sound (`KnowledgeBiggins.lua`, `Modules/Button.lua`)**: Keyed the pickup sound notification directly off `CHAT_MSG_LOOT` (matching Blizzard's self-loot/receive/create patterns) instead of bag-diff timers. Button display still updates on all bag changes (including mail and bank/Warband withdrawals), while the pickup sound now only triggers for newly looted/received items and can never fire on cold login, `/reload`, zoning, or delayed item-data loads.

# Knowledge Biggins v2.2.8 (2026-12-10)

### Fixed
- **Suite Overview Taint Fix (`LibBigginsSuite.lua`)**: Updated embedded `LibBigginsSuite` (`MINOR = 12`) to remove the **Configure** buttons (`Settings.OpenToCategory()`) from the **Biggins AddOns** overview panel, preventing `SettingsPanel` / `UIParentPanelManager` taint (`"Interface action failed because of an AddOn"`). Use the left-hand **Options -> AddOns -> Biggins AddOns** sidebar tree to select individual addons.

# Knowledge Biggins v2.2.7 (2026-12-09)

### Fixed
- **Slash Command Taint Fix (`KnowledgeBiggins.lua`, `LibBigginsSuite.lua`)**: Removed `Settings.OpenToCategory()` from `/knowledgeb` / `/knowledgebiggins` (plus `/biggins` and the Addon Compartment entry in `LibBigginsSuite`) so running slash commands no longer taints Blizzard's `SettingsPanel` / `UIParentPanelManager`. Settings remain accessible via **Esc -> Options -> AddOns -> Biggins AddOns -> Knowledge**.

# Knowledge Biggins v2.2.6 (2026-12-08)

### Fixed
- **Lockbox Post-Pick Refresh Timing (`KnowledgeBiggins.lua`)**: Added follow-up button refreshes (`0.15s`, `0.5s`, `1.0s`) and spell-name fallback after `UNIT_SPELLCAST_SUCCEEDED` for **Pick Lock** so the button reliably switches from `/cast Pick Lock` to `/use <bag> <slot>` even if the server tooltip update arrives after 0.2s, preventing `"Invalid target"` on the second click.

# Knowledge Biggins v2.2.5 (2026-12-08)

### Added
- **Smart Lockbox & Pick Lock Support (`Core/Detection.lua`, `Modules/Button.lua`, `KnowledgeBiggins.lua`)**: Detects locked lockboxes per bag slot instead of caching them as generic openables. Characters with **Pick Lock** (Rogue `1804` or Mechagnome **Skeleton Pinkie** `312480`) who meet the Lockpicking skill requirement can click the button once to cast **Pick Lock** on the box, automatically refresh on cast completion (`UNIT_SPELLCAST_SUCCEEDED`), and click again to open it. Characters without Pick Lock or with insufficient skill automatically skip locked lockboxes so they never log-jam the button.

# Knowledge Biggins v2.2.4 (2026-12-08)

### Added
- **Weekly Treatise Cooldown Filter (`Core/Weekly.lua`, `Core/Detection.lua`)**: Automatically hides extra copies of Midnight Treatises (e.g., from Multicraft procs) once you have already consumed that profession's Treatise for the week, preventing them from log-jamming the button queue. They automatically reappear after the weekly Tuesday reset.

# Knowledge Biggins v2.2.3 (2026-12-07)

### Fixed
- **Login Pickup Sound Suppression (`KnowledgeBiggins.lua`, `Modules/Button.lua`)**: Added a 4-second post-`PLAYER_ENTERING_WORLD` grace window (`loginSuppressUntil`) so delayed bag/item-data load events on cold login never trigger the pickup sound for items already sitting in your bags.

# Knowledge Biggins v2.2.2 (2026-12-07)

### Fixed
- **Loading-Screen Bag Scan Guard (`Modules/Button.lua`)**: Skip bag scanning and `knownBagItems` updates when `C_Container.GetContainerNumSlots(0)` is `0` (inventory not yet initialized during zone/instance transitions), preventing false pickup sound triggers after zoning into dungeons or raids.

# Knowledge Biggins v2.2.1 (2026-12-06)

### Fixed
- **Stacked Item Pickup Sound (`Modules/Button.lua`)**: Track total bag count per `itemID` instead of a boolean flag so looting additional copies of a matched item already in your bags (e.g., a 2nd or 3rd *Cloudy Quartz*) triggers the pickup sound, while clicking through stacks or splitting stacks remains silent.

# Knowledge Biggins v2.2.0 (2026-12-06)

### Added
- **Pickup Sound Notification (`KnowledgeBiggins.lua`, `Modules/Button.lua`, `Core/Options.lua`)**: Added an audio notification when a new matched item enters your bags (suppressed on login and `/reload`). Includes a **Pickup Sound** dropdown (`None (Muted)`, `WoW Level Up` ID `569593` as default, `Clockwork Ratchet` ID `2906067`, plus Gnome, Mechagnome, and Goblin Female/Male Cheers), a **Play Test** button, and a **Sound Channel** selector (`SFX`, `Master`, `Dialog`, `Ambience`) in Options.

# Knowledge Biggins v2.1.1 (2026-12-05)

### Added
- **Unspent Knowledge Points Indicator (`Core/Weekly.lua`)**: Added event-driven tracking for available unspent Midnight specialization knowledge points via `C_ProfSpecs.GetCurrencyInfoForSkillLine` (updating on `TRAIT_CONFIG_UPDATED` as well), displaying `(N to spend)` in green on the profession header in the tooltip and `/knowledgeb weekly` whenever you have unspent points.

### Fixed
- **Fresh Loot Negative-Cache Grace Period (`Core/Detection.lua`, `KnowledgeBiggins.lua`)**: Added a 1.5s grace period (`nonMatchPending`), `C_Item.GetItemSpell` + `Use:` line completeness validation, and a follow-up rescan if items are still pending, preventing newly looted/quest-rewarded knowledge items whose `Use:` tooltip line arrives late from being skipped until `/knowledgeb scan` or `/reload`.
- **Live Tooltip Weekly Refresh (`Core/Weekly.lua`)**: Refreshes weekly/unspent knowledge status on tooltip display and schedules a 0.5s coalesced refresh after bag/quest/currency events so `(N to spend)` updates immediately after consuming a knowledge item without requiring `/reload`.

# Knowledge Biggins v2.1.0 (2026-12-05)

### Added
- **Event-Driven Midnight Weekly Knowledge Tracker (`Core/Weekly.lua`)**: Added event-driven tracking for Midnight profession weekly knowledge points and catch-up currency across all 11 primary professions (Alchemy, Blacksmithing, Enchanting, Engineering, Herbalism, Inscription, Jewelcrafting, Leatherworking, Mining, Skinning, Tailoring), updating strictly on `PLAYER_ENTERING_WORLD`, `QUEST_TURNED_IN`, `CURRENCY_DISPLAY_UPDATE`, `SKILL_LINES_CHANGED`, and `BAG_UPDATE_DELAYED` with zero `OnUpdate` polling. Also shows numeric progress (`0/6`..`Done`) for gathering/disenchanting weekly drops.
- **Button Tooltip Integration**: The `KnowledgeBiggins` button hover tooltip now displays your Midnight weekly knowledge checklist (nodes, treasures, weekly quests, treatises) and remaining catch-up points for your active tracked professions.
- **Slash Command (`/knowledgeb weekly`)**: Added `/knowledgeb weekly` (alias `/knowledgeb kp`) to print your Midnight weekly knowledge and catch-up status in chat anytime, even when the button is hidden.
- **Custom Idle Icon (`Media/idle_icon.tga`)**: Replaced the default gray question mark (`134400`) shown when bags have no knowledge items with a custom steampunk tome icon matching the addon logo.

### Fixed
- **Freshly Looted Item Detection & Delayed Rescan**: Fixed `InCombatLockdown()` missing parentheses in the `PLAYER_ENTERING_WORLD` and `BAG_UPDATE_DELAYED` fallback timers (`KnowledgeBiggins.lua`), registered `ITEM_DATA_LOAD_RESULT` for newly looted uncached items, prevented `IsKnowledgeItem` (`Core/Detection.lua`) from negatively caching items while `"Retrieving item information"` is present, and made `/knowledgeb scan` clear the detection cache before rescanning.

# Knowledge Biggins v2.0.1 (2026-12-05)

### Performance
- **Single-Pass Tooltip Scan & Negative Caching (`Core/Detection.lua`):** Replaced 3 separate `C_TooltipInfo.GetBagItem()` calls per non-matching bag item with a single-pass tooltip evaluation and per-session `nonMatchCache[itemID]`. Eliminates hundreds of temporary Lua table allocations on every `BAG_UPDATE_DELAYED` event, drastically reducing addon memory churn.

# Knowledge Biggins v2.0.0 (2026-11-28)

### Added
- **Live Tooltip Queue Preview:** Hovering over the floating button now displays an upcoming queue preview directly beneath the action key hints, listing upcoming items, stack quantities `(xN)`, and a bright green `> ` pointer highlighting the currently active item.
- **Dynamic Queue Re-Sorting:** The queue re-evaluates and sorts dynamically whenever new items enter your bags, ensuring newly looted items immediately sort into their proper alphabetical, category, quality, or loot order positions.
- **Held-Cursor Click & Drop Protection:** Intercepts left-clicks and drops when holding an item on your cursor, safely clearing the cursor back to your bags and outputting a chat notice directing you to the Block List Manager instead of accidentally consuming the active item.
- **Dedicated Block List Manager Window:** Added a movable, ESC-dismissible floating manager window (`Modules/BlockList.lua`) with infinite scrollable capacity via `ScrollFrameTemplate` and zero-allocation row pooling. Inspect all blocked items with full rarity-colored hyperlinks, live mouseover tooltips, item IDs, and individual `[Unblock]` buttons. Supports universal drag & drop anywhere on the window.
- **Auto-Detect Openable Pouches & Caches:** Added automatic zero-maintenance detection for click-to-open containers, satchels, coin purses, and delve reward pouches (`<Right Click to Open>`) alongside profession knowledge and skill items. Zero item IDs to maintain.
- **Auto-Detect Housing Decor, Mounts & Toys:** Added automatic detection for Midnight Housing Decor (one-click deposit into House Chest), learnable Mounts, and learnable Toys with built-in "Already known" duplicate protection.
- **Configurable Item Sort Order & Grouping:** Added a modern dropdown in Settings allowing players to customize the queue progression order: **Name** (A-Z, default), **Category**, **Quality** (High to Low), or **Loot Order** (chronological FIFO). Identical items stay grouped together until all copies in bags are consumed.
- **Modernized Options UI & Hierarchical Cascading:** Replaced the legacy 12-icon limit with a real-time blocked item counter, `[Manage Block List...]` launcher button, and drop target zone. Indented child controls 20px under the Master Enable toggle with full dimming and disabling when master enable is unchecked. Relocated Reset Position to the very bottom of the options panel.
- **Slash Commands Suite:** Added `/knowledgeb list` (alias `/knowledgeb queue`) to print the ordered queue with stack counts and bag locations to chat, `/knowledgeb blocklist` (alias `/knowledgeb bl`) to open the manager window, and `/knowledgeb sort` to inspect or adjust sorting.
- **Live Mouseover Tooltip Auto-Refresh:** Hovering over the floating button when consuming or blocking an item now automatically updates the GameTooltip to the next queued item in real time without having to move the cursor away and back.

# Knowledge Biggins v1.4.0 (2026-11-27)

### Removed
- **Custom Allow List Removed:** Completely removed the custom allow list and combine heuristics due to reliability and scope issues. Knowledge Biggins refocuses on its core, zero-maintenance purpose: 100% reliable detection and consumption of true profession knowledge and skill items.

### Changed
- **Item-Specific Stack Count:** The popup button counter now strictly reflects the quantity of the currently displayed item in your bags, rather than summing across all queued items.
- **Streamlined Settings Panel:** Removed the allow list tray from the settings panel, giving the Block List full prominence with direct drag-and-drop blocking support.

# Knowledge Biggins v1.3.3 (2026-11-27)

### Refactor
- **Architecture Modularization:** Refactored monolithic codebase into dedicated `Core/` and `Modules/` subsystems (`Core/Detection.lua`, `Core/Options.lua`, `Modules/Button.lua`), aligning with Biggins Suite architectural standards while preserving 100% identical runtime behavior and secure combat mitigation.

# Knowledge Biggins v1.3.2 (2026-11-25)

### Fixed
- **Edit Mode Tooltip Placement:** Updated the floating button's hover tooltip to use `GameTooltip_SetDefaultAnchor`, allowing it to properly dock at the player's configured Edit Mode / UI Layout Editor location instead of forcing an override anchor directly above the button.

# Knowledge Biggins v1.3.1

### Polish
- **Options Slash Command Footer:** Elevated slash command documentation in the options panel with highlighted Blizzard Gold styling (`/knowledgeb`) to enhance visual hierarchy and readability across the Biggins Suite.

# Knowledge Biggins v1.3.0 (2026-11-17)

### Added
- **Interactive Settings Tray Drag & Drop:** Added direct drag & drop and click-to-drop target zones to both the Custom Allow List and Block List visual trays in `Options -> AddOns -> Biggins AddOns -> Knowledge`. Players can now drop items directly into the options panel trays from their bags without needing to target the floating button.
- **Universal Container & Click-to-Open Support:** Expanded the Custom Allow List to support containers, lockboxes, satchels, patron order reward bags (such as *Artisan's Consortium Payout*), and coin purses. Items with `<Right Click to Open>` and `<Right Click to Read>` can now be whitelisted and opened with one click via the popup button.
- **Removed Restrictive Use Validation on Allow List:** Removed the strict `Use:` effect requirement on custom allow list additions, giving players full freedom to whitelist any click-to-use or click-to-open inventory items.

# Knowledge Biggins v1.2.0 (2026-11-17)

### Added
- **Master Enable Checkbox:** Added top-level "Enable Knowledge Biggins" checkbox in `Options -> AddOns -> Biggins AddOns -> Knowledge` to seamlessly toggle the addon on or off, aligning with all other addons in the Biggins suite.
- **Toggle Slash Command:** Added `/knowledgeb toggle` (or `/knowledgeb enable`) slash command to quickly toggle the addon on or off from chat or macros.

# Knowledge Biggins v1.1.1 (2026-11-16)

### Fixed
- **World & Bag Initialization on Login:** Added native `PLAYER_ENTERING_WORLD` handling to ensure items already in bags are immediately detected upon entering the game world without requiring a `/reload`.
- **Eliminated Negative Cache Poisoning:** The internal cache now only stores confirmed knowledge items. Newly looted items whose dynamic spell/use descriptions are still downloading from the server will no longer be permanently flagged as non-knowledge items.
- **Stock Action Bar Stack Count Styling:** Upgraded the stack count font string from `NumberFontNormalSmallGray` to native Blizzard `NumberFontNormal` (crisp white text with black outline) with right justification at `(-2, 2)`, matching stock action buttons.
- **Keybinding Label Shortened:** Shortened the keybindings settings label to "Study Knowledge" to prevent truncation in the Blizzard Keybindings UI.
- **TOC & Keybindings Optimization:** Removed `Bindings.xml` from the `.toc` manifest. The game client automatically loads `Bindings.xml` natively for keybindings; removing it from the `.toc` eliminates FrameXML parse warnings.

# Knowledge Biggins v1.1.0 (2026-11-16)

### Added
- **Drag & Drop Custom Allow List:** Drag any item from your bags and drop it directly onto the floating button to add it to your custom allow list. Supports any click-to-use item across all expansions.
- **One-Click Ignore (Block List):** Hold `Alt + Right-Click` on the floating button to immediately block the current item from showing. Useful for saving specific knowledge items for later.
- **Settings Panel Management Trays:** Visual icon trays in `Options -> AddOns -> Biggins AddOns -> Knowledge` displaying all allowed and blocked items with mouseover tooltips and right-click removal.
- **Allow List & Block List Reset Controls:** Added `[ Reset Allow List ]` and `[ Reset Block List ]` buttons to quickly clear curated lists.
- **Full Reagent Bag Support:** Expanded bag scanning to cover all equipped bags including Bag 5 (`Enum.BagIndex.ReagentBag`), fully supporting unified bag addons (Baganator, Bagnon).
- **Use Action Validation:** Added guardrail requiring items to possess an active `Use:` action before allowing, preventing dead-button lockups on passive items.
- **Native Blizzard Keybindings:** Assign a dedicated keyboard shortcut in `Options -> Keybindings -> Knowledge Biggins` to consume queued knowledge items without mouse clicks.
- **Enhanced Slash Commands:** Added `/knowledgeb allow <id>`, `/knowledgeb block`, `/knowledgeb ignore`, `/knowledgeb clear`, `/knowledgeb help`, and `/knowledgeb ?`.

### Changed
- **Terminology & Clarity:** Standardized user-facing UI and settings to "Allow List" and "Block List".
- **Positioning Clarification:** Updated documentation and settings descriptions from "zero-maintenance" to "low-maintenance" to accurately reflect user curation options.

---

# Knowledge Biggins v1.0.0 (2026-11-16)

### Initial Release
- **Universal Zero-Maintenance Detection:** Scans live item tooltips via `C_TooltipInfo` to automatically detect any consumable item that increases Profession Knowledge or skill across all professions (Mining, Herbalism, Skinning, Inscription, Blacksmithing, etc.) and expansions. Zero static item databases to maintain or update.
- **One-Click Secure Popup Consumer:** Automatically displays a sleek, native action button on your screen whenever unstudied profession knowledge items are in your bags. Left-clicking securely consumes the item on the spot without opening your bags or searching slots.
- **Draggable & Drop Movable:** Move the button anywhere on your screen at any time by holding `Shift` and dragging, or use `/kb unlock` for dedicated positioning mode. Position is saved across sessions in `KnowledgeBigginsDB`.
- **Stack Counter:** Displays total unconsumed items in your bags directly on the button face. Automatically steps through and consumes items one-by-one with each click until your bags are completely clear.
- **Combat Protection:** Strict combat lockdown handling suppresses button changes during combat and safely refreshes upon dropping combat (`PLAYER_REGEN_ENABLED`), ensuring zero interface action errors or execution taint.
- **Blizzard Canvas Settings Integration:** Fully integrated into the unified Biggins AddOns category in the native game options menu.
