# slots-app

Download page for **Slots** (slot-machine / odometer number reels for After
Effects), to be served by GitHub Pages at
https://tlatvys-ac.github.io/slots-app/. Releases on this repo carry the
download: `Slots_v<v>.zxp`, one file for Mac and Windows.

Built to the shared download-site rules (reference:
`refractlab-app/index.html`; the closest sibling is `cursor-time-app`).

## Images

- `logo.svg` / `favicon.svg`: the panel's own logo, from
  `Slots/ae-extension/client/logo.svg`. The PNG icons are Chrome renders of it.
- Everything else is rendered in headless Chrome from the REAL Slots code
  (the `Slots` checkout next to this one): the reels come from
  `SlotsRig.simulate()` in `client/lib/rig.js` (the same LIB the rig's
  expressions run), drawn the way the panel's preview draws them, and the
  panel shots load the real `client/index.html` with the host stubbed (a
  comp named "Lower Third" and a fixed selection) and its clock frozen.
  Font: the system sans; in AE the rig uses the user's font. Speed blur is
  drawn as a vertical smear of the rig's Blur value (an approximation of
  AE's Blur animator). No footage or photos.
- Recipe (`tools/shots/`):
  1. From `~/Documents/GitHub`: `python3 -m http.server 7498 --bind 127.0.0.1`
  2. Headless Chrome: `--headless=new --remote-debugging-port=9411 --user-data-dir=/tmp/slots-chrome-profile`
  3. `cd tools/shots`, render into `/tmp/slots-shots/final/`:
     - hero loop (9 s): `node render.mjs hero 756 420 /tmp/frames --frames 30`, then
       `ffmpeg -framerate 30 -i /tmp/frames/f%04d.png -c:v libx264 -crf 22 -preset slow -pix_fmt yuv420p -movflags +faststart -an hero.mp4`;
       poster: `T=3.0 node render.mjs hero 756 420 hero-poster.png`
     - panel: `T=1.4 node render.mjs panel-create 300 728 panel-create.png`,
       `T=0.8 node render.mjs panel-convert 300 728 panel-convert.png`,
       `T=1.8 node render.mjs "panel-rig&scroll=1" 300 728 panel-more.png`
     - close-ups: `node render.mjs mask|wheel|leading|slot 560 350 <name>.png`
       (each scene picks its own moment)
     - frame strip: `node render.mjs strip 1080 152 strip.png`
     - share image: `DPR=1 node render.mjs og 1200 630 og.png`
     - icons: `TRANSPARENT=1 DPR=1 node render.mjs icon 32 32 icon-32.png` (and 64);
       `DPR=1 node render.mjs "icon&bg=%231E2024&pad=14" 180 180 apple-touch-icon.png`
  4. `./encode.sh /tmp/slots-shots/final` writes `images/`: AVIF via
     `avifenc -s 4 -y 420 --cicp 1/13/1 -r full` (q65 renders, q75 panel),
     plus the smaller of JPEG q85 / PNG as the fallback.
