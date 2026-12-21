# Shuyao Shi's academic website

[About](https://stoneshuyao.github.io/) · [Publications](https://stoneshuyao.github.io/publications/) · [Projects](https://stoneshuyao.github.io/projects/) · [Teaching & Service](https://stoneshuyao.github.io/teaching-service/) · [Awards](https://stoneshuyao.github.io/awards/) · [CV](https://stoneshuyao.github.io/assets/pdf/Shuyao-Shi-CV.pdf)

This repository contains the source for [stoneshuyao.github.io](https://stoneshuyao.github.io/). The site uses Jekyll, [al-folio v1](https://github.com/alshedivat/al-folio/tree/142556330922005ac11aa0ac888a13fcf8afd92f), and the `al_folio_core` theme. It includes five main pages and three project pages. Jekyll Scholar reads the bibliography shared by the homepage and the publications list.

## Local preview

Use Ruby 4.0, Bundler 4, and Python 3. From the repository root, run

```sh
bin/site install
bin/site serve
```

Open [the local homepage](http://127.0.0.1:4000/). After editing the source, run `bin/site preview` in a second terminal and refresh the browser. Press Ctrl+C in the first terminal to stop the server.

| Command | Purpose |
| --- | --- |
| `bin/site install` | Install the dependencies pinned in `Gemfile.lock`. Run again after changing Ruby versions. |
| `bin/site serve` | Build the preview and serve it on the local machine. |
| `bin/site preview` | Rebuild the site, the standalone homepage, and redirects for earlier preview URLs. |
| `bin/site build` | Build the site in `_site/` without the local preview files. |
| `bin/check` | Check the generated pages, navigation, local links, images, citations, and academic records. |
| `bin/site release` | Build the production site in `_release/` and run `bin/check --release` locally. |
| `bin/thumbnails` | Regenerate responsive WebP images and their size manifest. |
| `bin/site audit` | Compare the customized templates with the installed theme. |

The standalone file `_site/About-Preview.html` embeds the homepage styles and images. Use the local server for navigation, PDFs, and videos. A rebuild replaces generated files, so edit the source files listed below.

## Content guide

| Content | Source |
| --- | --- |
| Biography, position, affiliation, and office | [`_pages/about.md`](_pages/about.md) |
| Research interests and highlights | [`_includes/research.md`](_includes/research.md) and [`_includes/highlights.md`](_includes/highlights.md) |
| Email, academic profiles, and CV link | [`_data/socials.yml`](_data/socials.yml) |
| Portrait and public CV | [`assets/img/shuyao-shi.jpg`](assets/img/shuyao-shi.jpg) and [`assets/pdf/Shuyao-Shi-CV.pdf`](assets/pdf/Shuyao-Shi-CV.pdf) |
| Citations and abstracts | [`_bibliography/papers.bib`](_bibliography/papers.bib) and [`_data/abstracts.json`](_data/abstracts.json) |
| Paper order, display titles, venues, awards, and links | [`_data/papers.yml`](_data/papers.yml) |
| Paper PDFs and figures | `assets/pdf/<id>.pdf` and `assets/publications/<id>.webp` |
| Project descriptions, paper groups, and captions | [`_projects/`](_projects/) |
| Project figures and local videos | [`assets/projects/`](assets/projects/) |
| Courses, service, and mentoring | [`_pages/teaching-service.md`](_pages/teaching-service.md) |
| Awards, scholarships, and honors | [`_pages/awards.md`](_pages/awards.md) |
| Navigation | [`_data/navigation.yml`](_data/navigation.yml) |

### Publications

1. Add the original BibTeX entry to `_bibliography/papers.bib`. Start each entry with `@` at the beginning of a line. The BIB panel and the downloadable file use the same text.
2. Add an entry to `_data/papers.yml` using the BibTeX key. Choose a stable `id` for the PDF, abstract, figures, and project references. The conference year may differ from the preprint year.
3. Save the PDF under `assets/pdf/` and add the abstract to `_data/abstracts.json` using the same ID.
4. To feature the paper on the homepage, set `selected: true` and supply a figure, caption, and alternative text. Regenerate the thumbnails.

The homepage lists selected papers in file order. Publications groups papers by year, newest first, and preserves file order within each year. The optional `nowrap` list keeps specific phrases together. Long author lists collapse only when they exceed the available width.

For papers awaiting a public citation, set `pending: true` and provide the title and authors in YAML. HEVEN currently uses this format. When a citation becomes available, add it to the bibliography, update the YAML key, and remove the temporary fields. Keep the existing `id` so links remain valid.

[LociNav](https://arxiv.org/bibtex/2612.30051) and [Motion-MLLM](https://arxiv.org/bibtex/2603.17980) use the official arXiv BibTeX exports. Their arXiv buttons link to the latest versions without a version suffix.

### Projects

Each Markdown filename in `_projects/` determines the project URL and its anchor on the overview page. Set `order` to control placement and `cover` to reuse a paper figure.

Each entry in `papers` references a paper by ID. The overview uses `topic`, while the detail page displays the abstract and the images in `figures`. Separate abstract paragraphs with `\n\n` in the JSON file. The About and Publications pages display each abstract as a single paragraph.

Use `local_video` for a hosted demonstration or `talk` and `talk_title` for a conference presentation. Other videos use the paper's YouTube link. The player loads when a visitor clicks play.

### Teaching, service, and awards

Courses appear in the order given by `courses`. The `service` section groups plain-text entries by role. Each ID in `mentoring.papers` links to the corresponding publication.

For an award tied to a paper, set `paper` and `venue`. The site reads the award name, year, and paper abbreviation from the publication record. Other research awards use `title`, `venue`, and `year`. Add scholarships and honors under `scholarships`.

### Images and PDFs

Keep original images in `assets/img/`, `assets/publications/`, or `assets/projects/`. Update the alternative text when replacing an image. Thumbnail generation requires Python 3 and the libwebp tools `cwebp` and `webpinfo`.

```sh
bin/thumbnails
bin/site preview
bin/check
```

Commit the generated thumbnails in `assets/thumbs/` and the manifest in `_data/image_sizes.json`. Remove obsolete thumbnails when retiring an image. The site uses responsive previews and loads full-resolution figures on demand.

Replace `assets/pdf/Shuyao-Shi-CV.pdf` with the public PDF compiled from Overleaf. The CV and the homepage maintain their email addresses independently. The homepage, Teaching & Service, and Awards share the CV link in `_data/socials.yml`.

The optional PDF cleanup tool removes TeX `/PTEX.FileName` entries from unsigned, unencrypted papers without forms. It requires `pikepdf` and `PyMuPDF`.

```sh
python3 bin/clean-pdf-paths.py ../paper-original.pdf ../paper-clean.pdf
```

The script compares each page's text, links, dimensions, and rendered pixels before writing a new file. It refuses to overwrite an existing file. Review the result for other metadata or personal information before replacing the public copy. The HEVEN and milliEye PDFs have already been processed.

## Deployment

Every push to `main` starts the [GitHub Actions workflow](https://github.com/StoneShuyao/stoneshuyao.github.io/actions/workflows/pages.yml). It runs `bin/site release` and deploys `_release/` to GitHub Pages only after the checks pass. A failed build leaves the current site online. To redeploy manually, select `main` under **Run workflow** in GitHub Actions.

This repository is public. Review `git diff --cached --stat` and the staged PDFs before pushing. Keep private drafts, Overleaf projects, and local tools outside the repository. Git ignores `_site/`, `_release/`, and the local reference screenshots in `_previews/`.

The footer shows the latest commit date for the site’s content, templates, assets, or build configuration in Ann Arbor time. The workflow checks out the full history so a README edit or rebuild leaves this date unchanged. Builds without Git history use the build date.

Only the production homepage embeds the MapMyVisitors globe. The widget runs in a sandboxed iframe and uses IP addresses to estimate visitor locations. [Visitor statistics](https://mapmyvisitors.com/web/1ca56) are public. The embed settings live in [`_config.production.yml`](_config.production.yml). Regular local previews omit the widget.

Until the widget renders, a local globe links to the public report. It uses [Natural Earth land polygons](https://www.naturalearthdata.com/downloads/110m-physical-vectors/110m-land/) and shows no visitor markers. If the widget is blocked or takes longer than 30 seconds, the local globe stays visible. It does not record visits.

GitHub Actions checks the public report at 23 minutes past each hour and on each push to `main`. Scheduled runs skip deployment when the totals are unchanged. The caption shows total homepage widget loads, including repeat visits, and the month tracking began. The start date is set in `visitor_globe.since` in `_config.production.yml`.

Run `ruby bin/visitor-stats.rb` before `bin/site release` to refresh the counts locally. The published `assets/visitor-stats.json` contains the total, its formatted value and the set of country codes. Individual visit records stay out of the build. If the report changes or becomes unavailable, the build uses the previous snapshot when available and otherwise links to the report.

## Search and sharing

Local previews use `noindex,nofollow`. The production build applies [`_config.production.yml`](_config.production.yml) to generate canonical URLs, sharing metadata, [sitemap.xml](https://stoneshuyao.github.io/sitemap.xml), and [robots.txt](https://stoneshuyao.github.io/robots.txt). Each page uses its own description or falls back to the site description. Sharing cards use the portrait from the About page.

After building both versions, open the [local search and sharing preview](http://127.0.0.1:4000/Sharing-Preview.html). Run `bin/site release` again after changing titles, descriptions, or images. The preview illustrates the metadata from the latest production build. Search engines and social platforms may display it differently.

To verify the site in [Google Search Console](https://search.google.com/search-console/), add `https://stoneshuyao.github.io/` as a **URL prefix** property. Choose [HTML tag verification](https://support.google.com/webmasters/answer/9008080?hl=en) and copy only the tag's `content` value into `google_site_verification` in `_config.production.yml`. Push the change to `main`, wait for deployment, then click **Verify**. Leave the tag in place to maintain verification. Submit `sitemap.xml` under **Sitemaps** and use **URL Inspection** to check the homepage.
