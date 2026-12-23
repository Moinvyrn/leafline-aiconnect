import { test } from 'node:test';
import assert from 'node:assert/strict';
import { searchPlants, callTool, PLANTS } from './catalog.mjs';

test('no filters lists everything', () => assert.equal(searchPlants().items.length, PLANTS.length));
test('filters combine', () => {
  const { items } = searchPlants({ petSafe: true, maxPricePkr: '1500', kind: 'plant' });
  assert.deepEqual(items.map((p) => p.id), ['spider-plant', 'boston-fern']);
});
test('string booleans from a model are accepted', () => assert.ok(searchPlants({ heatTolerant: 'false' }).items.every((p) => !p.heatTolerant)));
test('bad price is an error the model can read', () => assert.ok('error' in searchPlants({ maxPricePkr: 'cheap' })));
test('get_plant and unknown tool', () => {
  assert.equal(callTool('get_plant', { id: 'pothos' }).item.name, 'Golden Pothos');
  assert.ok('error' in callTool('nope'));
});
