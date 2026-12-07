# LaunchPad (template repository)

A single-file browser start page. **`LaunchPad.html` is the shareable template** — code plus a
clean starter settings block. Architecture: `docs/ARCHITECTURE.md`.

## Hard rules
- **Never commit personal data.** The template's `#hp-config` block must stay the generic starter:
  no personal links, notes, events, background image (`bgImage` must be empty) or `iconCache`.
- `.gitignore` excludes every `.html` file except `LaunchPad.html`, plus event lists, spreadsheets
  and exported settings. Do not weaken it.
- Single file, no build step, no external libraries, must work from `file://` in Edge/Chrome.
- In JS strings write `<\/script>`; a literal closing script tag ends the script element.

## Updates and compatibility (users depend on this)
- Every user's page downloads `LaunchPad.html` from `main` and splices its code around their own
  settings block. So: **never rename or remove a settings field or block property without a
  migration.** Bump `SCHEMA` and add `MIGRATIONS[n] = cfg => {…}` that converts old data.
- New fields must have defaults (`DEFAULT_SETTINGS`, `make()` of the block type) so old files work.
- **Every push to `main` that changes `LaunchPad.html` is a release** offered to every user, and its
  commit message is shown to them as "What's new". Write commit messages for end users, and only
  push to `main` what is ready to ship.
- The settings block marker `<script type="application/json" id="hp-config">` must stay exactly
  as is and must appear before the main script — the updater and the script rely on it.

## Where development happens
**Here.** `LaunchPad.html` in this repo is the only place code is changed. Personal pages — including
the owner's own page in OneDrive — are never edited directly; they pull new code with the in-page
updater, or with `tools/Update-MyPage.ps1` when the owner asks for a local test. Never hand-edit a
personal page.

Release steps:
1. Edit code in `LaunchPad.html` (settings block = starter layout for new users; leave it unless asked).
2. Optional local test: `.\tools\Update-MyPage.ps1 -Target "<personal page>" -WhatIf`, then without `-WhatIf`.
3. Suggest a short, user-friendly commit message; the owner commits and pushes with GitHub Desktop.

## Testing
Open `LaunchPad.html` in Edge/Chrome, check the console, press **E** for edit mode. Network blocks
need internet. Before committing, confirm the settings block still holds only starter content.
