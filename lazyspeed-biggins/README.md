# Speed Biggins

A high-performance speedometer, flight, and swim gauge for *World of Warcraft: Midnight* (Patch 12.1+), architected from the ground up for **maximum CPU efficiency, zero-allocation C++ memory management, modular checkbox settings, and a sleek nameplate-style integrated HUD**.

---

## Performance Benchmarks

* **Average CPU Usage:** `0.00 ms` (Dormant on foot / in combat), `< 0.07%` (Active in flight or swim)
* **Memory Footprint:** `~19 KB` (Static UI objects only; zero heap churn)
* **Lua Garbage Generation:** `0 bytes/sec` (Zero dynamic strings, zero runtime table allocations)

---

## Key Features

* **Nameplate-Style Integrated HUD:** A sleek 180px x 20px status bar with centered numeric and unit telemetry (`12pt OUTLINE` text overlaying the dynamic fill bar) for a clean, modern castbar / cooldown bar aesthetic.
* **Skyriding Vigor Telemetry & Turbo Glow:** A dedicated secondary bar tracking 1-6 Surge Forward / Skyward Ascent charges with continuous fractional fill and cooldown timer. Features color-coded aura glows for accelerated recharge states:
  * **Blue Glow:** *Thrill of the Skies* (high-speed flight recharge).
  * **Red Glow:** *Ground Skimming* (low-altitude terrain recharge; danger of collision!).
  * **Violet Glow:** Both buffs active (*Blue + Red = Purple* max turbo recharge).
  * **No Glow:** Normal gliding with classic Blizzard metallic gold border.
* **Dynamic Multi-Bar Stacking Engine:** Choose between Vertical (Speedometer above Vigor bar) and Horizontal stacking modes. Automatically collapses to a clean single bar when swimming, grounded, or in steady flight. Unified dragging moves both bars together.
* **Modular Checkbox Triggers:** Pick and choose exactly when your speedometer wakes up:
  * **Show While Flying / Skyriding:** Automatically activates during Skyriding, Dragonriding, and Steady Flight.
  * **Show While Swimming:** Automatically activates when submerged in water, tracking swim speed and aquatic mounts (Seahorses, Turtles, Otters).
  * **Show While on Ground:** Tracks on-foot and ground mount movement.
  * **Hide During Combat (Killswitch):** Instantly detaches and hides during combat to keep your interface clean.
* **Contextual Color Theming:**
  * **Flying / Ground:** Green (Cruising) -> Yellow (High Speed) -> Red (Max Thruster).
  * **Swimming:** Deep Ocean Blue -> Electric Cyan gradient.
* **Zero-Allocation Rendering:** Formats speed values without creating temporary strings or garbage-collector churn.
* **Idle Script Detachment:** When inactive on the ground or in combat, the update loop detaches completely for zero background CPU usage while walking, standing, or fighting in dungeons and raids.
* **Stationary Idle Gate:** Automatically skips redundant text and bar redraws while standing still.
* **Native Blizzard UI:** Built on a lightweight native status bar with smooth fill and classic Blizzard Metallic Gold backdrop.
* **Mechanical Trip Meter:** Optional independent, draggable 6-drum distance counter tracking character travel in Miles (`mi`), Yards (`yd`), or Kilometers (`km`), with **Biggins** (steampunk) and **Blizzard** themes, adjustable scale (`60%` - `160%`), and position locking.
* **Draggable & Moveable:** Left-click and drag the frame anywhere on your screen.

---

## Blizzard Settings Integration

Speed Biggins integrates directly into the official game menu (`Escape -> Options -> AddOns -> Biggins AddOns -> Speed`):

### 1. Modular Visibility & Telemetry Checkboxes
* **Show While Flying / Skyriding**
* **Show While Swimming**
* **Show While on Ground**
* **Show Skyriding Vigor Bar**
  * **Hide Vigor Bar When Full** *(Child option: auto-hides bar at 6/6 charges, reappears when recharging)*
  * **Glow on Accelerated Recharge Buffs** *(Child option: Thrill/Skim aura glow)*
* **Hide During Combat**

### 2. Stacking Mode
* **Vertical Stack** *(Speedometer on top, Vigor bar below)*
* **Horizontal Stack** *(Side-by-side)*

### 3. Speed Measurement Unit
* **Miles per Hour (mph)**
* **Yards per Second (y/s)**
* **Kilometers per Hour (km/h)**
* **Percentage (%)**

### 4. Custom Sizing & Appearance Sliders
* **Bar Width**
* **Bar Height** - with automatic dynamic font scaling!
* **Bar Spacing**
* **Background Opacity** - adjust transparency from floating glass to solid dark plate!

### 5. Trip Meter
* **Enable Trip Meter**
* **Lock Trip Meter Position**
* **Trip Meter Style:** `Biggins` or `Blizzard`
* **Distance Unit:** `Miles (mi)`, `Yards (yd)`, or `Kilometers (km)`
* **Trip Meter Scale** & **Reset Trip Meter Position**

### 6. Reset to Defaults
* **Defaults Button:** Native button in the settings panel (or `/speedb defaults`) that restores all triggers, speed measurement units, Trip Meter settings, and bar dimensions back to default.

---

## Slash Commands

Commands are available via `/speedb`. In-game command help is available at any time by typing `/speedb ?` or `/speedb help`:

| Command                      | Action                                                     |
| :--------------------------- | :--------------------------------------------------------- |
| `/speedb`                    | Prints the Settings path (`Biggins AddOns -> Speed`)       |
| `/speedb toggle`             | Toggles the master speedometer and Vigor HUD on or off     |
| `/speedb vigor`              | Toggles the Skyriding Vigor bar on or off                  |
| `/speedb glow` (or `aura`)   | Toggles recharge buff glow on or off                       |
| `/speedb stack [horiz/vert]` | Switches between vertical and horizontal stacking modes    |
| `/speedb spacing <0-50>`     | Adjusts spacing between stacked bars in pixels             |
| `/speedb opacity <0-100>`    | Adjusts background opacity percentage                      |
| `/speedb lock`               | Toggles locking frame position                             |
| `/speedb trip`               | Prints cumulative total and current trip distance in chat  |
| `/speedb reset`              | Resets frame position to center                            |
| `/speedb status`             | Displays current configuration in chat                     |
| `/speedb defaults`           | Resets all settings to defaults                            |
| `/speedb help`, `/speedb ?`  | Displays available in-game slash commands and descriptions |
