# Knowledge Biggins

**Knowledge Biggins** is a lightweight, low-maintenance World of Warcraft addon that provides an instant, one-click popup button to study and consume profession knowledge items (like shards, dragon/void shards, treatises, and skill books) directly from your bags without menu diving.

---

### Key Features

* **Universal Tooltip Detection:** Reads live tooltip text directly from the game engine using standard Blizzard pattern matching. Works out of the box for Mining, Herbalism, Skinning, crafting treatises, and one-time treasure books across all expansions. No static item ID databases to maintain!
* **Auto-Detect Openable Containers & Pouches:** Automatically queues click-to-open containers, satchels, coin purses, and delve reward pouches (`<Right Click to Open>`) for instant one-click opening.
* **Zero-Config Profession Drawer (`Ctrl + Left-Click`):** Hold `Ctrl + Left-Click` on the floating button to open a compact drawer of your learned professions (Primary 1 & 2, Cooking, Fishing Journal, and Archaeology).
* **Auto-Detect Decor, Mounts & Toys:** Automatically queues Midnight Player Housing Decor (one-click deposit into House Chest), learnable Mounts, and learnable Toys with built-in "Already known" duplicate protection.
* **Loot-Only Sound Alerts:** Plays a customizable audio cue when qualifying items are looted (without spamming on login or bank/mail withdrawals).
* **One-Click Ignore (Block List):** Hold `Alt + Right-Click` on the button or drag items directly into Settings to block unwanted items from showing.
* **Dedicated Block List Manager Window:** A movable, scrollable manager window with full item links, icons, item IDs, and one-click unblocking. Supports infinite items and universal drag & drop anywhere on the window. Open via `[Manage Block List...]` in Settings or `/knowledgeb blocklist`.
* **Full Reagent Bag Compatibility:** Automatically scans all bags including Bag 5 (Reagent Bag), ensuring complete compatibility with unified inventory addons (Baganator, Bagnon).
* **Native Blizzard Keybindings:** Assign a dedicated shortcut in `Options -> Keybindings -> Knowledge Biggins` to consume queued items directly from your keyboard.
* **One-Click Consumer:** When an unstudied knowledge item is in your bags, a clean button appears. Click it once to study the item on the spot.
* **Auto-Advancing Queue & Consecutive Item Grouping:** Configurable queue sorting (**Category**, **Loot Order**, **Name**, **Quality**). The queue dynamically re-sorts whenever new items enter your bags, while identical items stay grouped together until all copies in bags are consumed.
* **Live Tooltip Queue Preview & Auto-Refresh:** Hovering over the button displays the upcoming queue with item names, stack counts `(xN)`, and a green active pointer `>`. As items are consumed, the tooltip refreshes in real time without moving your cursor away.
* **Held-Cursor Click & Drop Protection:** Intercepts clicks and drops when holding an item on your cursor, safely clearing the cursor back to your bags and outputting a chat notice directing you to the Block List instead of accidentally consuming the active item.
* **Fully Draggable & Movable:** Hold **`Shift + Left-Click Drag`** to reposition the button anywhere on your screen. Your position is saved automatically between sessions.
* **Native Blizzard UI Scaling:** Seamlessly inherits and auto-scales with Blizzard's Graphics -> UI Scale slider, maintaining action bar scale at all times.
* **Zero Combat Taint:** Strictly respects Blizzard combat lockdown. If items enter your bags during combat, button updates are deferred until combat ends.

---

### Slash Commands

* `/knowledgeb` - Print the Settings path (`Biggins AddOns -> Knowledge`).
* `/knowledgeb list` - Print the ordered queue of items in your bags to chat.
* `/knowledgeb blocklist` - Open the dedicated Block List Manager window.
* `/knowledgeb toggle` - Toggle the addon enabled or disabled.
* `/knowledgeb lock` - Toggle locking the button position (prevents dragging).
* `/knowledgeb show` - Toggle always showing the button even with an empty bag.
* `/knowledgeb ignore` or `/knowledgeb block` - Block the currently displayed item.
* `/knowledgeb sort [name|category|quality|loot]` - Set or view queue sorting order.
* `/knowledgeb clear` - Clear all blocked items.
* `/knowledgeb reset` - Reset the button position to default center screen.
* `/knowledgeb scan` - Force an immediate bag scan for unconsumed knowledge items.
* `/knowledgeb help` or `/knowledgeb ?` - Show available slash commands.
