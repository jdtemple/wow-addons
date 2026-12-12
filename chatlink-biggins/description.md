# ChatLink Biggins

**ChatLink Biggins** is an ultra-lightweight, dedicated World of Warcraft addon designed to make web links shared in chat clickable for instant copy-pasting (`Ctrl+C` -> `Enter`) and display native player tooltips when hovering over character names in chat. *(Includes experimental support for **World of Warcraft: Forever (`16001`)** - please report any issues!)*

---

## Why ChatLink Biggins?

Many legacy chat addons bundle dozens of megabytes of unwanted features (custom spellbook journals, minimap icons, language filters, chat re-skinning) that conflict with modern Blizzard Edit Mode and risk throwing Lua errors.

**ChatLink Biggins provides essential chat quality-of-life enhancements with zero bloat and 100% native Blizzard styling.**

---

## Key Features

- **Player Name Hover Tooltips:** Moving your mouse over any player name in chat displays their tooltip using the native `GameTooltip` frame.
  - **Party & Raid Members (Tier 1):** Resolves live unit tokens and calls `GameTooltip:SetUnit()`, automatically inheriting enhancements from tooltip addons like **MouseOverTooltip** (item level, spec, mount, class borders).
  - **Distant / Out-of-Zone Players (Tier 2):** Uses `GetPlayerInfoByGUID()` to render a clean, stock-styled identity card showing class color, race, realm, and guild info without throwing errors or blank lines.
- **Draggable Blizzard Factory Dialog:** Authentic Blizzard factory dialog frame that is freely draggable with left-click. Position is automatically remembered across sessions and reloads, with a 1-click `[ Reset Position ]` button in settings.
- **Single-Pattern Protocol Isolation:** Matches standard web protocols (`https://` and `http://`) with strict boundary isolation (`[^%s|]+`). Eliminates pattern collisions, chat loops, and false positives completely.
- **Sentence Punctuation Stripping:** Automatically trims trailing punctuation (`.,;:!?)[]'"`) so links copied at the end of sentences remain clean and valid in your browser.
- **Pipe Escape Protection:** Safely respects WoW's internal `|` escape sequences, ensuring item links, spell links, and player names immediately adjacent to a URL are never corrupted.
- **Fast 0.001ms Exit:** For messages without web links, the filter exits immediately via substring check without creating any string allocations or garbage collector churn.
- **Modern Blizzard Canvas Settings UI:** Integrated directly into `Game Menu -> Options -> AddOns -> Biggins AddOns -> ChatLink` with top-right `[ Defaults ]` button, feature toggles, and dynamic control attenuation.
- **Zero Overhead & Zero Dependencies:** Under 35 KB memory footprint, 0.00% CPU overhead, and zero external Ace3 bloat.

---

## How It Works

1. **Web Links:**
   - A player shares a web link starting with `https://` or `http://` in any chat channel (Guild, Raid, Party, Whisper, Communities, Say, or General).
   - The link is automatically highlighted in cyan (e.g. `[https://discord.gg/xyz]`).
   - Click the link in chat -> A native Blizzard popup opens with the full URL **already selected and focused**.
   - Press **`Ctrl+C`** and tap **`Enter`** (which dismisses the box).
   - Paste the link directly into your web browser!
2. **Player Hover Tooltips:**
   - Hover your mouse over any character name in chat.
   - For party and raid members, see their full live unit tooltip with ilvl and spec.
   - For cross-zone players and strangers, see a clean, stock identity card.

---

## Slash Commands

Commands are available via `/chatlinkb`. In-game command help is available at any time by typing `/chatlinkb ?` or `/chatlinkb help`:

| Command                           | Action                                                     |
| :-------------------------------- | :--------------------------------------------------------- |
| `/chatlinkb`                      | Prints the Settings path (`Biggins AddOns -> ChatLink`)    |
| `/chatlinkb toggle`               | Toggles ChatLink Biggins master enable state               |
| `/chatlinkb tooltips`             | Toggles player tooltips on name hover                      |
| `/chatlinkb brackets`             | Toggles `[ ]` brackets around chat links                   |
| `/chatlinkb reset`                | Resets popup dialog position to screen center              |
| `/chatlinkb status`               | Displays current addon configuration in chat               |
| `/chatlinkb defaults`             | Restores all settings to default values                    |
| `/chatlinkb help`, `/chatlinkb ?` | Displays available in-game slash commands and descriptions |

---

## Part of the Biggins AddOns Suite

ChatLink Biggins is part of the **Biggins AddOns** suite for World of Warcraft. Every addon in the suite is built from the ground up for maximum CPU efficiency, zero garbage collector churn, and seamless native Blizzard UI integration.
