# ChatLink Biggins v1.2.9 (2026-12-17)

### Changed
- **LibBigginsSuite v1.1.0 (LibBigginsSuite.lua)**: Updated embedded shared suite library with the new **Biggins AddOns** minimap button (Left-Click opens Suite Settings, Right-Click opens quick-jump menu, Drag repositions, plus **Show Minimap Button** toggle on the parent panel).

# ChatLink Biggins v1.2.8 (2026-12-15)

### Changed
- **WoW 12.2.0 Interface Update (ChatLinkBiggins.toc)**: Added 120200 interface version support for World of Warcraft 12.2.0.

# ChatLink Biggins v1.2.7 (2026-12-12)

### Fixed
- **Options Panel Text Wrapping (`Core/Options.lua`)**: Constrained `posDesc` and `noteBox` to the right edge of the options panel with `SetWordWrap(true)` and dynamic `noteBox` height sizing on `OnShow`, preventing text overflow and `"..."` truncation when using wider monospace fonts like Fira Code.

# ChatLink Biggins v1.2.6 (2026-12-12)

### Fixed
- **Slash Command Help Cleanup (`ChatLinkBiggins.lua`)**: Updated `/chatlinkb ?` / `help` output to accurately state `"Show settings menu path"` instead of `"Open settings panel"` following the removal of `Settings.OpenToCategory()`.

# ChatLink Biggins v1.2.5 (2026-12-10)

### Fixed
- **Suite Overview Taint Fix (`LibBigginsSuite.lua`)**: Updated embedded `LibBigginsSuite` (`MINOR = 12`) to remove the **Configure** buttons (`Settings.OpenToCategory()`) from the **Biggins AddOns** overview panel, preventing `SettingsPanel` / `UIParentPanelManager` taint (`"Interface action failed because of an AddOn"`). Use the left-hand **Options -> AddOns -> Biggins AddOns** sidebar tree to select individual addons.

# ChatLink Biggins v1.2.4 (2026-12-09)

### Fixed
- **Slash Command Taint Fix (`ChatLinkBiggins.lua`, `LibBigginsSuite.lua`)**: Removed `Settings.OpenToCategory()` from `/chatlinkb` (plus `/biggins` and the Addon Compartment entry in `LibBigginsSuite`) so running slash commands no longer taints Blizzard's `SettingsPanel` / `UIParentPanelManager`. Settings remain accessible via **Esc -> Options -> AddOns -> Biggins AddOns -> ChatLink**.

# ChatLink Biggins v1.2.3 (2026-12-06)

### WoW Forever Compatibility (Experimental)
- **WoW Forever (`16001`) Support (`ChatLinkBiggins.toc`):** Added `16001` to `## Interface:` and enabled automated WoW Forever CurseForge tagging alongside Retail (`120107`, `120105`). Experimental WoW Forever support - please report any issues!

# ChatLink Biggins v1.2.2 (2026-11-27)

### Architecture Modularization & Settings Decoupling
- **Modular File Structure:**
  - Extracted URL formatting, single-pattern isolation, sender GUID caching, and chat event filters into `Core/Links.lua`.
  - Extracted draggable Blizzard Factory copy dialog and position persistence into `Modules/Dialog.lua`.
  - Extracted player name hover tooltips, unit token resolution, and chat frame hooks into `Modules/Tooltips.lua`.
  - Extracted Blizzard Settings options canvas and controls into `Core/Options.lua`.
  - Streamlined `ChatLinkBiggins.lua` as lifecycle event orchestrator and slash command router.
- **Suite-Wide Architectural Consistency:**
  - Standardized load order: `LibBigginsSuite.lua` -> `Core\*.lua` -> `Modules\*.lua` -> `<AddonName>.lua`.

# ChatLink Biggins v1.2.1

### Polish
- **Options Slash Command Footer:** Elevated slash command documentation in the options panel with highlighted Blizzard Gold styling (`/chatlinkb`) to enhance visual hierarchy and readability across the Biggins Suite.

# ChatLink Biggins v1.2.0

### Breaking Changes
- **Standardized Slash Commands:** Replaced `/chatlink` and `/clb` with `/chatlinkb` across the addon to establish a collision-free suite namespace and prevent conflicts with other addons. Please update any macros to `/chatlinkb`.

### Added
- **Help Command & Alias:** Added `/chatlinkb help` and `/chatlinkb ?` slash commands with formatted in-game command documentation in chat.

# ChatLink Biggins v1.1.2

### Changed
- **Compatibility:** Updated for World of Warcraft Retail 12.1.5 and 12.1.7 compatibility.
