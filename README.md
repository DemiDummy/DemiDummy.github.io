# DemiDummy Games

The landing page for every game DemiDummy has published on GitHub Pages. **Live at https://demidummy.github.io/**

Plain HTML, CSS and a little JavaScript. No build step: GitHub Pages serves this folder as it is.

## Files

- `index.html`: the front page, for new games only. Each game is one `<li class="card">` block. The "coming soon"
  tile hides itself once there is a card, and the archive folder stays last.
- `archive/index.html`: every earlier game, in the same kind of card (its images are `../img/...`).
- `style.css`: the look. Each card takes its colour from `--accent` (and `--accent-ink` for text on it).
- `site.js`: optional extras. It fills in "Updated ..." from each repo's last push, and adds a placeholder card for
  any public repo with Pages turned on that is on neither page yet, so a new game shows up on the front page on its own.
  It also counts the archived games and runs the Surprise me button (which picks from both pages).
- `img/`: one 16:9 WebP cover per game, at most 960x540.
- `og-image.jpg`: the 1200x630 picture link previews show (Discord, iMessage).
- `tools/`: screenshot, image and publishing helpers (not used by the page).

## Publishing a game

A game has a public repo `<game>` that holds only the built game and serves the page, and private ones for the source: `<game>-source`
(browser version) and, if there is one, `<game>-unreal-source`.

- Build the game, put a `SITE_README.md` in its folder (first `> ` line: the short description), then
  `MESSAGE="what changed" bash tools/release-game.sh C:/dev/<game folder> <game> [built folder]`. Makes the repo and turns Pages on the first time.
- `MESSAGE="what changed" bash tools/push-source.sh C:/dev/<folder> <game>-source` commits what the folder's `.gitignore` lets through and
  pushes it. It refuses a repo that isn't private.
- Older games have their own `tools/release-pages.sh`.

## Adding a game

1. Take a screenshot: `node tools/shot.mjs "https://demidummy.github.io/<game>/" shots/<game>.png --size 1280x720 --wait 8000`
   (headless Edge; Node is at `C:\tools\node`). A game's own screenshots or `og-image` work too.
2. Make the cover: `python tools/make-card.py shots/<game>.png img/<game>.webp`
3. Copy a card from `archive/index.html` to the top of the list in `index.html` (images there are `img/...`), then change
   its accent colours, image, genre, title, link, blurb, facts and `data-repo` (the GitHub repo name, for the "Updated"
   date).
4. Optional: `python tools/make-og.py` remakes `og-image.jpg` from the first six covers, new games first.
5. Commit and push. Pages updates in a minute or two. After changing `site.js` or `style.css`, raise the `?v=` number on
   both pages, or returning visitors get the old file with the new page for up to ten minutes.

## Archiving a game

Move its card from `index.html` to the top of the list in `archive/index.html` and change its image to `../img/...`. The
counts update themselves. The game's own page and link don't change. Don't archive the GitHub repo.
