# Birds of VSA

A lightweight, browser-based field-identification course covering **35 bird species** in a consistent **two-slide lesson format (70 slides total)**.

## Course structure

- **Slide 1 — Visual identification:** appearance, diagnostic field marks, and comparisons with similar species.
- **Slide 2 — Ecology and sound:** habitat, feeding, nesting, calls, behaviour, and a practical listening/identification tip.
- Search by common name, scientific name, or family; filter by family.
- Bird photographs are looked up dynamically through Wikimedia Commons. If no suitable image is found automatically, the lesson links to a Commons image search.
- Sound links open Xeno-canto; additional media links open eBird/Macaulay Library.
- Responsive layout; no build step, API key, backend, or framework required.

## Run locally

Open `index.html` in a modern browser. For best compatibility, you can also serve the folder with any static web server.

## Publish with GitHub Pages

1. Open **Settings → Pages**.
2. Choose **Deploy from a branch**.
3. Select **main** and **/(root)**, then save.
4. Wait for the Pages deployment and open the published URL.

## Accuracy notes

Taxonomy and common names follow widely used current bird names, but some identification features vary with age, sex, season, and geographic form. In particular, female/immature flycatchers, warblers, raptors, and cormorants should be identified using a combination of characters rather than one field mark. The course describes useful field clues and flags difficult comparisons; it is a learning aid, not a substitute for a regional field guide or expert confirmation.

Images and sound recordings remain on their original services and are not redistributed in this repository. Their availability and licensing are controlled by the source platforms.


## Bird photo accuracy

Lesson and catalogue photos are selected from Wikimedia Commons using the bird's scientific name. The site checks each candidate's file title, description, object name and Commons categories before displaying it. A candidate is accepted only when those fields contain the scientific name, or the file title contains the full common name. The selected image's Commons file page, author and licence label are shown beneath the lesson photo when Commons supplies them.

If no candidate passes the species-name check, the site deliberately shows a fallback instead of guessing. The **More photographs** link searches with both the common and scientific names. This is a metadata-based safeguard; it is not a claim that every Commons photograph has been independently reviewed by an ornithologist.
