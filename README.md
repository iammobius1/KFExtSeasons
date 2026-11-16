# Seasonal zeds

An independent, server-only KF1 mutator for fixed, random, mixed, calendar-based
or map-assigned seasonal appearances.
It uses stock zed classes and assets. Players need no client mod or download.
The native `seasonal-zeds.so` plugin remains a separate native-plugin example;
this mod does not depend on it or on any native extension API.

## Install

1. Stop the dedicated server.
2. Put `KFExtSeasons.u` and `KFExtSeasons.ucl` in its `System/` directory.
3. Optionally copy `KFExtSeasons.ini.example` to `System/KFExtSeasons.ini`.
4. Add `KFExtSeasons.Seasons` to the startup URL's comma-separated mutator list,
   preserving existing entries:

   ```text
   KF-WestLondon?game=KFMod.KFGameType?Mutator=KFExtSeasons.Seasons
   ```

Do not add it to `ServerPackages`. These instructions assume a normal contained
server installation. On a layered installation, put the files in the chosen instance's
writable layer instead.

If using the native server extension, omit `seasonal-zeds.so` from the selected
plugins for this instance. Its separately saved selection could compete with the
mod. The neutral extension loads no plugins by default. To select progression
preservation and recording, for example, use their actual paths:

```sh
export KFEXT_PLUGINS=/path/to/extension/progression-preservation.so:/path/to/extension/match-recorder.so
```

An empty `KFEXT_PLUGINS` loads no native plugins, including preservation; stock
progression restrictions then apply. Alternatively select the addons through
`KFEXT_CONFIG` with `KFEXT_PLUGINS` unset.

On an unpatched server the mutator still works, but ordinary custom-mutator
progression restrictions apply. This package does not change VAC, authentication,
client guards or Steam behavior.

## Configure in WebAdmin or ModernAdmin

Open the **Seasonal zeds** configuration section. In ModernAdmin it is under
**Configuration & maps**. The controls are standard PlayInfo fields, with native
Save/Accept handling and timing descriptions. No special frontend code or
additional web service is needed.

| Setting | Default | Effect |
|---|---|---|
| Skin selection | Use server setting | Leave the stock seasonal configuration in control. |
| Fixed / fallback season | Normal | Used by Fixed mode, or if the random pool is empty. |
| Include normal / Summer / Halloween / Christmas | All enabled | Allowed seasons for Random season each wave. |
| Avoid consecutive repeats | Enabled | Exclude the last selected season when the pool contains another choice. |
| Mixed: normal / Summer / Halloween / Christmas weight | 1 each | Relative probabilities for individual stock spawn slots in Mixed mode. |
| Summer date ranges | `0601-0831` | June 1 through August 31, inclusive. |
| Halloween date ranges | `1001-1031` | October, inclusive. |
| Christmas date ranges | `1201-1231` | December, inclusive. |
| Map assignments | Several themed stock maps | Ordered `pattern=choice` rules, separated by semicolons. |
| Unmatched map | Fixed season | Fallback when no valid map rule matches. |

**Fixed season** uses the selected season for every wave. **Random season each
wave** chooses one season for the entire upcoming wave, including the boss wave.
It is not a random skin for each individual zed. Selection is uniform among the
remaining allowed choices. A single enabled season repeats; an empty pool uses
the fixed/fallback season.

**Mixed skins** assigns a stock seasonal class to each regular/special squad slot
while retaining its monster type. Weights are relative: `1:1:2:0` gives expected
proportions of 25% normal, 25% Summer, 50% Halloween and no Christmas. They do not
need to add to 100. Zero excludes a season; all zero uses the fixed season.
Values are clamped to 0..10000. These are probabilities, not exact per-wave quotas.
The RandomWave checkboxes and repeat-avoidance option do not affect Mixed mode.
The boss gets one weighted appearance, and its stock reinforcement tables are
mixed too. Already queued partial packs retain their choices across retries.

