# LaunchPad

A personal browser start page in **one HTML file**: links, search, notes, upcoming birthdays,
weather, clocks, quote of the day, "on this day", Spotify and more, arranged on a drag-and-drop
grid. No install, no account, no server. Your settings are saved **inside the file itself**, so
keeping it in OneDrive, Dropbox or Google Drive syncs your page to every computer.

## Get started (5 minutes)
1. **Download** [`LaunchPad.html`](LaunchPad.html) (on GitHub: open the file → **Download raw file**).
2. **Put it somewhere that syncs** if you use more than one PC — for example
   `OneDrive\Documents\LaunchPad.html`. Rename it if you like; each copy is independent.
3. **Open it in Edge or Chrome** (double-click it, or drag it into a browser window).
4. **Make it yours:** press **E** to edit the layout, click **+ Block** to add blocks,
   the ⚙ gear for settings (theme, accent colour, background picture, header style).
5. **First save:** the first time you change something, LaunchPad asks you to pick *this same file*
   once, then the browser asks to allow editing — choose **Allow on every visit** if offered.
   From then on it saves automatically.
6. **Make it your start page:** copy the file's address from the address bar
   (`file:///C:/…/LaunchPad.html`) and paste it into your browser's settings:
   - **Edge:** Settings → *Start, home, and new tabs* → *Open these pages* and *Home button*.
   - **Chrome:** Settings → *On startup* → *Open a specific page*; *Appearance* → *Show home button*.

> Firefox and Safari can use LaunchPad too, but can't save into the file. Use
> ⚙ → **Download copy** and replace your file with the downloaded one.

## Everyday use
| Do this | How |
|---|---|
| Add a link | Paste a web address anywhere, press **A**, or drag a link/tab onto a block |
| Find a link | Press **/** and type; **Enter** opens the first match |
| Search | Press **S**; **Tab** in an empty box switches engines. Type a web address (`github.com`) to go straight there |
| Open a link with one key | **E** → click the link → **Shortcut key** |
| Stop links moving by accident | **E** → a links block's settings → **Lock links in place** |
| Color a block or a link | **E** → block settings → **Block color** / **Colors for single links** |
| Clock, date, auto-refresh | ⚙ → **Clock & date** and **While the page is open** |
| Different pictures for light and dark | ⚙ → **Background** |
| Bring in your bookmarks | ⚙ → **Import exported bookmarks (.html)…** (works with any browser), or **Import bookmarks from Chrome or Edge…** to read them straight from the browser's files, which newer Chrome versions may lock away |
| Rearrange | **E** → drag a block by its header, resize from the bottom-right corner |
| More pages | **E** → **+ Page**; switch with **Alt+1…9** |
| Help | **?** |

## Blocks
Links (list or icon grid) · Search (any engines, `%s` = your query) · Notes (links become
clickable; start a line with `-` for a bullet, **Tab** to nest it) · Imagepad (pictures and screenshots with notes; paste, drop or add them) · To-do list · Upcoming events (birthdays, anniversaries, reminders; bulk import) ·
Countdown (days until a date or one of your events) · Quote of the day (from the web or your own list) · On this day (Wikipedia) · Weather (Open-Meteo) · World clocks · RSS feed · Spotify player
(remembers your playlists) · Web widget (embed a page) · HTML widget (paste embed code, sandboxed).

### Importing many events at once
In an **Upcoming** block, click the list icon → **Bulk add** and paste one per line:
```
03-14 | Mom's birthday | birthday
1998-06-20 | Our anniversary | anniversary
2026-12-15 | Renew car registration | reminder
```
Use `YYYY-MM-DD` when you know the year (shows "turns 30" / "25th anniversary"), `MM-DD` when not.
Types: `birthday`, `anniversary`, `holiday`, `reminder` (happens once), `other`.

## Updates
LaunchPad checks this repository each time you open it (at most once every two minutes). Whenever `LaunchPad.html` has changed on GitHub you'll
see a bar at the top: **See what's new → Update now**. Only the program is replaced — your links,
notes, events, pages and settings stay exactly as they are, and a backup copy of your file is
downloaded first (look in Downloads for `LaunchPad-backup-YYYY-MM-DD.html`; untick the backup box in ⚙ → *Updates* if you don't want it). The button at the top
is green when you're up to date and yellow when there's an update; click it anytime. Opening ⚙ also
checks, and says at the top whether you're up to date. **Check now** checks again; you can turn the
automatic checks off there.

Firefox/Safari: the updated page is downloaded with your settings inside — replace your file with it.

## Syncing between computers
Every save stamps the file with a revision. If another computer saved a newer version (via
OneDrive etc.), LaunchPad notices when you return to the tab and offers to reload, or asks which
version to keep if both changed. Each browser only needs to be linked to the file once.

⚙ → **File & sync** lists every browser that has saved the file. Name each one in *This device’s name*
so you can tell them apart. These names are stored in your file, so anyone you give a copy to can see them.

## Privacy
Everything you enter stays in your file. To show live content, the page contacts these services
directly from your browser: site icons (icon.horse, with Google favicons as a backup), weather
(Open-Meteo), quotes (DummyJSON), "On this day" (Wikimedia), Spotify (only if you add a Spotify
block), and GitHub (checking for updates). Turn site icons off in ⚙ → *Site icons* for a fully
offline page, and update checks off in ⚙ → *Updates*.

**Your location:** the town shown under the date comes from your browser's location. The browser
asks your permission first. The coordinates are sent to BigDataCloud (OpenStreetMap as a backup) to
look up the town name. The result is kept in this browser only, never in your file, and is
refreshed at most every 30 minutes. To stop it, untick ⚙ → *Location* → **Use my location**; the page then stops
asking and forgets the saved location.

**Sharing:** your personal copy contains your links, notes and events. Share *this template*,
not your own file.

## For contributors
See [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md) and [`CLAUDE.md`](CLAUDE.md).

### How development works
`LaunchPad.html` in this repo is where all changes are made. Personal pages (including the
maintainer's own) are never edited by hand — they pull new code through the built-in updater.

1. Change the code in `LaunchPad.html`. Leave the settings block (the starter layout) alone unless
   you mean to change what *new* users start with.
2. Commit with a clear message and push to `main`. **That's the release** — every push that changes
   `LaunchPad.html` is offered to every page, and the commit messages are shown as "What's new".
   (Pushes that only change docs are not offered.)
3. On your own page: ⚙ → *Updates* → **Update now**.

**Never break people's settings.** If a release changes how settings are stored, raise `SCHEMA`
and add a conversion step to `MIGRATIONS` in the page (see `docs/ARCHITECTURE.md`).

## License
MIT — see [LICENSE](LICENSE).
