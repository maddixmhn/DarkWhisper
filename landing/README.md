# DarkWhisper site

One static page, no build step. Vercel serves this folder and publishes it when `develop` changes.

- English and Persian texts are both inside `index.html`.
- The version line asks GitHub for the latest release, so a new release needs no change here.
- Look at it locally: `python3 -m http.server -d landing 8080`.
