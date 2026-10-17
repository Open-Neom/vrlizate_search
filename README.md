# vrlizate_search

Spatial 3D & Metaverse search, coordinate/deep-link parser, proximity ranking, horizontal bearing calculator, and **Wordsphere** navigation intent resolver for the **VRlizate SDK** (`v1.0.0`).

## Why `vrlizate_search` (vs. `neom_search`)?

While `neom_search` indexes 2D social profiles, audio tracks, and books in Cloud Firestore, `vrlizate_search` is purpose-built for **3D Spatial Computing and Metaverse navigation**:

1. **Multi-Domain Metaverse Catalog (`VrSearchTargetType`)**:
   - `world` — 3D worlds in `vrlizate_world`
   - `homeZone` — Mall zones/rooms in `vrlizate_home` (Central Atrium, Arcade Hall, App Gallery, World Portal Bay, Relaxation Sanctuary)
   - `miniApp` — Spatial 3D mini-apps in `vrlizate_apps`
   - `arcadeGame` — Retro & VR games in `vrlizate_games`
   - `sceneNode` — Named 3D anchors/nodes inside the active scene
   - `spatialCoordinate` — Direct 3D `[x, y, z]` coordinates in meters
   - `earthCoordinate` — Geographic `lat, lon` coordinates and POIs in `vrlizate_earth`
   - `portalCode` — Shareable `PORTAL-...`, `ROOM-...`, `AVATAR-...` codes and `vrlizate://` deep links
   - `assistantCommand` — Natural-language spatial commands routed to `vrlizate_assistant` / Neomage
2. **3D Proximity & Gaze Bearing Calculation (`VrSpatialSearchHit`)**:
   - Computes real-time 3D Euclidean distance (`distanceMeters`) from `viewerPosition`.
   - Computes signed horizontal yaw angle (`horizontalBearingRadians` in $[-\pi, +\pi]$) relative to `viewerForward` so VR HUDs and laser pointers can draw directional guides toward any target.
3. **Wordsphere Intent Resolution (`VrMetaverseRouteIntent`)**:
   - Converts words traced on **Wordsphere** directly into executable teleport, world switch, mini-app launch, or AI assistant intents via `engine.resolveIntent(rawWordsphereInput)`.
