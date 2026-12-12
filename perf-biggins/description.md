# Perf Biggins

**Perf Biggins** is an ultra-lightweight, dedicated World of Warcraft HUD addon that displays a sleek tri-bar gauge for **FPS**, **World Latency**, and **Home Latency** with zero memory churn and instant responsiveness. *(Includes experimental support for **World of Warcraft: Forever (`16001`)** - please report any issues!)*

### Features
- **Integrated Tri-Bar HUD:** Real-time telemetry for FPS, World ping, and Home ping in a single cohesive unit.
- **Isolate Network Issues:** Comparing World latency (combat & mechanics) and Home latency (realm connection) makes diagnosing lag spikes instant.
- **Dynamic Color Shifts & Auto-Scale:** Clean, color-coded bars for optimal (green), acceptable (yellow), and critical (red) thresholds with auto-detection for 60Hz, 144Hz, 240Hz+ monitors.
- **Zero Garbage Collection:** Uses pre-cached format pointers and native C++ formatting with zero Lua string allocations.
- **Configurable Stacking Mode:** Switch effortlessly between classic **Vertical** (nameplate stack) and **Horizontal** (side-by-side ribbon) layouts with unified frame dragging.
- **Independent Bar Toggles:** Turn off any bar you don't need; visible bars collapse seamlessly and the container resizes automatically.
- **Background Opacity Slider:** 1% step slider (0% - 100%) to customize background transparency, supporting transparent floating glass or solid dark backing.
- **Draggable & Lockable:** Drag anywhere on screen with Left-Click and lock in place via settings.
- **Blizzard Gold Styling:** Styled to match the dark slate and metallic gold aesthetic of LazySpeed Biggins.
- **Native Settings UI:** Full configuration panel under **Game Menu -> Options -> AddOns -> Biggins AddOns -> Perf**.
- **Slash Commands:** Quick toggles and status checks via `/perfb`.

---

## In-Game Configuration

Configure your preferences via the native Blizzard Settings panel (**Game Menu -> Options -> AddOns -> Biggins AddOns -> Perf**), or view available slash commands with:

```
/perfb ?
```
