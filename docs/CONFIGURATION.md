# Seasonal zeds configuration

[Install](../README.md)

Use **Configuration & maps → Seasonal zeds** in WebAdmin or ModernAdmin.
Settings use standard PlayInfo and persist in `System/KFExtSeasons.ini`,
section `[KFExtSeasons.Seasons]`.

## Defaults

| Setting | Default | Used by |
| --- | --- | --- |
| Skin selection | Use server setting | Mode selector |
| Fixed / fallback season | Normal | Fixed mode and empty-pool fallback |
| Include Normal / Summer / Halloween / Christmas | All on | Random season each wave |
| Avoid consecutive repeats | On | Random season each wave |
| Wave skin announcement | Off | Random season each wave, including map rules or fallback that select it |
| Normal / Summer / Halloween / Christmas weight | 1 each | Mixed skins |
| Summer dates | `0601-0831` | System date |
| Halloween dates | `1001-1031` | System date |
| Christmas dates | `1201-1231` | System date |
| Map assignments | Themed stock maps in the example INI | Map assignment |
| Unmatched map | Fixed | Map assignment fallback |

## Fixed and random

Fixed uses the selected season for every wave. Random chooses one season for
the entire next wave, including the boss wave, uniformly among the enabled
choices. Repeat avoidance excludes the previous season when another is available.
One enabled season repeats; an empty pool uses the fixed/fallback season.

**Wave skin announcement** controls what connected players and spectators see when combat starts.

| INI value | In game |
| --- | --- |
| `Off` | Silent (fresh-install default). |
| `Chat` | A line in the text feed and console, e.g. `Wave 4 - Halloween zeds`. |
| `HUD` | A fading notice in the stock gameplay message slot, e.g. `Boss wave - Christmas Patriarch`. Another gameplay notice can replace it. |

Each random-season wave announces once, even when the same skin rolls twice. The message uses the final selection made during trading, including the fixed skin if the random pool is empty. Changing the announcement setting alone preserves the roll. Saving during combat affects the next random-season wave. Players who join during combat see their first announcement when the next eligible wave starts.

## Mixed skins

Weights apply to individual regular/special squad slots while keeping each
monster's type. They are relative probabilities, not exact quotas:

| Normal : Summer : Halloween : Christmas | Expected mix |
| --- | --- |
| `1 : 1 : 1 : 1` | Equal chance of each season |
| `1 : 1 : 2 : 0` | 25% Normal, 25% Summer, 50% Halloween, no Christmas |
| `0 : 0 : 0 : 0` | Use the fixed/fallback season |

Weights clamp to 0–10000. Random-mode checkboxes and repeat avoidance do not
affect Mixed. The boss gets one weighted appearance; its stock reinforcement
tables are mixed too. Queued partial packs retain their choices across retries.

## Calendar rules

Use inclusive `MMDD-MMDD` ranges, separated by commas:

| Value | Meaning |
| --- | --- |
| `1201-0106` | December 1 through January 6, crossing New Year |
| `0601-0630,0801-0831` | June and August |
| Empty | Disable this season's calendar selection |

The clock and timezone come from the server process/container. Malformed ranges
are ignored. Overlaps resolve **Christmas → Halloween → Summer**; no match uses
the fixed season. Each date field accepts up to 256 characters. Defaults are
editable example schedules, not official event dates.

## Map assignments

Match the map filename without `.rom`, case-insensitively. `*` matches any text;
without it, the name must match exactly. The first valid matching rule wins.
Separate rules with semicolons:

```text
KF-EvilSantasLair=Christmas;KF-Ice*=Christmas;KF-AbusementPark=Summer;KF-HillbillyHorror=Halloween;KF-MyArena=Mixed
```

Choices: `Normal`, `Summer`, `Halloween`, `Christmas`, `Mixed`, `Date`,
`RandomWave`, `Server`, `Fixed`. Invalid entries are skipped.
**Unmatched map** offers Fixed, Date, Mixed, RandomWave or Server.

For themed maps with a calendar everywhere else, select **Map assignment** and
**System date** fallback. Rules are explicit: the mod does not infer themes from
textures, names or release dates. The map-rules field accepts up to 2048 characters.

## Timing and ownership

| Action | Result |
| --- | --- |
| Save during combat | Wait until the next lobby/trader boundary. |
| Save during trading | Apply during that interval. A save in the final instant may wait one more wave. |
| Cross a calendar date boundary | Reevaluate at a safe boundary, never reskin live zeds. |
| Start another map/process | Make a fresh random choice; the chosen random season is not persisted. |
| Edit an INI on disk | Restart required. WebAdmin saves update in-memory defaults. |
| Choose Use server setting | Restore the preserved stock selection at the next safe boundary. |

The boundary check runs every 0.1 seconds. Random selection stays stable through
combat and trading unless settings change. The mod does not overwrite stock
`SpecialEventType`. ModernAdmin's **Game & map** season dropdown controls that
underlying next-map setting; use the mutator's section while a managed mode is active.

## Compatibility

Standard short/medium/long survival is supported. Objective mode, custom lengths
and explicit special-squad lists are logged as unsupported and left alone.
Managed modes rebuild standard spawn lists and clear old queued squads at safe
boundaries; they do not change difficulty, monster types, kills or wave counts.

Unknown/custom monster classes remain intact. Enemies directly spawned by another
mod keep the classes that mod selects. Mods rewriting the same spawn tables may
conflict. Mixing existing stock seasonal classes needs no client mod; adding new
models or textures would require client content.

This mutator has no native-extension dependency. If using that extension, leave
`seasonal-zeds.so` unselected so both components do not control the same state.
The mutator itself does not change stock progression restrictions, authentication
or Steam behavior.
