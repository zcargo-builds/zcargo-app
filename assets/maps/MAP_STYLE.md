# Tracking-screen map style

**Pick: OpenFreeMap, style `positron`.** Light, low-saturation grey/white basemap, so the route line and truck marker in the single brand colour are the only coloured things on screen.

- Style URL (MapLibre GL style JSON): `https://tiles.openfreemap.org/styles/positron`
- Alternative if the map should be even quieter: `https://tiles.openfreemap.org/styles/bright` is more colourful, `dark` is for a dark theme. Do not use `liberty` (too colourful).
- **No API key, no registration, no request limit.** Commercial use allowed. Source: https://openfreemap.org/ (FAQ: "Is commercial usage allowed? Yes.", "no API keys")
- Data: OpenStreetMap (ODbL), tiles by OpenMapTiles. **Attribution must stay visible on the map:** `OpenFreeMap © OpenMapTiles Data from OpenStreetMap`.
- Offline caching is allowed only in small user-started chunks (max 3,000 tiles / 50 MB per download, 4 parallel requests, unique User-Agent). Do not bulk-prefetch.
- No SLA. It is a donation-funded public instance. If ZCargo grows, self-host (they publish the full setup) or move to a paid provider; the style URL is the only line that changes.

## How to use it in Flutter
Render with a MapLibre-based Flutter package (vector style): pass the style URL as the style, draw the route as a line layer and the truck as a marker, set the line colour to the brand colour. Mobile and web both work with MapLibre.

## Why not the others
- **OpenStreetMap standard tiles (tile.openstreetmap.org):** the tile usage policy forbids heavy use such as distributing an app that uses their tiles without permission. https://operations.osmfoundation.org/policies/tiles/
- **CARTO Positron/Voyager:** needs a free API key now, and commercial use is free only up to 1M requests a month, then $500/month. Without a key tiles show an "API key required" watermark. https://carto.com/basemaps/apikey/
- **Google Maps / Mapbox / MapTiler:** need a key and billing. Not used.

If CARTO is preferred anyway, put `YOUR_CARTO_KEY` as a placeholder in `https://basemaps.cartocdn.com/gl/positron-gl-style/style.json?key=YOUR_CARTO_KEY`; nothing in the app needs it with OpenFreeMap.
