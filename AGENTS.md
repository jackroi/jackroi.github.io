# Repository Guidelines

## Project Overview

Giacomo Rosin’s personal website and blog use Hugo and deploy to GitHub Pages from `master`.

## Development

- Edit site settings in `hugo.toml` and Markdown pages in `content/`. Keep posts in `content/posts/` and follow the TOML front matter in `archetypes/default.md`.
- Initialize the theme with `git submodule update --init --recursive`. Keep site-specific overrides in this repository and use the submodule for upstream theme updates.
- Use Hugo and Dart Sass. On NixOS, run `nix shell nixpkgs#hugo nixpkgs#dart-sass`. Run `hugo server -D` to preview drafts and `hugo --gc --minify` to verify the production build. See `.github/workflows/hugo.yaml` for the pinned Hugo version.

## Version Control

* Use `git` for version control.
* Write detailed commit messages.
* At the end of a task, commit.
