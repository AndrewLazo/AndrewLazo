# Mark Andrew Lazo — Portfolio

Personal portfolio site: backend development work (C# / ASP.NET Core), video editing, and poster design.

**Live:** https://andrewlazo.github.io/AndrewLazo/

## What's here

| Section | Contents |
| --- | --- |
| Showreel & videos | Shortform edits, event highlights, product montages (A4TECH, RAPOO, HYPERX, BLUETTI, CORSAIR) |
| Posters | Duotone poster designs with full-screen lightbox |
| Experience | Identity Server and Wallet Server backend work (Loadmanna Inc.), academic projects |
| Skills & education | Tech stack, certifications, BS Information Technology |
| Contact | Email, phone, GitHub, LinkedIn |

## Stack

- **Plain HTML, CSS and JavaScript** — no build step, no dependencies, no framework.
- Google Fonts: Anton (display) + Figtree (body).
- Images: WebP. Video: MP4 with HTTP range support for streaming.
- `server.ps1` — dependency-free local dev server (PowerShell `HttpListener`, port **8734**) with range-request support so videos scrub correctly.

## Run locally

```powershell
powershell -ExecutionPolicy Bypass -File .\server.ps1
```

Then open http://localhost:8734/

Any static server works too, e.g. `python -m http.server 8734`.

## Project structure

```text
├── index.html        # entire site: markup, CSS, JS in one file
├── server.ps1        # local dev server
├── favicon.svg       # browser tab icon
├── robots.txt        # crawler rules
├── sitemap.xml       # sitemap for search engines
├── img/              # poster designs (WebP) + social share image
└── videos/           # video edits (MP4)
```

## Deployment

Hosted on **GitHub Pages** from the `main` branch. After pushing, GitHub Pages rebuilds automatically (typically within a minute).

Search and social tags (Open Graph, Twitter card, canonical URL, JSON-LD structured data) point at the GitHub Pages URL — update them in `index.html` if the site moves to a custom domain.

## Contact

- Email: [Andrewlazo24@gmail.com](mailto:Andrewlazo24@gmail.com)
- GitHub: [github.com/AndrewLazo](https://github.com/AndrewLazo)
- LinkedIn: [linkedin.com/in/AndrewLazo](https://linkedin.com/in/AndrewLazo)
