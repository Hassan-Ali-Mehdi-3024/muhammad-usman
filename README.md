# Usman — portfolio

Static site. No build step, no dependencies, no framework. One HTML file plus assets.

---

## 1. What is already in here

Everything except two videos.

| | pieces | source | shipped |
|---|---|---|---|
| Inovexatech designs | 17 | 11.0 MB | 1.6 MB WebP |
| DeepCiphers designs | 8 | 5.2 MB | 0.5 MB WebP |
| Pasban Builders designs | 5 | 6.0 MB | 0.7 MB WebP |
| Videos | 7 | 396 MB | 34.6 MB H.264 |
| Photos, screenshots, certificates | 11 | 2.1 MB | 0.2 MB WebP |

Videos were re-encoded to a 1280 px cap, H.264 high profile, CRF 25–29,
AAC 96k, with `faststart` so playback begins before the file finishes
downloading. Each has a WebP poster and `preload="none"`, so the page
loads posters only and fetches a video when someone presses play.

**Two videos still need pulling.** They were never in any archive:

```bash
cd usman-site
bash get-assets.sh
```

That fetches `min.mp4` and `university video.mp4` into `assets/video/`.
Until then those two players fall back to the old Netlify URL, so nothing
looks broken. Once local, swap the placeholder posters for real frames:

```bash
ffmpeg -ss 5 -i assets/video/lahore-minute.mp4 -frames:v 1 -q:v 80 assets/poster/lahore-minute.webp -y
ffmpeg -ss 5 -i assets/video/innovation-fest.mp4 -frames:v 1 -q:v 80 assets/poster/innovation-fest.webp -y
```

## 2. Push to GitHub

```bash
cd usman-site
bash push-to-github.sh
```

Creates a public repo called `muhammad-usman` and pushes to it. Pass a
different name as the first argument, or set `VISIBILITY=private` for a
private repo. It checks that `gh` is installed and logged in and that your
git identity is set before touching anything, so a half-finished push is not
possible.

Largest file is 14.9 MB, well under GitHub's 50 MB warning. No Git LFS
needed — but `.gitattributes` has the LFS line ready if the videos start
changing often, since Git stores a full copy of every binary revision.

---

## 3. Deploy to Vercel

**From GitHub (best):** vercel.com/new, Import Git Repository, pick
`muhammad-usman`. Framework preset "Other", leave build and output empty.
Every push to `main` deploys automatically after that.

**Drag and drop:** vercel.com/new, drag the `usman-site` folder onto the page.
Detected as a static site automatically.

**CLI:**

```bash
npm i -g vercel
cd usman-site
vercel        # preview
vercel --prod # live
```

`vercel.json` sets a one-year immutable cache on `/assets/*` and two security
headers. Nothing else is needed.

---

## 4. What is in here

```
index.html                  the whole site — markup, CSS and JS in one file
push-to-github.sh           creates the repo and pushes
favicon.svg
og.png                      1200×630 social preview card
robots.txt
vercel.json                 cache + security headers
get-assets.sh               one-shot media downloader
assets/
  Outfit-var.woff2          self-hosted variable font, weights 100–900 (45 KB)
  Outfit-OFL.txt            SIL Open Font License for the above
  design/inovexatech/     17 pieces (thumb 560 px + full 1400 px WebP)
  design/deepciphers/      8 pieces
  design/pasban/           5 pieces
  video/*.mp4              7 compressed videos
  poster/*.webp            9 poster frames
  …the 11 photos from get-assets.sh land in assets/ root
```

The font is bundled rather than loaded from Google Fonts: one less third-party
request, no layout shift, and the site works with no external dependency.

---

## 5. Editing

Everything lives in `index.html`.

**Colours** — top of the `<style>` block:

```css
--paper:#FFFCF2;  --ink:#141B34;
--coral:#FF5D3B;  --sun:#FFCE2B;
--mint:#0FC1A1;   --sky:#3D6EFF;  --lilac:#B98BFF;
```

**Hero timeline** — the three `.clip` buttons. Each carries `data-word`
(the word that swaps into the headline), `data-accent` (the colour the hero
turns) and `data-go` (where a second tap scrolls to).

**Adding a project** — copy an `<article class="card">` block and change
`--c` to any palette colour.

**Adding a client gallery** — copy the whole `<div class="client">` block.
Each thumbnail is one `<button class="tile">` carrying four data attributes:

```html
<button class="tile"
        data-full="assets/design/CLIENT/full/piece.webp"
        data-title="Piece name"
        data-note="One line about it"
        data-client="Client name">
  <img src="assets/design/CLIENT/thumb/piece.webp" alt="…" loading="lazy" decoding="async">
  <b>Piece name</b>
</button>
```

The lightbox picks up every `.tile` on the page automatically and numbers them
in DOM order — no config, no list to keep in sync. Set the strip's
`data-ratio` to `1` for square posts or `45` for 4:5 posts so every tile in
that row keeps the same silhouette.

To convert a new batch, the recipe used here was: flatten transparency onto
white, resize to 1400 px and 560 px longest side, save as WebP at quality 82
and 76.

**Section colours** — each `<div class="wave">` between sections has
`--from` (colour above) and `--to` (colour below). Change a section's
background, change the matching wave's `--to` as well or the seam shows.

**Contact form** — no backend. It builds a `mailto:` link and opens the
visitor's mail app. For a real inbox-delivered form, Formspree or Vercel
Forms drops in with about five lines.

---

## 6. Tested

No horizontal scroll, no clipped text, no sub-13px type and no undersized tap
targets at any of these:

320 · 360 · 375 · 390 · 414 · 430 · 540 · 667 · 768 · 820 · 844 · 932 · 1024 ·
1180 · 1280 · 1440 · 1536 · 1920 · 2560 px wide, portrait and landscape.

Reduced motion is respected, focus rings are visible for keyboard users, and
text contrast clears 4.5:1 on every colour field.

---

## 7. Things worth fixing

**Two certificate titles on the old site were wrong.** The one labelled
"Web development" is *Introduction to HTML* from Sololearn, and the Coderithm
one is a certificate of contribution for the LinkedIn Optimization Series 2.0,
not a course completion. Both are corrected here.

**The task dashboard is not labelled AI.** The screenshot header reads
"Task Management System" — assign, deadline, owner, status. The card now
says that. If the project does have AI routing that just is not visible in
the capture, put the old title back.


**The PHP service post is mislabelled.** `php post.png` in the Inovexatech
set carries the headline "Node.js" while the body underneath is all PHP —
custom PHP development, Laravel and CodeIgniter. A copy-paste slip from the
Node card. It is live on their feed. Worth telling them.

**The project screenshots are tiny.** The e-commerce shot is 261×151 and the
dashboard shot is 248×181. They are displayed at their native size inside a
framed panel so they stay sharp rather than being blown up and going soft,
but a fresh full-resolution screen capture of each project would let those
cards fill properly.

**One video has no name.** The WhatsApp upload is compressed, 29 seconds,
848×478, and carries a watermark that reads roughly "LE.P" with no other
text on screen. It is compressed, postered and sitting in `assets/video/`
as `unlabelled-cut.mp4`, and there is a ready-made card for it commented out
at the bottom of the video section in `index.html`. Give it a title and a
one-line description, uncomment, done.
