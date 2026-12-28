# LibBigginsSuite Changelog

## v1.3.0 (2026-12-28)
### Added
- **Shared Action Button Styling (`LibBigginsSuite.lua`, `MINOR = 21`)**: Added `LibBigginsSuite:StyleActionButton(btn)` to standardize native Blizzard action-button geometry (`TOPLEFT`-aligned `UI-HUD-ActionBar-IconFrame` bezel, squircle-masked `UI-HUD-ActionBar-IconFrame-Mouseover` hover glow, and `UI-HUD-ActionBar-IconFrame-AddRow-Down` pushed halo with automatic `OnLeave`/`OnDragStart`/`OnHide` cleanup, proportional sizing for anchor and drawer buttons, and `UIBiggins` flattening integration) across all Biggins floating buttons and drawers.

## v1.2.0 (2026-12-18)
### Added
- **Magnetic Button Snapping (`LibBigginsSuite.lua`, `MINOR = 20`)**: Added shared magnetic drag-snapping (`StartSnapDrag` / `StopSnapDrag`) with `4px` action-bar spacing and center alignment across all Biggins floating buttons and visible Blizzard action bar buttons, scale-normalized via `GetEffectiveScale()`, `Alt` bypass while dragging, and a **Magnetic Button Snapping** toggle on the **Biggins AddOns** parent panel.

## v1.1.0 (2026-12-17)
### Added
- **Suite Minimap Button (`LibBigginsSuite.lua`, `MINOR = 19`)**: Added `BigginsSuiteMinimapButton` around the minimap with `suite-logo.jpg`, Left-Click to open the **Biggins AddOns** settings panel, Right-Click `MenuUtil` quick-jump menu for all loaded suite addons, draggable minimap positioning, **Show Minimap Button** toggle on the parent panel, and shared `suiteMinimap` SavedVariables persistence across loaded Biggins addon DBs.

## v1.0.18 (2026-12-17)
### Fixed
- **Taint-Free Alphabetical Subcategory Ordering (`LibBigginsSuite.lua`, `MINOR = 18`)**: Deferred subcategory registration until after `PLAYER_LOGIN` and sorted the local pending queue before calling `Settings.RegisterCanvasLayoutSubcategory()`, keeping the **Biggins AddOns** sidebar alphabetical without mutating Blizzard's internal `parent.subcategories` table.

## v1.0.17 (2026-12-17)
### Fixed
- **SettingsPanel Search Taint Fix (`LibBigginsSuite.lua`, `MINOR = 17`)**: Removed `SortSubcategories()` mutating Blizzard's internal `parent.subcategories` table, preventing `ADDON_ACTION_BLOCKED` taint errors when typing in the Game Options search box.

## v1.0.16 (2026-12-15)
### Changed
- **WoW 12.2.0 Interface Update (LibBigginsSuite.toc)**: Added 120200 interface version support for World of Warcraft 12.2.0.

## v1.0.15 (2026-12-12)
### Documentation
- **Changelog Date Backfill (`CHANGELOG.md`)**: Backfilled release dates across historical changelog entries (`v1.0.4` - `v1.0.9`) from git tags.

## v1.0.14 (2026-12-12)
### Added
- **Shared Scroll Container (`LibBigginsSuite.lua`)**: Added `LibBigginsSuite:CreateScrollContainer(parent, scrollName, childWidth, childHeight, bottomInset, childName)` using Blizzard's `ScrollFrameTemplate` (`MinimalScrollBar`), `-22` px right inset, and automatic `OnSizeChanged` width syncing so all scrollable Biggins options panels share one scrollbar implementation.

## v1.0.13 (2026-12-12)
### Added
- **Auto-Fit Options Buttons (`LibBigginsSuite.lua`)**: Automatically widens `UIPanelButtonTemplate` buttons (across both direct panels and `ScrollFrame` children) on `OnShow` when wider fonts such as **Fira Code** exceed the button's minimum width.

## v1.0.12 (2026-12-12)
### Changed
- **Rebranded `LazySpeed Biggins` -> `Speed Biggins` (`LibBigginsSuite.lua`)**: Updated display title to `Speed Biggins` and moved its suite overview entry alphabetically below `SafeRelease Biggins`.

## v1.0.11 (2026-12-10)
### Fixed
- **Suite Configure Button Taint Fix (`LibBigginsSuite.lua`)**: Removed the per-module **Configure** buttons (`Settings.OpenToCategory()`) from the **Biggins AddOns** overview panel so clicking inside the suite panel can no longer taint `SettingsPanel` / `UIParentPanelManager`. Use Blizzard's left-hand **AddOns -> Biggins AddOns** sidebar tree to open individual modules.

## v1.0.10 (2026-12-09)
### Fixed
- **Taint Elimination (`LibBigginsSuite.lua`)**: Removed the Addon Compartment registration and `/biggins` slash command (`Settings.OpenToCategory()`) to prevent `SettingsPanel` / `UIParentPanelManager` taint (`"Interface action failed because of an AddOn"`). Settings remain accessible cleanly via **Esc -> Options -> AddOns -> Biggins AddOns**.

## v1.0.9 (2026-11-27)

### Fixed
- **Alphabetical Settings Subcategory Sorting:** Automatically alphabetizes subcategories under the Biggins AddOns parent settings panel both during registration and at `PLAYER_LOGIN`. Modules that initialize at `PLAYER_LOGIN` (such as Angler, Knowledge, and UI) now sort into their exact alphabetical position in the Blizzard Settings navigation tree alongside early-loading modules.

## v1.0.8 (2026-11-27)

### Added
- **UI Biggins Integration:** Registered UI Biggins to the suite overview module roster on the main Biggins AddOns settings canvas, with dynamic version tracking, description, and direct subcategory configuration navigation.

## v1.0.7 (2026-11-25)

### Added
- **Scrollable Suite Overview Canvas:** Embedded a modern native `ScrollFrameTemplate` with `MinimalScrollBar` into the Biggins AddOns parent settings panel. All suite modules, descriptions, and configure buttons are now smoothly scrollable via mousewheel and scrollbar thumb drag, eliminating bottom-frame border bleeding and supporting infinite future module expansion.

---
## v1.0.6 (2026-11-16)

### Changed
- **Dynamic TOC Metadata Versioning:** Eliminated hardcoded fallback version numbers across all suite modules; dynamically queries `## Version:` directly from each addon's `.toc` file at runtime via `C_AddOns.GetAddOnMetadata` with safe legacy fallback.
- **Alphabetical Module Ordering:** Standardized module rows into alphabetical order matching the native Blizzard settings category tree.
- **Streamlined Module Definitions:** Consolidated category ID resolution (`GetAddOnCategoryID`) and load status checks (`IsAddOnLoadedSafe`), removing duplicate anonymous functions.

---

## v1.0.5 (2026-11-07)

### Added
- **Knowledge Biggins Integration:** Added Knowledge Biggins to the suite overview module list.

### Fixed
- **UI Collision Fix:** Constrained module row descriptions to the left of the `[ Configure ]` button with word wrapping enabled to prevent text overlap.
- **Left-Justification Fix:** Explicitly set left horizontal justification on header text and overview descriptions to resolve center-justified bullet list formatting.

---

## v1.0.4 (2026-11-01)

### Changed
- **Reliable Registration:** Enhanced subcategory registration logic for instantaneous module detection and reliable first-click display in Blizzard settings.
