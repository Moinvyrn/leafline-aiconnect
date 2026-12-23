import 'dart:convert';

import 'package:http/http.dart' as http;

/// The site that serves both the catalog JSON and the AI Connect chat page.
const siteUrl = 'https://leafline-aiconnect.vercel.app';

class Plant {
  Plant({
    required this.id,
    required this.name,
    required this.kind,
    required this.light,
    required this.water,
    required this.petSafe,
    required this.heatTolerant,
    required this.pricePkr,
    required this.note,
  });

  factory Plant.fromJson(Map<String, dynamic> j) => Plant(
        id: j['id'] as String,
        name: j['name'] as String,
        kind: j['kind'] as String,
        light: j['light'] as String,
        water: j['water'] as String,
        petSafe: j['petSafe'] as bool,
        heatTolerant: j['heatTolerant'] as bool,
        pricePkr: (j['pricePkr'] as num).toInt(),
        note: j['note'] as String,
      );

  final String id, name, kind, light, water, note;
  final bool petSafe, heatTolerant;
  final int pricePkr;

  bool get isSeed => kind == 'seed';
}

/// The same list the MCP server gives the AI, so the native screen and the chat never disagree.
Future<List<Plant>> fetchCatalog({http.Client? client}) async {
  final res = await (client ?? http.Client()).get(Uri.parse('$siteUrl/api/catalog'));
  if (res.statusCode != 200) throw Exception('Catalog request failed (${res.statusCode})');
  final items = (jsonDecode(res.body) as Map<String, dynamic>)['items'] as List<dynamic>;
  return items.map((e) => Plant.fromJson(e as Map<String, dynamic>)).toList();
}
