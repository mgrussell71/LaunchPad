# LaunchPad architecture

One self-contained HTML file. No build step, no dependencies, works from `file://`.

## How the file is organised (top to bottom)
| Section | What's there |
|---|---|
| `THEME TOKENS` (CSS `:root`, `html[data-theme=dark/light]`) | All colours, radii, fonts. Restyle here. |
| CSS sections | BASE, TOP BAR, BANNER/BOARD/BLOCKS, per-block styles, FORMS/MODALS/TOAST, media queries (≤1100px, ≤820px stacked). |
| `#hp-config` JSON | `{version, meta:{rev,savedAt,savedBy}, settings:{…}, pages:[{id,name,blocks:[…]}]}` |
| `PRISTINE` | Snapshot of the untouched page at load, used for "Download copy". |
| helpers | `h()` element builder, `ICON`, `toast`, URL helpers (`normalizeUrl`, `safeUrl`, `guessTitle`). |
| network | `fetchText()` tries a direct fetch, then the optional relay (`settings.relay`, `{url}` placeholder). `cacheGet/cacheSet` use localStorage. |
| SNAP-TO-GRID LAYOUT | 12 columns × 8px rows. Every block has `pos {x,y,w,h}`. `firstFree`, `resolveCollisions` (push down), `compact`, `layoutMissing` (deterministic placement for blocks without `pos`), pointer-driven `startMove` / `startResize`. |
| STATE + PERSISTENCE | `normalize()`, `markDirty()` (writes a draft to localStorage + schedules autosave), `commit()` = markDirty + render. |
| File System Access | Writes settings back into the HTML file itself: `linkFile` (pick the file once per browser; handle kept in IndexedDB), `saveToFile` (re-reads the file, checks `meta.rev` for conflicts, replaces only the config block), `checkForExternalChange` on focus. Fallback `downloadCopy()` for non-Chromium browsers. |
| MODALS / RENDERING | `modal`, `confirmModal`, `promptModal`; `applyTheme`, `renderTabs`, `render`, `renderBlock`. |
| `TYPES` | One object per block type: `label, desc, make(), render(b), edit(b), actions(b)`. Types: `links, search, events, quote, history, spotify, notes, feed, weather, clocks, embed, html`. Add new types here and to `ADDABLE`. |
| helpers per type | quote + history, events (`nextOcc`, `parseBulk`, editors), links (drag/drop, quick add). |
| DIALOGS / SETTINGS | quick add, link/block editors, add-block picker, settings, bookmarks import, JSON import/export, `helpDialog`. |
| GLOBAL EVENTS / boot | keyboard shortcuts, paste-to-add, drag-drop, focus checks, startup. |

## Conventions
- Build DOM with `h(tag, props, ...kids)`; never put untrusted text into `innerHTML`.
- Validate every URL with `safeUrl()` before use (blocks `javascript:` etc.).
- Third-party HTML only ever runs in a sandboxed `srcdoc` iframe (no `allow-same-origin`).
- Any change to data → `commit()` (re-render) or `markDirty()` (no re-render, e.g. typing in notes).
- Per-browser, non-synced state (current page, caches, device name) goes in localStorage under `LS.*`;
  anything that should sync goes in the config.
- In any JS string, write `<\/script>` — a literal closing script tag ends the script element.


## Data model (`#hp-config`)
```jsonc
{
  "version": 1,
  "meta": { "rev": "…", "savedAt": "…", "savedBy": "Chrome on Windows" },
  "settings": { "title", "theme", "accent", "bgImage", "bgDim", "bgBlur", "favicons", "relay",
                "newTab", "autosave", "header" },
  "pages": [ { "id", "name", "blocks": [ { "id", "type", "title", "pos": {"x","y","w","h"}, …type fields } ] } ],
  "iconCache": { "github.com": "data:image/webp;base64,…" }
}
```

## Saving and sync
- Edge/Chrome: the page is linked to its own file once per browser (File System Access API; the
  handle is kept in IndexedDB) and autosaves into it: after edits, every 30 s, and when the tab is
  hidden. The first click/key in a session re-requests write permission if the browser dropped it.
- Every save writes a new `meta.rev`. Before saving, the file is re-read; a different rev means
  another computer saved first → conflict dialog. On tab focus, outside changes offer a reload.
- Unsaved edits are mirrored to localStorage; site icons are cached in localStorage and merged into
  `iconCache` on the next real save (icon fetches never mark the page dirty).
- Firefox/Safari: "Download copy" fallback.

## External services (all optional, all called from the browser)
| Feature | Service |
|---|---|
| Site icons | `icon.horse/icon/{host}` (CORS-enabled, cached), Google favicons as live fallback |
| Weather | Open-Meteo forecast + geocoding |
| Quote | `dummyjson.com/quotes/random` (built-in list offline) |
| On this day | Wikimedia `feed/v1/wikipedia/en/onthisday` |
| Spotify | `open.spotify.com/embed/…` player; names via `open.spotify.com/oembed` |
| Page titles / RSS | direct fetch, else the optional user relay (`settings.relay`, `{url}` placeholder) |

## Updates
The page asks the GitHub API for the latest commit that changed `LaunchPad.html` on `main`
(`api.github.com/repos/mgrussell71/LaunchPad/commits?path=LaunchPad.html`) and compares its SHA with
`cfg.code.commit` — the commit this page was last updated to, stored in the settings so every PC
agrees. If they differ, the commit messages since then are shown as "What's new". `applyUpdate()`
saves pending edits, re-reads the user's file, downloads a backup, fetches
`raw.githubusercontent.com/mgrussell71/LaunchPad/<sha>/LaunchPad.html`, writes *new code + the user's
settings* (with `code` set to the new SHA) and reloads. A page with no `code` stamp (fresh download)
is offered the latest build once. On load, `normalize()` runs `MIGRATIONS` for any schema steps
between the file's `version` and `SCHEMA`, then fills defaults. Unauthenticated GitHub API calls are
limited to 60/hour per IP; the page checks each time it opens, at most once every two minutes per browser
(`UPDATE_GAP`), unless the user clicks Check now.
