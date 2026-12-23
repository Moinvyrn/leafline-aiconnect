import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';

import 'catalog.dart';

/// Hosts Leafline's AI Connect chat page. The page holds the conversation loop, the MCP tool calls and the
/// connection to the visitor's AI; the app's job is to keep it on screen and hand anything that has to leave
/// the web view (sign in windows, the TensorPass app, store links) to the system.
class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

/// Links the chat may open that belong outside the web view: anything off Leafline's own site,
/// plus non-web schemes such as intent:// (TensorPass app hand over on Android) or market://.
bool opensExternally(Uri uri) {
  if (uri.scheme != 'https' && uri.scheme != 'http') return uri.scheme != 'about' && uri.scheme != 'data';
  return uri.host != Uri.parse(siteUrl).host;
}

class _ChatScreenState extends State<ChatScreen> {
  late final WebViewController _controller;
  var _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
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
