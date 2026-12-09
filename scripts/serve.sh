#!/usr/bin/env bash
# Run the Hugo dev server with the ports and hostname from .env.
# Extra arguments go to `hugo server`, e.g. `scripts/serve.sh -D` for drafts.
set -euo pipefail

cd "$(dirname "$0")/.."

if [[ -f .env ]]; then
	set -a
	# shellcheck disable=SC1091
	source .env
	set +a
fi

port="${BLOG_PORT:-18040}"
bind="${BLOG_BIND:-0.0.0.0}"
hostname="${BLOG_HOSTNAME:-}"

args=(--bind "$bind" --port "$port")
if [[ -n "$hostname" ]]; then
	# Behind the HTTPS reverse proxy: absolute URLs use the public hostname,
	# and the live-reload websocket connects through the proxy on 443.
	args+=(--baseURL "https://$hostname/" --appendPort=false --liveReloadPort=443)
else
	args+=(--baseURL "http://localhost:$port/")
fi

exec hugo server "${args[@]}" "$@"
