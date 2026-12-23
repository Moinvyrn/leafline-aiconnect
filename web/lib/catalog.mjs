// Leafline's catalog and the MCP tools the chat uses. The Flutter app reads the same list from /api/catalog,
// so the native screens and the AI always agree on what the shop sells.

export const PLANTS = [
  { id: 'snake-plant', name: 'Snake Plant', kind: 'plant', light: 'low', water: 'rare', petSafe: false, heatTolerant: true, pricePkr: 1800, note: 'Survives low light and forgotten waterings.' },
  { id: 'pothos', name: 'Golden Pothos', kind: 'plant', light: 'low', water: 'weekly', petSafe: false, heatTolerant: true, pricePkr: 900, note: 'Fast trailing vine for shelves.' },
  { id: 'spider-plant', name: 'Spider Plant', kind: 'plant', light: 'medium', water: 'weekly', petSafe: true, heatTolerant: true, pricePkr: 1100, note: 'Pet safe and easy to propagate.' },
  { id: 'calathea', name: 'Calathea', kind: 'plant', light: 'medium', water: 'frequent', petSafe: true, heatTolerant: false, pricePkr: 2600, note: 'Patterned leaves, likes humidity.' },
  { id: 'aloe-vera', name: 'Aloe Vera', kind: 'plant', light: 'bright', water: 'rare', petSafe: false, heatTolerant: true, pricePkr: 800, note: 'Sunny windowsill, very little water.' },
  { id: 'jade-plant', name: 'Jade Plant', kind: 'plant', light: 'bright', water: 'rare', petSafe: false, heatTolerant: true, pricePkr: 1500, note: 'Slow growing succulent shrub.' },
  { id: 'boston-fern', name: 'Boston Fern', kind: 'plant', light: 'medium', water: 'frequent', petSafe: true, heatTolerant: false, pricePkr: 1300, note: 'Needs moisture; good in bathrooms.' },
  { id: 'basil-seeds', name: 'Sweet Basil Seeds', kind: 'seed', light: 'bright', water: 'frequent', petSafe: true, heatTolerant: true, pricePkr: 250, note: 'Sprouts in 5-10 days in warm weather.' },
  { id: 'mint-seeds', name: 'Mint Seeds', kind: 'seed', light: 'medium', water: 'frequent', petSafe: true, heatTolerant: true, pricePkr: 250, note: 'Grows well in pots, spreads fast.' },
  { id: 'tomato-seeds', name: 'Cherry Tomato Seeds', kind: 'seed', light: 'bright', water: 'weekly', petSafe: false, heatTolerant: true, pricePkr: 300, note: 'Balcony friendly; sow in spring.' },
  { id: 'marigold-seeds', name: 'Marigold Seeds', kind: 'seed', light: 'bright', water: 'weekly', petSafe: true, heatTolerant: true, pricePkr: 200, note: 'Hardy flowers that handle heat.' },
];

const values = (key) => [...new Set(PLANTS.map((p) => p[key]))].sort();

export const SEARCH_PLANTS = 'search_plants';
export const GET_PLANT = 'get_plant';

export const TOOLS = [
  {
    name: SEARCH_PLANTS,
    description: 'Find plants and seeds in the Leafline catalog. Every filter is optional; with no arguments it lists the whole catalog.',
    inputSchema: {
      type: 'object',
      properties: {
        kind: { type: 'string', enum: values('kind'), description: 'plant or seed.' },
        light: { type: 'string', enum: values('light'), description: 'The light the visitor has.' },
        petSafe: { type: 'boolean', description: 'true when the visitor has cats or dogs.' },
        heatTolerant: { type: 'boolean', description: 'true for hot climates or summers above 40°C.' },
        maxPricePkr: { type: 'number', description: 'Highest price in Pakistani rupees.' },
      },
    },
    annotations: { readOnlyHint: true },
  },
  {
    name: GET_PLANT,
    description: 'Get one catalog item by its id, with its care note.',
    inputSchema: { type: 'object', properties: { id: { type: 'string', enum: PLANTS.map((p) => p.id) } }, required: ['id'] },
    annotations: { readOnlyHint: true },
  },
];

const asBool = (v) => (v === 'true' ? true : v === 'false' ? false : v);

export function searchPlants(args = {}) {
  const max = args.maxPricePkr == null ? Infinity : Number(args.maxPricePkr);
  if (Number.isNaN(max)) return { error: `maxPricePkr must be a number, got ${JSON.stringify(args.maxPricePkr)}.` };
  const petSafe = asBool(args.petSafe);
  const heat = asBool(args.heatTolerant);
  return {
    items: PLANTS.filter((p) =>
      (!args.kind || p.kind === args.kind) &&
      (!args.light || p.light === args.light) &&
      (petSafe == null || p.petSafe === petSafe) &&
      (heat == null || p.heatTolerant === heat) &&
      p.pricePkr <= max),
  };
}

export function callTool(name, args = {}) {
  if (name === SEARCH_PLANTS) return searchPlants(args);
  if (name === GET_PLANT) {
    const item = PLANTS.find((p) => p.id === args.id);
    return item ? { item } : { error: `No item with id ${JSON.stringify(args.id)}.` };
  }
  return { error: `Unknown tool ${name}` };
}
