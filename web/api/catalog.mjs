// The catalog as plain JSON for the Flutter app's native screens.
import { PLANTS } from '../lib/catalog.mjs';

export default function handler(req, res) {
  res.setHeader('Cache-Control', 's-maxage=300');
  res.status(200).json({ items: PLANTS });
}
