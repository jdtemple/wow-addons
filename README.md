# Biggins AddOns

<p align="center">
  <img src="logo.jpg" alt="Biggins AddOns" width="320">
</p>

Welcome to the **Biggins AddOns** suite for *World of Warcraft* (Midnight & The War Within).

This repository houses a collection of performance-focused addons and custom tools built with a strict emphasis on **zero-allocation programming, CPU efficiency, native Blizzard UI integration, and cohesive aesthetic design**.

All projects here are open source and shared freely under the [MIT License](LICENSE) for the community to use, fork, or incorporate into upstream projects. All addons in the suite are available for download on [CurseForge](https://www.curseforge.com/members/biggins_whisperwind/projects).

---

## Projects in this Repository

### 1. [Angler Biggins (v2.2.0)](./angler-biggins)
An ultra-lightweight fishing utility that automates the Underlight Angler artifact fishing pole's water walking, fish form, swim speed, and underwater breathing without bag clutter, item juggling, or gear-swapping loops.
* **Dedicated Slot 28 Integration:** Interacts directly with your character's dedicated Fishing Profession Tool slot (slot 28) and weapon slot (slot 16), eliminating bag shuffling.
* **Dragonflight & The War Within Trait Wakeup:** Resolves Blizzard's dormant profession equipment trait bug cleanly when entering water.
* **Instance & Delve Resilience:** Fully functional across Dungeons, Raids, and Delves without getting caught in gear-swapping loops.
* **Persistent Water Walking & Stand-on-Water Fishing:** Never strips the Underlight Angler upon transitioning to surface walking or dry land, allowing you to walk across lakes and fish directly on top of deep water pools.
* **Modern Canvas Settings UI:** Integrated under `Options -> AddOns -> Biggins AddOns -> Angler` with master enable toggle, live telemetry diagnostics, and top-right `[ Defaults ]` button.

### 2. [AutoJoin Biggins (v1.4.0)](./autojoin-biggins)
A lightweight, configurable auto-accept utility for party invitations from Guildmates, Character Friends, and Battle.net contacts.
* **Granular Invite Filters:** Independent toggles for Guild, Friends, Battle.net, and All Players (with safety warning).
* **Automatic Chat Channel Priming:** Automatically prepares active chat input to `/p` (Party), `/ra` (Raid), or `/i` (Instance) upon joining.
* **Blizzard Dialog Suppression:** Eliminates intrusive invitation popup dialogs.
* **Modern Canvas Settings UI:** Integrated under `Options -> AddOns -> Biggins AddOns -> AutoJoin` with top-right `[ Defaults ]` button and dynamic control graying out.

### 3. [ChatLink Biggins (v1.2.0)](./chatlink-biggins)
An ultra-lightweight chat utility designed to make web URLs in chat clickable for instant, native copy-pasting (`Ctrl+C` -> `Enter`).
* **100% Blizzard Factory Aesthetic:** Uses native `StaticPopupDialogs` with auto-highlighted text and instant focus. No custom skins or third-party frameworks.
* **Single-Pattern Protocol Isolation:** Strict protocol matching for `https://` and `http://` eliminating pattern collisions, domain whitelists, and chat loops.
* **Sentence Punctuation Stripping:** Automatically trims trailing punctuation (`.,;:!?)[]'"`) so links copied at sentence boundaries remain clean and valid.
* **Pipe Escape Protection:** Safely respects WoW `|` escape sequences, protecting adjacent item links, spell links, and player names.
* **Modern Canvas Settings UI:** Integrated under `Options -> AddOns -> Biggins AddOns -> ChatLink` with top-right `[ Defaults ]` button and master toggle.

### 4. [Knowledge Biggins (v1.5.0)](./knowledge-biggins)
An ultra-lightweight popup button to study profession knowledge items, open reward containers, and deposit housing decor / collection unlocks directly from your bags without menu diving.
* **Universal Tooltip Detection:** Uses `C_TooltipInfo` to automatically detect any consumable item granting profession knowledge or skill across all professions and expansions with zero hardcoded databases.
* **Auto-Detect Openable Pouches & Caches:** Automatically detects and queues click-to-open containers, satchels, coin purses, and delve reward pouches (`<Right Click to Open>`) with zero item IDs to maintain.
* **Auto-Detect Decor, Mounts & Toys:** Automatically detects and queues Midnight Housing Decor (one-click deposit into House Chest), learnable Mounts, and learnable Toys with built-in "Already known" duplicate protection.
* **Alt + Right-Click Block List:** Quickly block unwanted items from showing or reserve items for later with an instant click shortcut or settings drag-and-drop.
* **Full Reagent Bag Compatibility:** Automatically scans all bags including Bag 5 (Reagent Bag), providing full support for unified inventory addons (Baganator, Bagnon).
* **Native Blizzard Keybindings:** Assign dedicated keyboard shortcuts in `Options -> Keybindings -> Knowledge Biggins`.
* **Dedicated Block List Manager:** Movable, scrollable manager window with item links, mouseover tooltips, item IDs, and one-click unblocking. Supports drag & drop and `/knowledgeb blocklist`.
* **One-Click Secure Action Button:** Styled to match Blizzard's native action bars with stack counts and instant one-click consumption.
* **Shift + Drag Positioning & Lock Protection:** Drag freely with `Shift + Left-Click Drag` when unlocked. The button can be locked to prevent accidental movement and optionally set to always show even with empty bags.
* **Native Blizzard UI Scaling:** Fully parented to `UIParent` to automatically inherit and scale with Blizzard's Graphics -> UI Scale slider.
* **Zero Combat Taint:** Strictly respects Blizzard combat lockdown (`InCombatLockdown`), queueing updates until combat drops.
* **Modern Canvas Settings UI:** Integrated under `Options -> AddOns -> Biggins AddOns -> Knowledge` with top-right `[ Defaults ]` button, position reset, block list tray, and granular lock/visibility toggles.

### 5. [LazySpeed Biggins (v4.0.0)](./lazyspeed-biggins)
A high-performance flight, swim, and movement speedometer featuring a sleek nameplate-style HUD, dynamic color gradients, and zero Lua garbage generation.
* **Nameplate-Style Integrated HUD:** Compact status bar with high-contrast centered telemetry overlaid directly on the dynamic fill bar.
* **Percentage Default Unit:** Defaults to percentage (`%`) of base run speed, with clean radio button support for MPH, y/s, and km/h.
* **Granular Visibility & Lock Controls:** Modular checkboxes for Flying/Skyriding, Swimming, Ground, Combat Hide, and Frame Lock.
* **Screen Position Persistence:** Drag with left-click when unlocked, save position across sessions, and reset anytime via `[ Reset Position ]` or `/lazyspeed reset`.
* **Zero Idle Footprint:** Completely unhooks its update script (`OnUpdate = nil`) when grounded or dormant for a verified `0.00ms` CPU footprint.

### 6. [Perf Biggins (v1.5.0)](./perf-biggins)
A high-performance tri-bar telemetry HUD displaying real-time FPS, World Latency, and Home Latency in a unified nameplate stack.
* **Tri-Bar Split Nameplate Stack:** Three individual status bars separated by a clean air gap, styled with dark slate tooltip backdrops and Blizzard Metallic Gold borders.
* **Native Game Engine Keybinding:** First-class `Bindings.xml` integration under `Keybindings -> AddOns -> Perf Biggins` to instantly toggle HUD visibility.
* **Unified Drag Movement:** Dragging any visible bar moves the entire stack as a single locked unit.
* **Dynamic Collapse:** Seamlessly collapses and resizes if any individual bar is toggled off.
* **Zero Garbage Generation:** Uses Blizzard's native C++ `FontString:SetFormattedText()` with pre-cached static format string pointers.
* **Modern Canvas Settings UI:** Granular width/height sliders, lock toggle, combat hide, and position reset.

### 7. [SafeRelease Biggins (v1.1.0)](./saferelease-biggins)
An ultra-lightweight group safety utility designed to guard the "Release Spirit" button during wipes across raids, Mythic+ dungeons, and delves to prevent accidental and costly releases.
* **Physical Click Interception:** Places an inert overlay button directly over the native Release button during lockouts, making early release physically impossible even with high-frequency mouse spam.
* **3 Flexible Guard Modes:** Configurable for Countdown Timer Delay (1-10s), Modifier-Key Hold (Alt/Shift/Ctrl), or Hybrid Mode (countdown with instant modifier bypass).
* **Full Raid Wipe Detection:** Automatically detects when the entire raid group is dead and immediately unlocks release for the run-back.
* **Usable Self-Resurrection Bypass:** Automatically leaves the dialog unblocked if a Shaman Reincarnation, Warlock Soulstone, or other self-rez option is ready.
* **Modular Content Scoping:** Independent toggles for Raids (Default: ON), Mythic+ Dungeons, Regular Dungeons, and Delves & Scenarios. Never blocks release in open world or PvP.
* **Modern Canvas Settings UI:** Integrated under `Options -> AddOns -> Biggins AddOns -> SafeRelease` with top-right `[ Defaults ]` button and master toggle.

### 8. [SummonPet Biggins (v1.5.0)](./summonpet-biggins)
An ultra-lightweight, event-driven companion pet summoner designed to keep your favorite companion pet summoned automatically without CPU stutter or memory bloat.
* **0.00% Movement CPU Usage:** Purely event-driven lifecycles triggered on dismount, stealth exit, combat drop, or zone transitions.
* **Native Game Engine Keybinding:** First-class `Bindings.xml` integration under `Keybindings -> AddOns -> SummonPet Biggins`.
* **1-Click Pet Pinning:** Click `[ Use Currently Summoned Pet ]` or type `/summonpetb pin` to permanently pin your favorite companion.
* **Multi-Tier Instance Auto-Dismiss:** Granular hierarchy for Raids, Mythic+ Dungeons, Regular Dungeons, and Delves & Labyrinths.
* **Modern Canvas Settings UI:** Multi-tier nested hierarchy with top-level master toggle and top-right `[ Defaults ]` button.

### 9. [UI Biggins (v1.2.1)](./ui-biggins)
A sleek, lightweight action bar and interface visual enhancer featuring flat squircle geometry, soft drop shadows, TellMeWhen skinning, macro/keybind text hiding, and global modern font replacement.
* **Flatten Action Bar Buttons:** Strips bulky metallic bezels, background slot art, and decorative bevels across standard action bars, pet bar, stance bar, possess bar, extra action buttons, spell flyouts, and Knowledge Biggins.
* **45-Degree Chamfer Squircles & Soft Shadows:** Preserves native icon sizing and aspect ratio with modern 45-degree chamfered squircle corners and subtle drop shadows on the `BACKGROUND` layer.
* **Skin TellMeWhen (Icons & Bars):** Applies squircle masks and soft drop shadows to TellMeWhen icon groups, and wraps status bars in the signature Biggins Suite gold tooltip border with adjustable background opacity.
* **Smart Macro & Keybind Text Hiding:** Keeps action buttons clean during normal gameplay while automatically revealing macro labels and keybinding text during drag-and-drop / ability pickup.
* **Global Modern Font Replacement:** Swaps legacy game fonts with clean, readable modern typography across the interface.
* **100% Non-Invasive Architecture:** Never touches Edit Mode, unit frames, nameplates, chat, CVars, or combat dispel color coding.
* **Modern Canvas Settings UI:** Integrated under `Options -> AddOns -> Biggins AddOns -> UI` with live opacity slider, defaults reset, and reload prompt.

---

## Unified In-Game Settings (`Biggins AddOns`)

All nine addons automatically register under a unified parent category in the native Blizzard settings menu (`Escape -> Options -> AddOns`):

```text
[-] Biggins AddOns
    Angler
    AutoJoin
    ChatLink
    Knowledge
    LazySpeed
    Perf
    SafeRelease
    SummonPet
    UI
```

* **Parent Landing Page:** Clicking `Biggins AddOns` presents the suite overview, character portrait, and quick-jump navigation buttons to each installed addon.
* **Independent & Decoupled:** Each addon operates as a completely standalone download; the suite category seamlessly adapts to whichever Biggins addons are installed.

---

## Performance & Engineering Philosophy

Many legacy addons suffer from continuous frame polling, dynamic string concatenation (`..`) in tick loops, and unthrottled texture redraws that contribute to frame hitches, Lua garbage collection spikes, and client lockups.

The addons in this repository adhere to the following standards:

1. **Zero-Allocation in Hot Paths:** Eliminate table creations, closures, and string concatenations inside frequent update loops.
2. **Event-Driven Lifecycles:** Avoid per-frame polling whenever game events can manage state transitions.
3. **Hard Script Detachment:** Unhook `OnUpdate` scripts entirely (`SetScript("OnUpdate", nil)`) when UI components are dormant.
4. **Native Blizzard Ecosystem:** Leverage modern Blizzard C-APIs (`Settings.RegisterCanvasLayoutCategory`, `Settings.RegisterCanvasLayoutSubcategory`, `FontString:SetFormattedText`) for clean visual integration and seamless persistence.

---

## Shared Architecture & LibBigginsSuite

The shared parent settings logic and suite branding are maintained in a canonical Single Source of Truth directory:
* [`lib-biggins-suite/`](./lib-biggins-suite) - Contains the master `LibBigginsSuite.lua` and `suite-logo.jpg`.
* [`sync-suite.ps1`](./sync-suite.ps1) - One-command deployment directly from the canonical library to the local WoW Retail client.
* **Zero Duplication & Zero Dependencies:** Addon source folders in the repository remain completely free of duplicate library files. When building release archives via `package.ps1`, the latest library files are automatically bundled into each package, keeping every Biggins addon completely self-contained for CurseForge and Wago players.

---

## License

This repository is licensed under the [MIT License](LICENSE) - feel free to use, modify, distribute, or incorporate any of this code into your own projects.
