# jackroi.github.io

My website.

## Local development

Install [Hugo](https://gohugo.io/installation/) and [Dart Sass](https://sass-lang.com/install/), and make sure `hugo` and `sass` are on your `PATH`. Use the Hugo version pinned in the [GitHub Pages workflow](.github/workflows/hugo.yaml) to match the deployed build.

From the repository root, run:

```sh
git submodule update --init --recursive
hugo server -D
```

The submodule command checks out the pinned theme. Run it after cloning or when the theme pin changes.

Open [http://localhost:1313/](http://localhost:1313/). Hugo reloads the preview as you edit. Omit `-D` to hide drafts, and press Ctrl+C to stop the server.

### Preview from another device

Bind Hugo to all network interfaces. Replace `192.168.1.10` with your computer’s LAN IP address:

```sh
hugo server -D --bind 0.0.0.0 --baseURL http://192.168.1.10:1313/
```

Open that URL on another device on the same network. With `-D`, anyone who can reach the server can see drafts.
