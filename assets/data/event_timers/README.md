## Event timers
Timers taken from the Guild Wars 2 Wiki.  
https://wiki.guildwars2.com/index.php?title=Widget:Event_timer&action=edit

Thanks to the Guild Wars 2 Wiki and GW2.Ninja for the event timers.

### Schedule review

On 2026-12-08, compared all 24 bundled meta-event sequences and both world-boss
sequences with the wiki's [event timer data](https://wiki.guildwars2.com/index.php?title=Widget:Event_timer/data.json&action=raw).
All 798 represented UTC starts within a full day matched. Named phase durations
also matched, with these intentional differences in detail:

- Dragon's Stand shows a 30-minute start window, not the full map-meta duration.
- Dragon's End combines preparations and their Jade Maw subevents into one hour.

For future reviews, expand the wiki's initial partial sequence followed by its
repeating pattern from UTC midnight. Compare starts in `[00:00, 24:00)`, excluding
partial phases already underway at midnight and next-day lookahead. Expand local
sequences from midnight minus `offsetInMinutes`, preserving unnamed gaps.
Compare represented phases only: newer wiki events are not automatically included
in the app, and this source comparison is not an in-game or notification-delivery test.

### Chapter 4 additions (2026-12-08)

Added eleven source-backed sequences, bringing the meta-event total to 35:
Skywatch Archipelago, Wizard's Tower activities, Amnytas, Janthir Syntri,
Bava Nisos, Castoran day/night, Shipwreck Strand, Starlit Weald, Eternity's Garden,
Leyspring Hollows and public Convergence entry windows.

Use the same wiki data source above. Skywatch/Amnytas use `soto-sa`/`soto-am`,
Wizard's Tower uses `soto-wt`, Janthir uses `jw-js`/`jw-bn`, Castora uses the
`voe-*` rows, and Convergences use `public-con`. The eight existing expansion
regions remain distinct in the timer list; categories follow the bundled data.
Source-backed regression cases check every added named phase's UTC starts,
duration and next occurrence over a year boundary.

The three-hour Convergence pattern represents ten-minute public-entry windows:
Mount Balrior at 00:00 UTC, Nexus of Eternity at 01:00, and Outer Nayos at 01:30,
repeating every three hours. It is not a private-instance or encounter-duration
schedule. Inner Nayos map-progress metas and Lowland Shore have no fabricated
fixed timer. Recheck the source when game schedules change; no live-event API
or automatic wiki-data download is used by the app.