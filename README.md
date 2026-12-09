# jackroi.github.io

My website.

## Local development

Install [Hugo](https://gohugo.io/installation/) and [Dart Sass](https://sass-lang.com/install/), and make sure `hugo` and `sass` are on your `PATH`. Use the Hugo version pinned in the [GitHub Pages workflow](.github/workflows/hugo.yaml) to match the deployed build.

From the repository root, run:

```sh
git submodule update --init --recursive
cp .env.example .env
scripts/serve.sh -D
```

The submodule command checks out the pinned theme. Run it after cloning or when the theme pin changes.

`scripts/serve.sh` reads `.env` and starts `hugo server`. Extra arguments go to Hugo: `-D` shows drafts. Hugo reloads the preview as you edit; press Ctrl+C to stop the server. If the port is taken, the server fails instead of picking another one.

| Key | Default | Meaning |
| --- | --- | --- |
| `BLOG_PORT` | `18040` | Port of the dev server, which also carries live reload |
| `BLOG_BIND` | `0.0.0.0` | Listen address |
| `BLOG_HOSTNAME` | empty | HTTPS hostname of the reverse proxy in front of the server |

With `BLOG_HOSTNAME` empty, open [http://localhost:18040/](http://localhost:18040/).

### Preview through the HTTPS reverse proxy

To serve the preview behind an HTTPS reverse proxy, point the proxy at `127.0.0.1:<BLOG_PORT>` and set `BLOG_HOSTNAME` in `.env` to its hostname, such as `blog.example.home`. Absolute links then use that hostname instead of `localhost`, and the live-reload websocket connects through the proxy on port 443. Without a hostname, live reload uses the server's own port and needs no setup.

Anyone who can reach the server can see drafts when you pass `-D`.

The production build in the GitHub Pages workflow doesn't use `.env` or this script. It sets its own base URL.
