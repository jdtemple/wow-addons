# SafeRelease Biggins

**SafeRelease Biggins** is an ultra-lightweight, dedicated World of Warcraft addon designed to prevent accidental and reflexive "Release Spirit" clicks during wipes across raids, Mythic+ dungeons, and delves when combat resurrections, soulstones, or mass resurrections are available.

---

## Key Features

- **Zero-Taint Secure Design:** Safely hooks Blizzard's death popup dialogs without replacing or tainting protected Blizzard UI frame scripts.
- **Physical Click Interception:** Places an inert, non-interactive overlay button directly over the native Release button during lockouts, making early release physically impossible even with frantic mouse clicking.
- **3 Flexible Guard Modes:**
  - **Countdown Timer Delay:** Temporarily locks the Release button for a configurable duration with an active countdown (`Release (5s)...`). Breaks panic-click muscle memory without requiring extra keystrokes.
  - **Modifier-Key Hold:** Locks the Release button until `Alt`, `Shift`, or `Ctrl` is held down, displaying the assigned key directly on the button (`Hold ALT`).
  - **Hybrid Mode:** Combines both approaches: runs a visual countdown on the button with the instant modifier key bypass indicator (`Hold ALT (5s)`).
- **Full Raid Wipe Detection:** Can automatically detect when the entire raid group is dead and drop the guard for a run-back.
- **Usable Self-Resurrection Bypass:** Automatically detects when a Shaman Reincarnation, Warlock Soulstone, or other self-resurrection option is ready and leaves the dialog unblocked.
- **Modular Content Scoping:**
  - **Raids** *(protects LFR, Normal, Heroic, Mythic)*
  - **Mythic+ Dungeons**
  - **Dungeons (Normal, Heroic, Mythic 0)**
  - **Delves & Scenarios**
  - *Never blocks release in open-world questing, leveling, or PvP.*
- **Modern Blizzard Canvas Settings UI:** Integrated directly into `Game Menu -> Options -> AddOns -> Biggins AddOns -> SafeRelease` with top-right `[ Defaults ]` button, master toggle, and dynamic control attenuation.
- **Zero Overhead & Zero Dependencies:** Under 20 KB footprint, zero background update loops, and zero external framework bloat.

---

## In-Game Configuration

Configure your preferences via the native Blizzard Settings panel (**Game Menu -> Options -> AddOns -> Biggins AddOns -> SafeRelease**) or by typing:

```
/safereleaseb
```

---

## Slash Commands

Commands are available via `/safereleaseb`. In-game command help is available at any time by typing `/safereleaseb ?` or `/safereleaseb help`:

| Command                                 | Action                                                              |
| :-------------------------------------- | :------------------------------------------------------------------ |
| `/safereleaseb`                         | Prints the Settings path (`Biggins AddOns -> SafeRelease`)          |
| `/safereleaseb toggle`                  | Toggles the master release guard on or off                          |
| `/safereleaseb countdown`               | Sets guard mechanism to Countdown Timer Delay                       |
| `/safereleaseb modifier`                | Sets guard mechanism to Modifier-Key Hold                           |
| `/safereleaseb hybrid`                  | Sets guard mechanism to Hybrid (Countdown with modifier key bypass) |
| `/safereleaseb mod <alt/shift/ctrl>`    | Sets the modifier key required to unlock release                    |
| `/safereleaseb delay <1-10>`            | Sets the countdown delay duration in seconds                        |
| `/safereleaseb raids`                   | Toggles raid instance protection on or off                          |
| `/safereleaseb status`                  | Displays current addon configuration in chat                        |
| `/safereleaseb defaults`                | Restores all settings to default values                             |
| `/safereleaseb help`, `/safereleaseb ?` | Displays available in-game slash commands and descriptions          |
