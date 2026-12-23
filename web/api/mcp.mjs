// Leafline's MCP server on a Vercel function: stateless Streamable HTTP, one server and transport per request,
// following the pattern of AI Connect's examples/web-components/server.mjs.
import { Server } from '@modelcontextprotocol/sdk/server/index.js';
import { StreamableHTTPServerTransport } from '@modelcontextprotocol/sdk/server/streamableHttp.js';
import { CallToolRequestSchema, ListToolsRequestSchema } from '@modelcontextprotocol/sdk/types.js';
import { TOOLS, callTool } from '../lib/catalog.mjs';
import { prepareMcp } from '../lib/cors.mjs';

function leaflineServer() {
  const server = new Server({ name: 'leafline', version: '0.1.0' }, { capabilities: { tools: {} } });
  server.setRequestHandler(ListToolsRequestSchema, async () => ({ tools: TOOLS }));
  server.setRequestHandler(CallToolRequestSchema, async ({ params }) => {
    const result = callTool(params.name, params.arguments ?? {});
    if ('error' in result) return { isError: true, content: [{ type: 'text', text: result.error }] };
    return { content: [{ type: 'text', text: JSON.stringify(result) }] };
  });
  return server;
}

export default async function handler(req, res) {
  if (prepareMcp(req, res, process.env.ALLOWED_ORIGIN ?? '')) return;
  const server = leaflineServer();
  const transport = new StreamableHTTPServerTransport({ sessionIdGenerator: undefined });
  res.on('close', () => {
    void transport.close();
    void server.close();
  });
  await server.connect(transport);
  await transport.handleRequest(req, res, req.body);
}
