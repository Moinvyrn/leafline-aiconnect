import 'package:flutter/material.dart';

import 'catalog_screen.dart';
import 'chat_screen.dart';

void main() => runApp(const LeaflineApp());

class LeaflineApp extends StatelessWidget {
  const LeaflineApp({super.key});

  @override
  Widget build(BuildContext context) {
    final seed = const Color(0xFF2E7D4F);
    return MaterialApp(
      title: 'Leafline',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: seed, useMaterial3: true),
      darkTheme: ThemeData(colorSchemeSeed: seed, brightness: Brightness.dark, useMaterial3: true),
      home: const HomeShell(),
    );
  }
}

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // IndexedStack keeps the chat's web view (and its conversation) alive while the catalog tab is shown.
      body: IndexedStack(
        index: _tab,
        children: [
          CatalogScreen(onAskAi: () => setState(() => _tab = 1)),
          const ChatScreen(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.local_florist_outlined), selectedIcon: Icon(Icons.local_florist), label: 'Shop'),
          NavigationDestination(icon: Icon(Icons.auto_awesome_outlined), selectedIcon: Icon(Icons.auto_awesome), label: 'Ask AI'),
        ],
      ),
    );
  }
}