**System date** uses the engine's server-local calendar, including the timezone
visible to the server process/container. It does not use the player's clock or
query an online holiday service. Use inclusive `MMDD-MMDD` ranges, separated by
commas. For example `1201-0106` includes December and January 1 through 6;
`0601-0630,0801-0831` includes June and August. Empty disables that season's
calendar selection; malformed ranges are ignored. If ranges overlap, Christmas
wins over Halloween, which wins over Summer. No match uses the fixed season.
Date changes are reevaluated at a safe boundary, so midnight never reskins a live
wave. The supplied dates are editable example schedules, not official event dates.

**Map assignment** matches the map filename without `.rom`, case-insensitively.
`*` matches any text; a name without `*` is exact. The first valid matching rule
wins. Rules are explicit; the mod does not infer a custom map's theme from its
textures, title or release date. Example:

```text
KF-EvilSantasLair=Christmas;KF-Ice*=Christmas;KF-AbusementPark=Summer;KF-Steamland=Summer;KF-HillbillyHorror=Halloween;KF-MyArena=Mixed
```

Available choices are `Normal`, `Summer`, `Halloween`, `Christmas`, `Mixed`,
`Date`, `RandomWave`, `Server`, and `Fixed`. Invalid entries are skipped. The
Unmatched map dropdown provides Fixed, Date, Mixed, RandomWave or Server fallback.
Use **Map assignment + System date fallback** for themed-map overrides with a
calendar schedule everywhere else. MapRules supports up to 2048 characters in
WebAdmin; each date-range field supports 256. No frontend-specific code is needed.

Changes saved during combat wait until the next lobby/trader boundary, after the
wave ends and before the next wave's spawning. Changes during the trader interval
apply there. The boundary check runs every 0.1 seconds; a save in the final instant
before combat can wait until the following boundary. Existing enemies are never
reskinned, replaced or killed. There is no server restart or map change for normal
between-wave selection. The random choice is held stable during combat and during
the trader interval unless you edit the settings.

Settings persist in `[KFExtSeasons.Seasons]` in `KFExtSeasons.ini`. WebAdmin saves
update class defaults immediately; manual disk edits require restarting. The
random choice itself is not saved: the next process/map makes a fresh choice.

The mod preserves KF1's stock `SpecialEventType` configuration. While a managed
mode is selected, use this configuration section to control skins; ModernAdmin's
older Game & map season dropdown still edits the underlying stock next-map setting.
Choosing **Use server setting** restores that setting at the next safe boundary,
then leaves stock behavior in control.

## Compatibility and mixing

Standard short, medium and long survival matches are supported. Objective mode,
custom game length and explicitly configured special-squad lists are left alone
and logged as unsupported, rather than silently rewriting custom game definitions.
The mod rebuilds normal/special spawn lists, clears old queued squads at the safe
boundary and selects the corresponding stock fallback monster. Seasonal variants
are actual stock classes, not arbitrary texture replacements.

Different stock seasonal classes coexist within the same wave without a
supporting client mod. Mixed mode edits future spawn templates, without replacing
live actors or adjusting kills, difficulty, monster types or wave counts.
Unknown/custom monster classes are left intact. Enemies directly created by other
mods keep the classes those mods specify; Mixed mode governs the standard
survival spawn tables. Other mods that also rewrite those tables can conflict.
Entirely new models/textures would require the corresponding client content.

To uninstall, remove the mutator from the launch URL and restart. The original
stock season setting has not been overwritten by this mod.

## Build

Build commands below run from the companion `kf1-server-extension` repository
root, with this independent checkout at `mods/KFExtSeasons`. See
[development instructions](DEVELOPMENT.md) for checkout layout and Git workflow.


```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File tools/compile-script.ps1 -SdkDirectory PATH_TO_KF1_SDK -Package KFExtSeasons -SourceDirectory mods/KFExtSeasons
powershell.exe -NoProfile -ExecutionPolicy Bypass -File tools/package-mods.ps1 -Package KFExtSeasons
```

The build uses a disposable copy of the owned SDK and produces
`build/mods/KFExtSeasons.zip`. The original game installation is not edited.
The `.u` is platform-independent UnrealScript; the supplied helper invokes the
Windows SDK compiler.

## License

This mod's original source code and documentation are licensed under
**GPL-3.0-only**. See [LICENSE](LICENSE) for the full license text.
