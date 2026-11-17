# Seasonal zeds

Choose fixed, random, mixed, calendar-based or map-specific zed appearances.
Uses stock KF1 seasonal classes and assets; clients need no download.

## Install

1. [Compile the package](DEVELOPMENT.md), then stop the server and copy
   `KFExtSeasons.u` and `KFExtSeasons.ucl` to its `System/` directory.
2. Optionally copy `KFExtSeasons.ini.example` to `System/KFExtSeasons.ini`.
   Preserve your existing INI when upgrading.
3. Add `KFExtSeasons.Seasons` to the startup URL's comma-separated `Mutator`
   list, then start the server.

```text
KF-WestLondon?game=KFMod.KFGameType?Mutator=KFExtSeasons.Seasons
```

Do not add it to `ServerPackages` or run it alongside the native
`seasonal-zeds.so` addon. No native extension is required; stock progression
restrictions still apply on stock servers.

## Choose a mode

Open **Configuration & maps → Seasonal zeds** in stock WebAdmin or ModernAdmin.

| Mode | Selection |
| --- | --- |
| Use server setting *(default)* | Leave the stock seasonal configuration in control. |
| Fixed season | Normal, Summer, Halloween or Christmas. |
| Random season each wave | One enabled season for the whole wave; optional repeat avoidance. |
| Mixed skins | Weighted mix of seasons within each wave. |
| System date | Editable date ranges using the server's local calendar. |
| Map assignment | First matching map rule, with a selectable fallback mode. |

**Saved changes apply at the next lobby/trader boundary.** Changes made during
trading apply there; existing enemies keep their appearances. Manual INI edits
require a restart.

Supports standard short, medium and long survival games. Objective mode, custom
game length and explicit special-squad lists are left unchanged. Other mods that
rewrite the same spawn tables can conflict.

See [configuration and examples](docs/CONFIGURATION.md) for ratios, calendar
syntax, map rules and timing. Remove the startup mutator entry and restart to
uninstall; the original stock season setting is preserved.

[Build instructions](DEVELOPMENT.md) ·
[GPL-3.0-only](LICENSE)
