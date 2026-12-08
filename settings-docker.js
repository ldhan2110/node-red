/*!
 * Env-driven Node-RED settings for the container image.
 * Loaded via: red.js --settings /usr/src/node-red/settings-docker.js
 *
 * adminAuth (and the MCP guard relaxation) is configured from environment
 * variables at startup — nothing secret is baked into the image or the volume.
 *
 *   NR_ADMIN_USER   admin username      (enables adminAuth when set)
 *   NR_ADMIN_PASS   admin password      (plaintext; bcrypt-hashed at boot)
 *   NR_ADMIN_HASH   pre-computed bcrypt hash (use INSTEAD of NR_ADMIN_PASS)
 *   NR_MCP_TOKEN    fixed MCP bearer token (relaxes the loopback guard and is
 *                   validated as a real credential; agents send it as
 *                   "Authorization: Bearer <token>")
 *
 * No env vars set -> adminAuth disabled, no token -> MCP endpoint loopback-only.
 */

const bcrypt = require("bcryptjs");

function adminAuthFromEnv() {
    const user = process.env.NR_ADMIN_USER;
    if (!user) { return undefined; } // unsecured / loopback-only
    const hash = process.env.NR_ADMIN_HASH
        || (process.env.NR_ADMIN_PASS && bcrypt.hashSync(process.env.NR_ADMIN_PASS, 8));
    if (!hash) {
        throw new Error("NR_ADMIN_USER set but no NR_ADMIN_PASS or NR_ADMIN_HASH provided");
    }
    return {
        type: "credentials",
        users: [{ username: user, password: hash, permissions: "*" }]
    };
}

module.exports = {
    flowFile: "flows.json",
    uiPort: process.env.PORT || 1880,
    adminAuth: adminAuthFromEnv(),
    // MCP served at /mcp by node-red-contrib-mcp. NR_MCP_TOKEN relaxes the
    // loopback guard and is validated as a real bearer credential by
    // lib/auth.js tokenAuth — agents send "Authorization: Bearer <token>".
    mcp: process.env.NR_MCP_TOKEN ? { token: process.env.NR_MCP_TOKEN } : {},
    functionGlobalContext: {},
    logging: { console: { level: "info", metrics: false, audit: false } }
};
