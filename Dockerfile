# syntax=docker/dockerfile:1

# Node-RED (this source tree) + the bundled node-red-contrib-mcp module.
# Node >=22.9 is required by red.js.

# ---- build stage: install everything, build the editor, then slim ----
FROM node:22-bookworm-slim AS build
WORKDIR /usr/src/node-red

# Toolchain for any native module that needs compiling (node-gyp).
RUN apt-get update \
    && apt-get install -y --no-install-recommends python3 build-essential ca-certificates \
    && rm -rf /var/lib/apt/lists/*

# Root dependencies first (better layer caching).
COPY package.json package-lock.json ./
RUN npm ci

# Source, then build the editor-client assets.
COPY . .
RUN npm run build

# The MCP module keeps its own node_modules (its deps are not hoisted to root).
RUN cd packages/node_modules/node-red-contrib-mcp && npm ci --omit=dev

# Drop root devDependencies now that the build is done.
RUN npm prune --omit=dev

# ---- runtime stage: copy the built app only ----
FROM node:22-bookworm-slim AS runtime
ENV NODE_ENV=production
WORKDIR /usr/src/node-red

# Non-root user; /data is the Node-RED userDir (flows, settings, credentials).
RUN useradd --system --uid 1001 --create-home --home-dir /data nodered

COPY --from=build --chown=1001:1001 /usr/src/node-red /usr/src/node-red
RUN mkdir -p /data && chown -R 1001:1001 /data

USER 1001
VOLUME ["/data"]
EXPOSE 1880

# MCP endpoint is served at /mcp on this same port.
# NOTE: on an UNSECURED instance the MCP endpoint only answers loopback callers,
# so host->container requests are refused. To reach it from outside the
# container, configure adminAuth (or settings.mcp.token) in /data/settings.js.
HEALTHCHECK --interval=30s --timeout=5s --start-period=40s --retries=3 \
    CMD node -e "require('http').get('http://127.0.0.1:1880/',r=>process.exit(r.statusCode<500?0:1)).on('error',()=>process.exit(1))"

CMD ["node", "packages/node_modules/node-red/red.js", "--userDir", "/data", "--settings", "/usr/src/node-red/settings-docker.js"]
