# sendurel.org

The site of the Sendurel programming language. For now it is one start page.

GitHub Pages serves the folder `docs/` and nothing else. So this page and `tools/` are not part of the site, though anyone can read them in the repository.

| File | Holds |
| --- | --- |
| `docs/index.html` | The start page, with its styles. It loads nothing from another site and runs no script |
| `docs/404.html` | The page for an address that does not exist |
| `docs/robots.txt`, `docs/sitemap.xml` | For search engines: everything may be read, and the one address of the site |
| `docs/llms.txt` | For AI models: what Sendurel is, and links to the documents as plain Markdown |
| `docs/favicon.svg`, `docs/favicon.ico`, `docs/apple-touch-icon.png` | The icons of the browser tab and the home screen |
| `docs/social-preview.png` | The picture a link to the site shows |
| `docs/CNAME`, `docs/.nojekyll` | For GitHub Pages: the domain, and that the files are served as they are |
| `tools/pages.sh` | Sets up the repository and its Pages site with `gh`, and locks it down. Its head says the steps |

## Changing the page

Open `docs/index.html` in a browser to see it. There is no build step.

What the page says follows the public texts in [sendurel/sendurel](https://github.com/sendurel/sendurel): its `README.md`, `docs/overview.md` and `docs/release-notes/`. Change it when they change, and `docs/llms.txt` when a page it links to moves.

The page links to no download. Getting started, in the repository, has the install.

## Taking part

This repository takes no issues, and pull requests only from those who can write to it. Every change of `main` comes by a pull request. A fault of the site is reported in [sendurel/sendurel](https://github.com/sendurel/sendurel/issues).

## The logo and the name

The logo and the name Sendurel are the author's, with all rights reserved. The logo files here are copies of `resources/logo/` in sendurel/sendurel, and its `README.md` says how they may be used.
