# PoE2 Gear Tracker

A small web page for planning gear in **Path of Exile 2**. Paste a Path of Building 2 export code and it shows every item of the build in its slot, with art, prefix/suffix tiers and roll ranges, and lets you tick off what you have already bought.

**Use it:** open the GitHub Pages link of this repository (see "Hosting" below), or open `index.html` through any static web server.

## Features

- **Import a build:** paste a Path of Building 2 export code (*Export → Generate → Copy*). Several builds can be kept; the **Actions** menu next to the build picker has Share link, Rename and Delete.
- **Share a build:** *Actions → Share link* makes a link that opens this page with the build loaded. The build travels inside the link (after `#`), so it is never uploaded anywhere. Your bought ticks can be included too (on by default); they show for anyone who has not saved that build yet.
- **Equipment layout:** weapons, armour, jewellery, charms, flasks, weapon swap and socketed tree jewels.
- **Item details:** item art, prefix / suffix / corrupted labels, tier (T1 = best), the roll range of each mod and how good your roll is.
- **Bought checklist:** tick items as you buy them; progress and a "still to buy" list are kept per build. "Hide bought" (next to the progress bar) collapses bought items to empty slots so you see only what is left.
- **Trade search links:** opens the official PoE2 trade site with the item's stats filled in.
  - League and listing type (the same choices as the trade site) for the whole page.
  - For each item: choose which mods are included, edit min / max, pseudo totals (resistances, life, attributes…), allocated passives (Megalomaniac, amulet anoints), base type, item level, quality, rune sockets and corrupted state.
  - "Clear min/max" and "Reset filters" per item.
- **Settings** (⚙ in the header): default minimum and maximum (as % of your roll), corrupted filter, which filters are ticked by default on rare items, whether share links include bought ticks, and resets. Defaults never override a filter you changed on an item yourself.
- **Backup** (in Settings): download all builds, bought ticks, trade filters and settings as one file, and restore it later or on another device. Restoring can add to what you have or replace it.

Everything is stored in your browser (localStorage). The page makes no outside connections: fonts, item art and game data are all served from this repository. The only external site involved is pathofexile.com, and only when you click a trade link.

## Hosting on GitHub Pages

1. Create a new public repository on GitHub and upload the contents of this folder (keep the `data/` folder and the `.nojekyll` file).
2. In the repository go to **Settings → Pages**, set *Source* to **Deploy from a branch**, branch **main**, folder **/ (root)**, and save.
3. After a minute the site is live at `https://<your-user>.github.io/<repo-name>/`.

The page needs to be served over http(s); opening `index.html` straight from disk will not load the data files. Locally you can use any static server, e.g. `npx serve` or `python -m http.server`.

## Updating game data

`data/` holds pre-built game data. A GitHub Action (`.github/workflows/update-data.yml`) rebuilds it every day from the latest Path of Building 2 and RePoE files and commits only when something changed, so the site picks up new mods, uniques and item art by itself after a patch. To update right away, open the **Actions** tab, choose **Update game data** and click **Run workflow**.

To rebuild it yourself on Windows:

```powershell
powershell -ExecutionPolicy Bypass -File tools\update-data.ps1
```

It downloads the latest Path of Building 2 mod and unique files and the RePoE item art, then rewrites `data/`.

## Changelog

See [CHANGELOG.md](CHANGELOG.md) for what changed in each version.

## Credits and data sources

- Mod tiers, roll ranges, trade stat hashes and unique item data: [Path of Building Community – PoE2](https://github.com/PathOfBuildingCommunity/PathOfBuilding-PoE2).
- Item art and base item data: [RePoE fork](https://repoe-fork.github.io/poe2/), extracted from the game files.
- Fonts: [Cinzel](https://github.com/NDISCOVER/Cinzel) and [Source Sans 3](https://github.com/adobe-fonts/source-sans), bundled in `fonts/` under the SIL Open Font License (`fonts/OFL-*.txt`).
- Trade filter panel inspired by [Exiled Exchange 2](https://github.com/Kvan7/Exiled-Exchange-2).

This is a fan-made tool and is not affiliated with or endorsed by Grinding Gear Games. Path of Exile and its item art are trademarks and copyright of Grinding Gear Games.

## License

The code in this repository is released under the [MIT License](LICENSE). The MIT License covers only the code. The bundled fonts keep their own SIL Open Font License. Game data and item art in `data/` remain the property of Grinding Gear Games and are used under the terms of their sources listed above.
