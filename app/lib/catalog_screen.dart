import 'package:flutter/material.dart';

import 'catalog.dart';

enum Filter { petSafe, lowLight, heat, seeds }

const _filterLabels = {
  Filter.petSafe: 'Pet safe',
  Filter.lowLight: 'Low light',
  Filter.heat: 'Handles heat',
  Filter.seeds: 'Seeds',
};

bool passesFilters(Plant p, Set<Filter> filters) =>
    (!filters.contains(Filter.petSafe) || p.petSafe) &&
    (!filters.contains(Filter.lowLight) || p.light == 'low') &&
    (!filters.contains(Filter.heat) || p.heatTolerant) &&
    (!filters.contains(Filter.seeds) || p.isSeed);

class CatalogScreen extends StatefulWidget {
  const CatalogScreen({super.key, required this.onAskAi});

  final VoidCallback onAskAi;

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  late Future<List<Plant>> _catalog = fetchCatalog();
  final Set<Filter> _filters = {};

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Leafline')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: widget.onAskAi,
        icon: const Icon(Icons.auto_awesome),
        label: const Text('Not sure? Ask AI'),
      ),
      body: FutureBuilder<List<Plant>>(
        future: _catalog,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) {
            return Center(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                const Text('Could not load the catalog.'),
                TextButton(onPressed: () => setState(() => _catalog = fetchCatalog()), child: const Text('Retry')),
              ]),
            );
          }
          final items = snap.data!.where((p) => passesFilters(p, _filters)).toList();
          return RefreshIndicator(
            onRefresh: () async {
              final next = fetchCatalog();
              setState(() => _catalog = next);
              await next;
            },
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
              children: [
                Wrap(
                  spacing: 8,
                  children: [
                    for (final f in Filter.values)
                      FilterChip(
                        label: Text(_filterLabels[f]!),
                        selected: _filters.contains(f),
                        onSelected: (on) => setState(() => on ? _filters.add(f) : _filters.remove(f)),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                if (items.isEmpty) const Padding(padding: EdgeInsets.all(32), child: Center(child: Text('Nothing matches those filters.'))),
                for (final p in items) _PlantTile(plant: p),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _PlantTile extends StatelessWidget {
  const _PlantTile({required this.plant});

  final Plant plant;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: scheme.primaryContainer,
          child: Icon(plant.isSeed ? Icons.grass : Icons.local_florist, color: scheme.onPrimaryContainer),
        ),
        title: Text(plant.name),
        subtitle: Text('${plant.light} light · water ${plant.water}${plant.petSafe ? ' · pet safe' : ''}'),
        trailing: Text('Rs ${plant.pricePkr}', style: Theme.of(context).textTheme.titleSmall),
        onTap: () => showModalBottomSheet<void>(
          context: context,
          showDragHandle: true,
          builder: (_) => Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(plant.name, style: Theme.of(context).textTheme.headlineSmall),
                const SizedBox(height: 8),
                Text(plant.note),
                const SizedBox(height: 16),
                Wrap(spacing: 8, runSpacing: 8, children: [
                  Chip(label: Text('${plant.light} light')),
                  Chip(label: Text('water ${plant.water}')),
                  if (plant.petSafe) const Chip(label: Text('pet safe')),
                  if (plant.heatTolerant) const Chip(label: Text('handles heat')),
                ]),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
