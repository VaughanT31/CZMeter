# Changelog

## 0.8.0

- **Training dummy practice:** hit a training dummy for at least 20 seconds and, when the fight ends, one chat line gives your DPS, your best today and your best for the spec you're in, or says you just set a new best and by how much. `/cz dummy` lists your last 20 dummy fights for the spec, and `/cz dummy reset` clears them.
- **Run benchmark:** after a timed or untimed Mythic+ key, one chat line puts your DPS (HPS as a healer) over the whole run against the top Warcraft Logs players of your spec in that dungeon, for example "your Fire Mage is 82% of the top Fire players there (usually at +19)". `/cz bench` shows the last one again. The numbers come with the addon and are refreshed with each update.
- Both chat lines can be turned off on the Display page.

## 0.7.0

- **Report to chat:** the window menu (the cog) has **Report to chat**: pick Group, Guild or Say and the top 3, 5 or 10, and the window's numbers go to chat with each player's total, per second and share. Group picks instance, raid or party chat for you. Also `/cz report`, for example `/cz report guild 10`. It works out of combat, when the game lets addons post.
- **Copy these numbers** now includes per second too.
- **12.1.5 dropped:** patch 12.1.7 is live, so the addon no longer lists 12.1.5 as a supported version.

## 0.6.0

- **Personal bests:** after each boss kill, your DPS (HPS as a healer) is saved against that boss, difficulty and spec, with the key level in Mythic+. Every dungeon boss counts on its own, not just the whole run. One chat line says whether you beat your best and by how much, your row's hover card and details show your best, and `/cz pb` lists them for the spec you're in.
- **Death recap:** on the Deaths meter, click a death to see the last hits before it, newest first: how long before the death, the spell, who cast it, the amount, overkill and health left. **Full recap** opens Blizzard's own recap with every hit.
- **Deaths after a wipe:** after a wipe, one chat line per death in order, with what killed them and when in the fight.
- Both chat lines can be turned off on the Display page.
- **Item levels read once per key or raid:** each player's item level is read once and kept while you're in the dungeon or raid, then read again after you leave. They're also remembered between sessions now, so badges show straight away after a /reload.
- Ready for patch 12.1.7.

## 0.5.0

- **Compare to the last pull:** after a fight, the details panel and the hover card show how a player did against their previous pull on the same boss, as a percentage (per second, or the total for metrics without one), plus the spell that went up most and the one that went down most, for example "+4.2% vs last pull: Eviscerate +300K, Rupture -100K". Works for the current fight and any earlier pull in History. Not shown in combat, for Overall, best try or the Enemies tab, or on the first pull of a boss.

## 0.4.0

- **Hover a row for a quick look:** hovering a player's row shows a short breakdown above the window: their total, per second, share and rank, and their top 8 spells. Clicking still opens the full details. Your own card works in combat. Other players' cards show their totals in combat, and their spells once combat ends if the game won't give them sooner. Turn it off with "Show details when hovering a row" on the Display page of the options.
- **Spell names and icons in combat:** your own spells in the details panel and the hover card now show their names and icons during combat, instead of "Spell".

## 0.3.2

- **Update checks in addon managers:** the addon now carries its CurseForge project ID, so addon managers that read it can match it to CurseForge and tell you when an update is out.

## 0.3.1

- **WoW Forever:** CZ Meter now runs on WoW Forever too. It has the same built-in meter as Retail, so everything works the same way.
- **Windows side by side share one height:** a window attached to the left or right of another now matches its height, and dragging the height on either one resizes both.
- **Borders:** the left border of an attached window no longer goes missing at some UI scales. Borders and the gap between windows now line up with whole screen pixels.

## 0.3.0

- **Always show me:** a new option in each window's menu (the cog), on by default. Your own row stays in sight: when your DPS is below the rows in view, or the window is too short to reach you, your row takes the bottom line, at your real rank. Turn it off to see only the top rows.

## 0.2.1

- Combat log options: the "I've cleared my logs" button no longer sits on top of the hours logged line.

## 0.2.0

First public release.

**The meter**
- Live bars and numbers through boss fights and Mythic+ keys, built on the game's own meter data so totals match Blizzard's.
- Every metric: damage, healing, absorbs, damage taken, avoidable damage, interrupts, dispels, deaths and damage into each enemy.
- Current fight, overall total or any earlier pull, plus your group's best try on the last boss.
- Players and Enemies tabs, My DPS, a Top setting for how many rows show, and copy to chat.
- Your own row is outlined and always on the list, even below the cut.
- Item level badges next to each player, read out of combat.
- Pick which columns show (rank, spec icon, item level, per second, share) from Columns in the window menu. Share is off by default to leave room for names.
- Short (1.2M) or full (1,234,567) numbers out of combat.

**Player details**
- Click a player's row for their breakdown in that window's metric and fight: total, per second, share and rank.
- Spells, Targets and Defense tabs. Hover a spell for overkill and targets, and avoidable hits show in red.
- Your own details open any time; other players' open once combat ends.

**Windows**
- Up to 6 windows, each with its own metric, so one can show damage and another healing.
- Drag a window near another and it snaps to that edge. Snapped windows move and lock as one group, and Ungroup pulls them apart.
- Fixed height windows that scroll with the mouse wheel, or windows that grow with the number of rows.

**Skins**
- Default, Minimal and Classic built in. Change any look setting and a custom copy is saved for you.
- Export a skin as a text string to share, and import a friend's.

**Options**
- `/cz options`, the minimap button, or Esc > Options > AddOns.
- Display, Window, Bars, Text, Skins and Combat log pages, with "Editing group" to change every snapped window at once.
- Test bars fill every window with 25 made-up players, so skins can be tried anywhere.
- Optional clearing of the meter when a key starts or when you enter a new dungeon or raid.

**Combat log**
- Can start itself in raids and Mythic+ (or every dungeon and raid), with a warning if Advanced Combat Logging is off.
- Stops a log it started when you leave the instance or log out, and never touches a log you started yourself.
- Counts the hours it has logged and reminds you to clear old files from your Logs folder (after 10 hours by default, or never).

**Also**
- Light on your frame rate: a few redraws a second in combat, and none out of combat unless something changed.
- Minimap button: left click opens the options, right click shows or hides the meter, drag to move it.
- CZ Meter shows its own icon in the AddOns list.

## 0.1.1

- Much smaller window: every button now sits on one line, and the Players and Enemies tabs share a line with the column headings.

## 0.1.0

- First test version: the meter window with live bars, metric switcher, history, best try, your own row, enemy totals and copy.
