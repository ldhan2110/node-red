<div align="center">

[![License][badge-license]][link-license] [![Build Status][badge-build]][link-build]

<br/><img src="https://nodered.org/about/resources/media/node-red-icon-2.svg" width="150" title="Node-RED Logo"><br/>

[![Nodes][badge-nodes]][link-nodes] [![Flows][badge-flows]][link-flows] [![Collections][badge-collections]][link-collections]

### Low-code programming for event-driven applications

<br/><img src="https://nodered.org/images/node-red-screenshot.png" width="600" alt="Node-RED Screenshot"><br/>

[![Forum][badge-forum]][link-forum] [![GitHub][badge-github]][link-github] [![Slack][badge-slack]][link-slack]

</div>

## Quick Start

Check out https://nodered.org/docs/getting-started/ for full instructions on getting
started.

1. `sudo npm install -g --unsafe-perm node-red`
2. `node-red`
3. Open <http://localhost:1880>

<br/>

> [!NOTE]
> More documentation can be found [here](https://nodered.org/docs). For further help, or general discussion, please join the [Node-RED Forum](https://discourse.nodered.org) or [Node-RED Slack](https://nodered.org/slack).

## Links

- [Documentation ↗](https://nodered.org/docs/)
- [About ↗](https://nodered.org/about/)
- [Installation ↗](https://nodered.org/#get-started)
- [Node-RED Library ↗](https://flows.nodered.org/)
  - [Custom Nodes & Integrations ↗](https://flows.nodered.org/search?type=node)
  - [Shared Flows ↗](https://flows.nodered.org/search?type=flow)
  - [Node Collections ↗](https://flows.nodered.org/search?type=collection)
- [Development](#development)
- [Docker + MCP](#docker--mcp)
- [Contributing](#contributing)
- [Copyright and license](#copyright-and-license)

## Development

If you want to run the latest code from git, here's how to get started:

1. Clone the code:

        git clone https://github.com/node-red/node-red.git
        cd node-red

2. Install the node-red dependencies

        npm ci

3. Build the code

        npm run build

4. Run

        npm start

## Docker + MCP

This image bundles [`node-red-contrib-mcp`](packages/node_modules/node-red-contrib-mcp),
which serves a Model Context Protocol (MCP) endpoint at `/mcp` on the same port
so AI agents can list nodes, read/write flows, and read runtime logs.

### Build

        docker build -t node-red:mcp .

### Run

Flows and credentials live in the `/data` volume. All security is configured
through environment variables (`-e`) — nothing secret is baked into the image.

**Local only (no auth).** The MCP endpoint answers loopback callers only, so
host→container requests are refused. Good for a quick look, not for agents:

        docker run -d --name node-red -p 1880:1880 -v nr_data:/data node-red:mcp

**With a fixed MCP token (recommended for agents).** The token relaxes the
loopback guard *and* is validated as a real bearer credential — remote agents
connect by sending it:

        docker run -d --name node-red -p 1880:1880 -v nr_data:/data \
          -e NR_MCP_TOKEN=my-fixed-secret-token \
          node-red:mcp

**With editor login too.** Add admin credentials to also protect the editor UI:

        docker run -d --name node-red -p 1880:1880 -v nr_data:/data \
          -e NR_ADMIN_USER=admin \
          -e NR_ADMIN_PASS=change-me \
          -e NR_MCP_TOKEN=my-fixed-secret-token \
          node-red:mcp

### Environment variables

| Variable | Effect |
|----------|--------|
| `NR_MCP_TOKEN` | Fixed MCP bearer token. Relaxes the `/mcp` loopback guard and is validated on every request. Agents send it as `Authorization: Bearer <token>`. |
| `NR_ADMIN_USER` | Admin username — enables editor `adminAuth` when set. |
| `NR_ADMIN_PASS` | Admin password (plaintext; bcrypt-hashed at boot). |
| `NR_ADMIN_HASH` | Pre-computed bcrypt hash — use **instead of** `NR_ADMIN_PASS` (not reversible, safer than plaintext). |
| `PORT` | Listen port (default `1880`). |

With no variables set, `adminAuth` is off and the MCP endpoint is loopback-only.

> [!TIP]
> Prefer an `--env-file` or Docker secrets over inline `-e` for real
> deployments — inline values are visible in `docker inspect` and the host
> process list. `NR_ADMIN_HASH` avoids storing a reversible password.

### Connecting an agent

Point your agent's MCP config at `http://<host>:1880/mcp` with the token header.
For example, Claude Code (CLI):

        claude mcp add --transport http node-red http://localhost:1880/mcp \
          --header "Authorization: Bearer my-fixed-secret-token"

The editor's **User Settings → MCP Settings** pane shows this instance's exact
endpoint and — when `NR_MCP_TOKEN` is set — ready-to-paste commands with the
token already filled in for Claude Code, Cursor, Claude Desktop, and VS Code.

## Contributing

Before raising a pull-request, please read our [contributing guide](https://github.com/node-red/node-red/blob/main/CONTRIBUTING.md).

This project adheres to the [Contributor Covenant 1.4](http://contributor-covenant.org/version/1/4/). By participating, you are expected to uphold this code. Please report unacceptable behavior to any of the project's core team at team@nodered.org.

### Contributors

It is maintained by:

 * Nick O'Leary [@knolleary](http://twitter.com/knolleary)
 * Dave Conway-Jones [@ceejay](http://twitter.com/ceejay)
 * And many others:

<a href="https://github.com/node-red/node-red/graphs/contributors">
  <img src="https://contrib.rocks/image?repo=node-red/node-red" width="100%"/>
</a>

## Copyright and License

Node-RED is a project of the [OpenJS Foundation](http://openjsf.org). Copyright OpenJS Foundation and other contributors, https://openjsf.org under [the Apache 2.0 license](LICENSE).

<br/>
<a href="http://openjsf.org">
<img src="https://raw.githubusercontent.com/node-red/community-survey/refs/heads/main/public/openjs-foundation-logo.svg" width="240" title="OpenJS Foundation Logo">
</a>

<!-- Badge images -->
[badge-license]: https://img.shields.io/badge/License-Apache_2.0-blue.svg?color=3F51B5&style=for-the-badge&label=License&logoColor=000000&labelColor=ececec
[badge-build]: https://img.shields.io/github/actions/workflow/status/node-red/node-red/tests.yml?branch=main&label=Build%20Status&style=for-the-badge
[badge-forum]: https://img.shields.io/badge/dynamic/json?url=https%3A%2F%2Fdiscourse.nodered.org%2Fabout.json&query=%24.about.stats.users_count&suffix=%20members&label=Forum&logo=discourse&style=for-the-badge&color=0e76b2&logoColor=0e76b2&labelColor=ececec
[badge-github]: https://img.shields.io/badge/dynamic/json?url=https://api.github.com/orgs/node-red&query=$.followers&suffix=%20followers&label=GitHub%20org&style=for-the-badge&logo=github&logoColor=24292F&labelColor=ececec&color=24292F
[badge-slack]: https://img.shields.io/badge/Slack-Join%20Us-4A154B.svg?logo=slack&style=for-the-badge&logoColor=4A154B&labelColor=ececec
[badge-nodes]: https://img.shields.io/badge/dynamic/json?url=https%3A%2F%2Fflows.nodered.org%2Fthings%3Fformat%3Djson%26per_page%3D1%26type%3Dnode&query=$.meta.results.count&label=Nodes&style=for-the-badge&labelColor=ececec&color=8f0000
[badge-flows]: https://img.shields.io/badge/dynamic/json?url=https%3A%2F%2Fflows.nodered.org%2Fthings%3Fformat%3Djson%26per_page%3D1%26type%3Dflow&query=$.meta.results.count&label=Flows&style=for-the-badge&labelColor=ececec&color=8f0000
[badge-collections]: https://img.shields.io/badge/dynamic/json?url=https%3A%2F%2Fflows.nodered.org%2Fthings%3Fformat%3Djson%26per_page%3D1%26type%3Dcollection&query=$.meta.results.count&label=Collections&style=for-the-badge&labelColor=ececec&color=8f0000

<!-- Badge links -->
[link-license]: https://opensource.org/license/apache-2-0
[link-build]: https://github.com/node-red/node-red/actions?query=branch%3Amain
[link-forum]: https://discourse.nodered.org
[link-github]: https://github.com/node-red
[link-slack]: https://nodered.org/slack
[link-nodes]: https://flows.nodered.org/search?type=node
[link-flows]: https://flows.nodered.org/search?type=flow
[link-collections]: https://flows.nodered.org/search?type=collection
[link-nodered]: https://nodered.org/
