# Seasonal Zeds

Choose which stock zed skins appear in KF1 survival games. A wave can share one season or mix Normal, Summer, Halloween and Christmas zeds. Stock clients already have the artwork.

## Choose a mode

Open **Seasonal zeds** in stock WebAdmin or ModernAdmin. The default, **Use server setting**, follows the game's event selection.

| Want | Choose |
| --- | --- |
| One look for the map | **Fixed season** |
| A different look each wave | **Random season each wave**. Pick the eligible seasons and whether to avoid repeats. |
| Several looks in one wave | **Mixed skins**. Weights of 1 Normal, 1 Summer, 2 Halloween and 0 Christmas give each slot a 50% chance of Halloween. |
| Event dates or themed maps | **System date** uses the server's calendar. **Map assignment** uses the first matching rule and a fallback for other maps. |

To tell players which skin rolled, set **Wave skin announcement** to **Chat** or **HUD notice**. Players and spectators see the result at the start of each random-season wave, including the Patriarch fight. The fresh-install default is **Off**.

### Christmas maps, calendar everywhere else

Choose **Map assignment**, enter the following rules, and set **Unmatched map** to **System date**. The first rule matches one map. The second also covers custom maps whose names start with `KF-Ice`.

```text
KF-EvilSantasLair=Christmas;KF-Ice*=Christmas
```

Other maps use the server's local date. A Christmas range of `1201-0106` runs from December 1 through January 6. Save during trading to apply the selection there. During combat it waits for the next lobby or trader interval. Existing zeds keep their skins. [Map patterns, date ranges and mix examples](docs/CONFIGURATION.md)

## Install

1. [Build with the KF1 SDK](DEVELOPMENT.md). Stop the server and copy `KFExtSeasons.u` and `KFExtSeasons.ucl` into `System/`.
2. Add `KFExtSeasons.Seasons` to the startup URL's `?Mutator=` list and any map-vote profiles that should run it. Leave it out of `ServerPackages`.
3. Start the server. If using the native `seasonal-zeds.so` addon, disable that addon before loading this mutator so only one component controls the season.

[Example INI](KFExtSeasons.ini.example) · [GPL-3.0-only](LICENSE)
