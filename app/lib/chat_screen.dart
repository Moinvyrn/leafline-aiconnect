import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter/foundation.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';

import 'catalog.dart';

/// Hosts Leafline's AI Connect chat page. The page holds the conversation loop, the MCP tool calls and the
/// connection to the visitor's AI; the app's job is to keep it on screen and hand anything that has to leave
/// the web view (sign in windows, the TensorPass app, store links) to the system.
class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

/// Sign in pages that must stay inside the web view. In a WebView the SDK cannot open a popup, so it sends
/// the page itself to the sign in and expects the answer back on Leafline's own address
/// (aiconnect packages/core/src/webAccounts/signInWindow.ts). Opening these in the system browser would
/// finish the sign in there and never return to the app.
const signInHosts = {'plan.tensorpass.app', 'openrouter.ai'};

/// Links the chat may open that belong outside the web view: anything off Leafline's own site and its sign
/// ins, plus non-web schemes such as intent:// (TensorPass app hand over on Android) or market://.
/// `--dart-define=KEEP_ALL_IN_WEBVIEW=true` keeps every page in the web view, the way a host app with no link
/// handling behaves. Used to reproduce what AI Connect's sign ins do in such apps.
const keepAllInWebView = bool.fromEnvironment('KEEP_ALL_IN_WEBVIEW');

bool opensExternally(Uri uri) {
  if (keepAllInWebView && (uri.scheme == 'https' || uri.scheme == 'http')) return false;
  if (uri.scheme != 'https' && uri.scheme != 'http') return uri.scheme != 'about' && uri.scheme != 'data';
  return uri.host != Uri.parse(siteUrl).host && !signInHosts.contains(uri.host);
}

class _ChatScreenState extends State<ChatScreen> {
  late final WebViewController _controller;
  var _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    // Debug builds let Chrome's DevTools (chrome://inspect) attach to the chat page.
    if (kDebugMode && defaultTargetPlatform == TargetPlatform.android) {
      AndroidWebViewController.enableDebugging(true);
    }
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(NavigationDelegate(
        onPageFinished: (_) => setState(() => _loading = false),
        onWebResourceError: (e) {
          if (e.isForMainFrame ?? true) setState(() => _error = e.description);
        },
        onNavigationRequest: (req) {
          final uri = Uri.parse(req.url);
          if (!opensExternally(uri)) return NavigationDecision.navigate;
          launchUrl(uri, mode: LaunchMode.externalApplication);
          return NavigationDecision.prevent;
        },
      ))
      ..loadRequest(Uri.parse('$siteUrl/?app=1'));
  }

  void _reload() {
    setState(() {
      _error = null;
      _loading = true;
    });
    _controller.reload();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ask AI'),
        actions: [IconButton(onPressed: _reload, icon: const Icon(Icons.refresh), tooltip: 'Reload')],
      ),
      body: _error != null
          ? Center(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                const Text('The chat could not load.'),
                TextButton(onPressed: _reload, child: const Text('Retry')),
              ]),
            )
          : Stack(children: [
              WebViewWidget(controller: _controller),
              if (_loading) const LinearProgressIndicator(),
            ]),
    );
  }
}
