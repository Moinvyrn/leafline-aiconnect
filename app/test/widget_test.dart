import 'package:flutter_test/flutter_test.dart';
import 'package:leafline/catalog.dart';
import 'package:leafline/catalog_screen.dart';
import 'package:leafline/chat_screen.dart';

Plant plant({bool petSafe = false, String light = 'medium', bool heat = false, String kind = 'plant'}) => Plant(
    id: 'x', name: 'X', kind: kind, light: light, water: 'weekly', petSafe: petSafe, heatTolerant: heat, pricePkr: 100, note: '');

void main() {
  test('filters combine with AND', () {
    expect(passesFilters(plant(petSafe: true, light: 'low'), {Filter.petSafe, Filter.lowLight}), isTrue);
    expect(passesFilters(plant(petSafe: true), {Filter.petSafe, Filter.lowLight}), isFalse);
    expect(passesFilters(plant(kind: 'seed'), {Filter.seeds}), isTrue);
    expect(passesFilters(plant(), {}), isTrue);
  });

  test('only Leafline pages stay in the web view', () {
    expect(opensExternally(Uri.parse('$siteUrl/?app=1')), isFalse);
    expect(opensExternally(Uri.parse('https://plan.tensorpass.app/signin')), isFalse);
    expect(opensExternally(Uri.parse('https://openrouter.ai/auth?callback_url=x')), isFalse);
    expect(opensExternally(Uri.parse('https://tensorpass.app/wallet')), isTrue);
    expect(opensExternally(Uri.parse('intent://open#Intent;package=app.tensorpass.aiwallet;end')), isTrue);
    expect(opensExternally(Uri.parse('about:blank')), isFalse);
  });

  test('Plant parses the API shape', () {
    final p = Plant.fromJson({'id': 'a', 'name': 'A', 'kind': 'seed', 'light': 'bright', 'water': 'rare', 'petSafe': true, 'heatTolerant': true, 'pricePkr': 250, 'note': 'n'});
    expect(p.isSeed, isTrue);
    expect(p.pricePkr, 250);
  });
}
