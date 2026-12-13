# Biggins AddOns

<p align="center">
  <img src="logo.jpg" alt="Biggins AddOns" width="320">
</p>

Welcome to the **Biggins AddOns** suite for *World of Warcraft* (Midnight & The War Within).

This repository houses a collection of performance-focused addons and custom tools built with a strict emphasis on **zero-allocation programming, CPU efficiency, native Blizzard UI integration, and cohesive aesthetic design**.

All projects here are open source and shared freely under the [MIT License](LICENSE) for the community to use, fork, or incorporate into upstream projects. All addons in the suite are available for download on [CurseForge](https://www.curseforge.com/members/biggins_whisperwind/projects).

---

## Projects in this Repository

1. **[Angler Biggins](./angler-biggins)** - Automates Underlight Angler water walking, fish form, swim speed, underwater breathing, and one-click dual-pole swapping.
2. **[AutoJoin Biggins](./autojoin-biggins)** - Configurable auto-accept for party invitations from Guildmates, Character Friends, and Battle.net contacts, with chat channel priming.
3. **[ChatLink Biggins](./chatlink-biggins)** - Makes web URLs in chat clickable for native `Ctrl+C` copying and displays player unit/identity tooltips on chat name hover.
4. **[Knowledge Biggins](./knowledge-biggins)** - One-click popup button for profession knowledge items, openable reward pouches/lockboxes, housing decor, mounts, and toys, with a loot-only voice/sound alert and block list.
5. **[Perf Biggins](./perf-biggins)** - Tri-bar FPS, World Latency, and Home Latency telemetry HUD with horizontal/vertical stacking and zero Lua garbage generation.
6. **[SafeRelease Biggins](./saferelease-biggins)** - Guards the Release Spirit button against accidental wipe releases in raids, Mythic+, and delves via countdown, modifier hold, or hybrid mode.
7. **[Speed Biggins](./lazyspeed-biggins)** - Flight, swim, and movement speedometer with Skyriding Vigor HUD and an optional mechanical Trip Meter.
8. **[SummonPet Biggins](./summonpet-biggins)** - Event-driven companion pet summoner with 1-click pet pinning, native keybinding, and automatic stealth/instance dismissal.
9. **[UI Biggins](./ui-biggins)** - Flat action bars, spell flyout labels, TellMeWhen skinning, global font replacement, Master Volume Control, Nixie Tube Clock, and Playtime Counter.

---

## Unified In-Game Settings (`Biggins AddOns`)

All nine addons automatically register under a unified parent category in the native Blizzard settings menu (`Escape -> Options -> AddOns`):

```text
[-] Biggins AddOns
    Angler
    AutoJoin
    ChatLink
    Knowledge
    Perf
    SafeRelease
    Speed
    SummonPet
    UI
```

* **Parent Landing Page:** Clicking `Biggins AddOns` presents the suite overview and installed modules list (use the left-hand sidebar tree to open individual addons).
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

## Manual Installation

### From a Release Archive (Recommended)
1. Download the `.zip` for the addon you want from [CurseForge](https://www.curseforge.com/members/biggins_whisperwind/projects) (or GitHub Releases).
2. Extract the addon folder (for example `AnglerBiggins\` or `UIBiggins\`) into your World of Warcraft `AddOns` directory:
   ```text
   World of Warcraft\_retail_\Interface\AddOns\
   ```
3. Launch World of Warcraft or type `/reload` if already in-game.

### From a Cloned Repository (PowerShell)
Because `LibBigginsSuite` is bundled at build time rather than duplicated in every source folder, run `package.ps1 -Install` inside an individual addon directory, or run [`package-all.ps1`](./package-all.ps1) from the repository root to package and install all 9 addons at once:
```powershell
# Install a single addon:
cd angler-biggins
.\package.ps1 -Install

# Or install the entire suite from the repo root:
.\package-all.ps1 -Install
```

---

## License

This repository is licensed under the [MIT License](LICENSE) - feel free to use, modify, distribute, or incorporate any of this code into your own projects.
