import { registerMcpTests, suitesFor } from "@drak-marketing/mcp-test-harness";
import type { McpServerConfig } from "@drak-marketing/mcp-test-harness";
import { describe, expect, it } from "vitest";
import { WRITE_TOOLS } from "./writeGate.js";
import { fileURLToPath } from "url";
import path from "path";
const __dirname = path.dirname(fileURLToPath(import.meta.url));

const config: McpServerConfig = {
  name: "mcp-reddit-ads",
  repoRoot: path.resolve(__dirname, ".."),
  toolPrefix: "reddit_ads_",
  minTools: 10,
  requiredTools: ["reddit_ads_get_client_context", "reddit_ads_get_campaigns"],
  binEntries: { "mcp-reddit-ads": "dist/index.js" },
  hasAuthCli: false,
  hasCredentials: false,
  hasResilience: true,
  hasPlatform: false,
  requiredEnvVars: ["REDDIT_CLIENT_ID", "REDDIT_CLIENT_SECRET", "REDDIT_REFRESH_TOKEN"],
  envPrefix: "REDDIT_",
  // Read mode: the built server, started without REDDIT_ADS_MCP_WRITE, must
  // list no write tool (by name verb, annotations or WRITE_TOOLS); with it on,
  // it must list one, or the read-mode pass proved nothing.
  readMode: {
    writeEnv: { REDDIT_ADS_MCP_WRITE: "true" },
    writeTools: WRITE_TOOLS,
  },
};

registerMcpTests(config);

// vitest does not typecheck: on a harness without the read-mode suite the
// readMode key above would be ignored and the run would still be green.
describe("harness wiring", () => {
  it("registers the read-mode suite", () => {
    expect(suitesFor(config).map(([name]) => name)).toContain("read-mode");
  });
});
