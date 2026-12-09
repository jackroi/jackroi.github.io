# Repository Guidelines

## Project Overview

Giacomo Rosin’s personal website and blog use Hugo and deploy to GitHub Pages from `master`.

## Development

- Edit site settings in `hugo.toml` and Markdown pages in `content/`. Keep posts in `content/posts/` and follow the TOML front matter in `archetypes/default.md`.
- Keep each project in its own page bundle, `content/projects/<name>/index.md`, with its images and PDFs (such as a poster) in the same folder. Project front matter adds optional `subtitle`, `authors` (the site author is shown in bold), `context` (free text such as a venue or "Side project", falling back to the year of `date`) and `[[links]]` entries with `name` and `url`, rendered as buttons. `layouts/projects/` renders them, and `date` or `weight` only sets the order.
- `params.mainSections = ["posts"]` keeps projects out of the home page's recent posts.
- Initialize the theme with `git submodule update --init --recursive`. Keep site-specific overrides in this repository and use the submodule for upstream theme updates. Override theme templates by copying them to the same path under `layouts/`, and put styles in `assets/sass/_custom.scss`, which the theme imports last. Give dark-mode styles the same `html.dark` and `prefers-color-scheme` selectors as the theme's `_dark.scss`.
- Use Hugo and Dart Sass. On NixOS, run `nix shell nixpkgs#hugo nixpkgs#dart-sass`. Run `scripts/serve.sh -D` to preview drafts (it reads the ports and hostname from the git-ignored `.env`; see `.env.example` and the README) and `hugo --gc --minify` to verify the production build. See `.github/workflows/hugo.yaml` for the pinned Hugo version.

## Version Control

* Use `git` for version control.
* Write detailed commit messages.
* At the end of a task, commit.
