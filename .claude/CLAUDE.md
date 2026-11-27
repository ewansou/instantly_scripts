# CLAUDE.md — instantly_scripts

Standalone Bash scripts used around events (and one Windows `.bat` launcher). They are run by hand on the event or
office machine, not deployed. General rules are in `~/Coding/.claude/CLAUDE.md`.

## Scripts
Each folder is self-contained: a script plus a `config.txt` (or similar) that holds the settings.

| Folder | What it does | Docs |
|---|---|---|
| `BreezeXmlAutomator/` | Creates several Breeze photo booth XML settings files from one template, changing values per group as set in `config.txt` (e.g. `photobooth_settings/photoPostprocessURL`) | `USAGE.md` |
| `MasterArchiveScript/` | Interactive photo booth archive tool: copies an event's folders to the archive locations set in `config.txt`. `archive.bat` launches it on Windows | comments in `config.txt` |
| `magic2025/` | Processes images and videos from `Source/`: crop, rotate, place on a background, add an overlay, optionally renumber, then write to `Output/` and move originals to `Moved/` | `README.txt` |
| `process2025/` | Menu-driven tool (`multi_tool.sh`) with steps in numbered folders: `01_crop_image`, `02_gif_music` (add background music), `03_rotate_image`. `watcher.sh` is a reusable folder watcher for chosen file types | comments in the scripts |

## Rules
- Keep settings in each folder's config file, not hard-coded in the script.
- These scripts move and rename real event files. When changing one, make sure a failure stops before files are moved,
  and test on copies in the folder's test or sample area, never on live event folders.
- The `Source/`, `Output/`, `Moved/`, `Display/` and `Test/` folders hold working media; don't commit their contents.
