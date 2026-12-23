# Leafline: a Flutter app with an AI Connect chat

Leafline is a small plant and seed shop app. It shows how a mobile app can add an AI assistant with
[AI Connect](https://github.com/tensorpass/aiconnect) without holding an API key or paying per answer: the
assistant runs on the user's own AI account (AI Wallet, a TensorPass or OpenRouter sign in) or on the
3 free answers a day that the site key gives.

- **Live chat:** https://leafline-aiconnect.vercel.app
- **Android APK:** see [Releases](../../releases)

<p>
  <img src="docs/shop.png" width="260" alt="Shop tab">
  <img src="docs/chat.png" width="260" alt="Ask AI tab">
</p>

*Running on a OnePlus Nord N200 (Android).*

## How it fits together

```
Flutter app                         Vercel (web/)
┌──────────────────────┐            ┌─────────────────────────────────────┐
│ Shop tab (native)    │──GET──────▶│ /api/catalog   catalog as JSON      │
│  list, filters,      │            │                                     │
│  detail sheet        │            │ /              <aiconnect-chat>     │
│                      │            │                 + site key          │
│ Ask AI tab (WebView) │──loads────▶│      │                              │
│  opens sign in /     │            │      │ tool calls (MCP, HTTP)       │
│  TensorPass app      │            │      ▼                              │
│  links outside       │            │ /api/mcp       search_plants,       │
└──────────────────────┘            │                get_plant            │
                                    └─────────────────────────────────────┘
```

- `web/lib/catalog.mjs` is the one source of truth. The MCP tools and the app's JSON endpoint both read it,
  so the native list and the AI can't disagree about what's in stock.
- `web/api/mcp.mjs` is a stateless Streamable HTTP MCP server on a Vercel function, following the pattern in
  AI Connect's `examples/web-components`. `web/lib/cors.mjs` is copied from that example (Apache-2.0).
- The model only recommends what `search_plants` returns. Filters cover kind, light, pet safety, heat
  tolerance and price in PKR, and the tools accept the loose values models tend to send (`"true"`, `"1500"`).
- The chat page loads in the app with `?app=1`, which hides the page header so the chat fills the screen.
- `app/lib/chat_screen.dart` keeps Leafline's own pages in the web view and hands everything else to the
  system: sign in windows, `intent://` links that open the TensorPass app on Android, and store links.
  The tab sits in an `IndexedStack`, so switching tabs keeps the conversation.

## Run it

Web (Node 20+):

```bash
cd web && npm install && npm test
npx vercel dev        # http://localhost:3000, the site key also works on localhost
```

App (Flutter 3.50+):

```bash
cd app && flutter pub get && flutter test
flutter run           # Android or iOS
```

To point the app at your own deployment, change `siteUrl` in `app/lib/catalog.dart`. To use your own
site key, create one at https://plan.tensorpass.app/sites and put it in `web/public/index.html`.

## What testing on a real phone found

I ran the app on a OnePlus Nord N200 and followed the whole sign in, with Chrome DevTools attached to the
WebView over adb.

1. **Sign in has to stay in the WebView.** In a WebView, AI Connect sends the page itself to the TensorPass or
   OpenRouter sign in and expects the answer back on the site. An app that opens other sites in the system
   browser (as this one first did) finishes the sign in in Chrome, which keeps its own cookies and storage, so
   the app never learns about it. `chat_screen.dart` now keeps `plan.tensorpass.app` and `openrouter.ai` inside.
2. **Flutter's WebView dropped the sign in on the way back.** `webview_flutter` turns multiple windows on, so
   `window.open` returns a new window instead of the page's own. The SDK took that for a popup, the sign in
   replaced the page, `pagehide` cancelled it, and the returned `code` was ignored. The page now answers the SDK's
   `window.open` with its own window in an Android WebView (`web/public/index.html`), which sends the sign in
   through the page, and I sent the fix upstream.
3. Google sign in works inside the WebView here; Google did not block it.

<img src="docs/signed-in.png" width="260" alt="Signed in with TensorPass inside the app">

## What I'd do next

- A native chat UI in Dart that talks to the page's `AiConnect` client through a JavaScript channel,
  so the conversation uses Flutter widgets while the wallet logic stays in the SDK.
- Check how the TensorPass app hand over behaves when it returns to a WebView rather than a browser tab.

## License

MIT for Leafline's code. `web/lib/cors.mjs` comes from AI Connect and is Apache-2.0.
