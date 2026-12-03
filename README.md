# SolarCare — Optimized Website (Upload Package)

A faster, lighter, more powerful version of the SolarCare landing page.

## What changed vs. the original

### Faster & lighter
- **Images compressed ~65%**: 4.0 MB → 1.4 MB total. Every photo is now served as **WebP** (with JPG fallback via `<picture>`), resized to max 1400px wide.
- **No render-blocking icon CDN**: the `unpkg.com/lucide` script was removed; all icons are now an **inline SVG sprite** (zero extra requests, no icon flash).
- **Lazy loading** on all below-the-fold images (`loading="lazy" decoding="async"`).
- **Hero image preloaded** with `fetchpriority="high"` for fast Largest Contentful Paint.
- **Fonts use `preconnect` + `display=swap`** so text renders immediately.
- **Inline SVG favicon** — no extra favicon request.
- Total page weight: **~1.5 MB** (was ~4.6 MB).

### More powerful
- **SEO**: full `<meta>` description, **Open Graph** + **Twitter Card** tags, and **JSON-LD `LocalBusiness`** structured data (business name, phone, email, address).
- **Scrollspy navigation**: the active section is highlighted as you scroll.
- **Header shadow on scroll**, **back-to-top button**.
- **Working contact form** (name, phone, email, plant capacity, location, message) that opens a pre-filled email to support.solarcare@gmail.com via `mailto:`.
- **Accessibility**: ARIA labels, `prefers-reduced-motion` support, keyboard-friendly.

### Cleaner / simpler
- Single self-contained `index.html` — no build step, no Node, no framework.
- Removed the copyright line `© 2026 SolarCare Engineering Pvt. Ltd.` as requested. The footer now only shows the tagline.

## Files in this package

```
solar-care-web-optimized/
├── index.html              ← the website (open this in a browser)
└── assets/
    ├── logo.png / logo.webp
    ├── hero-bg.jpg / hero-bg.webp
    ├── engineer.jpg / engineer.webp
    ├── project-tata.jpg / project-tata.webp
    ├── project-recare.jpg / project-recare.webp
    ├── project-sunsnatch.jpg / project-sunsnatch.webp
    └── project-pahal.jpg / project-pahal.webp
```

## How to upload to GitHub

### Option A — Upload via the GitHub website (easiest)
1. Go to your repository: https://github.com/kidswebstorieskids-stack/solar-care-web
2. Click **Add file → Upload files**.
3. Drag `index.html` and the whole `assets/` folder from this package into the uploader.
4. Choose **"Commit directly to the main branch"**, then click **Commit changes**.
5. GitHub Pages / your host will serve the new site.

### Option B — Replace the existing `index.html` only
1. In the repo, open `index.html`, click the ✏️ pencil icon.
2. Replace all content with the new `index.html` from this package.
3. Commit. Then upload the new `assets/*.webp` files the same way (Add file → Upload files).
4. The old large PNGs can be deleted from the repo to save space.

### Option C — Use Git from the command line
```bash
git clone https://github.com/kidswebstorieskids-stack/solar-care-web.git
cd solar-care-web
# copy the new index.html and assets/ over the old ones
git add index.html assets/
git commit -m "Optimize: WebP images, inline SVG icons, SEO, remove footer copyright"
git push origin main
```

## To preview locally before uploading
Just open `index.html` in any browser. No server required.

## Deploy (Vercel / Netlify / GitHub Pages)
This is a plain static site — point any static host at the folder. For GitHub Pages: Settings → Pages → Source = `main` branch / root.
