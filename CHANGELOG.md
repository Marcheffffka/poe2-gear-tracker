# Changelog

All notable changes to PoE2 Gear Tracker are listed here, newest first.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and version numbers follow [Semantic Versioning](https://semver.org/) (`MAJOR.MINOR.PATCH`):

- **MAJOR**: a change that breaks saved builds, share links or backup files
- **MINOR**: a new feature
- **PATCH**: a fix or small adjustment

Daily automatic game-data updates do not get a version of their own.

## [Unreleased]

## [1.8.1] - 2026-12-22

### Fixed

- Trade filters now use the local or global version of a mod to match the item type (accuracy, attack speed, critical hit chance and spirit on weapons; armour, evasion and energy shield on armour; block chance on shields). Local mods are marked "(local)" in the filter list. Tiers for these mods follow the same rule.

## [1.8.0] - 2026-12-22

### Added

- "Listed" has the same five choices as the trade site: Instant Buyout and In Person, Instant Buyout, In Person (Online in League), In Person (Online), and Any.

### Changed

- "Listed" starts on Instant Buyout and In Person, like the trade site. A choice you made earlier is kept.

## [1.7.0] - 2026-12-21

### Added

- The "Still to buy" list can be collapsed, shows how many items are left, and remembers whether it was open.

### Changed

- The **Build** menu is now called **Actions**.

## [1.6.0] - 2026-12-21

### Added

- Backup and restore in Settings: download all builds, bought ticks, trade filters and settings as one file, then add it to or replace what is saved.

## [1.5.0] - 2026-12-21

### Added

- Amulet anoints can be selected as trade filters.

### Fixed

- "Allocates ..." lines, such as those on Megalomaniac, were missing from the trade filters.

## [1.4.0] - 2026-12-20

### Added

- "Hide bought" toggle that leaves only the items you still need.

### Fixed

- A bought tick could be lost if the page was reloaded right after ticking.

## [1.3.0] - 2026-12-20

### Added

- Settings window: default minimum and maximum, default corrupted filter, which filters start ticked on rare items, whether share links include bought ticks, and resets.

### Changed

- The "Default min" choice moved from the item panel to Settings.

## [1.2.0] - 2026-12-20

### Added

- Game data (mods, uniques and item art) is checked every day and updated automatically.

## [1.1.0] - 2026-12-20

### Added

- Share link that opens the page with your build loaded, with the option to include bought ticks.

### Changed

- Share link, Rename and Delete are grouped in one menu.

## [1.0.0] - 2026-12-20

First public release.

### Added

- Import of Path of Building 2 export codes, with several saved builds that can be renamed and deleted.
- Equipment layout with item art, prefix and suffix tiers, and roll ranges.
- Bought checklist with progress and a "Still to buy" list.
- Trade site links with selectable mods, minimum and maximum values, and league, listing and corrupted filters.

[Unreleased]: https://github.com/Marcheffffka/poe2-gear-tracker/compare/5583a80...main
[1.8.1]: https://github.com/Marcheffffka/poe2-gear-tracker/compare/788e90e...5583a80
[1.8.0]: https://github.com/Marcheffffka/poe2-gear-tracker/compare/60c4af4...788e90e
[1.7.0]: https://github.com/Marcheffffka/poe2-gear-tracker/compare/9eb5e8e...60c4af4
[1.6.0]: https://github.com/Marcheffffka/poe2-gear-tracker/compare/dbf6e66...9eb5e8e
[1.5.0]: https://github.com/Marcheffffka/poe2-gear-tracker/compare/dc4fd61...dbf6e66
[1.4.0]: https://github.com/Marcheffffka/poe2-gear-tracker/compare/abd0cb1...dc4fd61
[1.3.0]: https://github.com/Marcheffffka/poe2-gear-tracker/compare/c25841b...abd0cb1
[1.2.0]: https://github.com/Marcheffffka/poe2-gear-tracker/compare/40fc744...c25841b
[1.1.0]: https://github.com/Marcheffffka/poe2-gear-tracker/compare/1b449c3...40fc744
[1.0.0]: https://github.com/Marcheffffka/poe2-gear-tracker/commit/1b449c3
