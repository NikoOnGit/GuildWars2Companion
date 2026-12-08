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