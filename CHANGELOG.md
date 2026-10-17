# Changelog

## 1.0.0

- Initial v1.0.0 stable release of `vrlizate_search` for the Open Neom VRlizate SDK.
- Added 3D spatial & Metaverse discovery distinct from 2D `neom_search`:
  - `VrSearchTargetType`: `world`, `homeZone`, `miniApp`, `arcadeGame`, `sceneNode`, `spatialCoordinate`, `earthCoordinate`, `portalCode`, and `assistantCommand`.
  - `VrSearchSortMode`: `relevance`, `nearestInSpace`, and `targetType`.
  - `VrSpatialCoordinateParser`: parses direct 3D coordinates (`[x, y, z]` or `x:10 y:1.6 z:-5`), geographic `lat, lon` coordinates, shareable portal/room/avatar codes (`PORTAL-...`), and `vrlizate://` deep links.
  - `VrSpatialSearchEngine`: indexes Mall zones (`vrlizate_home`), 3D worlds (`vrlizate_world`), spatial mini-apps (`vrlizate_apps`), arcade games (`vrlizate_games`), Earth POIs (`vrlizate_earth`), and dynamic 3D scene nodes, calculating 3D Euclidean distance and signed horizontal bearing angles relative to viewer gaze and resolving Wordsphere queries into `VrMetaverseRouteIntent`.
