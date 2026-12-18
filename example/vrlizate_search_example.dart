import 'package:flutter/foundation.dart';
import 'package:vector_math/vector_math.dart';
import 'package:vrlizate_search/vrlizate_search.dart';

/// Escenario 1: Parseo directo de coordenadas 3D `[x, y, z]`, lat/lon GPS y
/// enlaces profundos `vrlizate://world/...`.
void scenarioCoordinateAndDeepLinkParsing() {
  const parser = VrSpatialCoordinateParser();

  final pos3d = parser.tryParseVector3('x:12.5 y:1.6 z:-8.0');
  final geo = parser.tryParseLatLon('20.6767, -103.3475');
  final deepLink = parser.tryParseIntent(
    'vrlizate://world/world_zen_sanctuary?x=4&y=0&z=-18',
  );

  assert(pos3d != null && pos3d.x == 12.5 && pos3d.z == -8.0);
  assert(geo != null && geo.latitude > 20.0);
  assert(deepLink != null && deepLink.targetType == VrSearchTargetType.world);
  debugPrint(
    '[1] 3D=($pos3d) | GPS=(${geo!.latitude}, ${geo.longitude}) | '
    'DeepLink -> ${deepLink!.targetId}',
  );
}

/// Escenario 2: Búsqueda espacial ordenada por proximidad 3D y rumbo horizontal
/// respecto a donde mira el visor.
void scenarioSpatialProximitySearch() {
  final engine = VrSpatialSearchEngine(includeBuiltInCatalog: false);
  engine.registerSceneNode(
    id: 'portal_north_far',
    title: 'Portal Galería Norte',
    position: Vector3(0.0, 1.6, -24.0),
    keywords: const ['portal', 'galeria'],
  );
  engine.registerSceneNode(
    id: 'portal_right_near',
    title: 'Portal Arcade Cercano',
    position: Vector3(4.0, 1.6, -3.0),
    keywords: const ['portal', 'arcade'],
  );

  final hits = engine.search(
    VrSpatialSearchQuery(
      rawText: 'portal',
      viewerPosition: Vector3(0.0, 1.6, 0.0),
      viewerForward: Vector3(0.0, 0.0, -1.0),
      sortMode: VrSearchSortMode.nearestInSpace,
    ),
  );

  assert(hits.length == 2 && hits.first.entry.id == 'portal_right_near');
  debugPrint(
    '[2] Más cercano: "${hits.first.entry.title}" a '
    '${hits.first.distanceMeters!.toStringAsFixed(1)} m '
    '(rumbo=${hits.first.horizontalBearingRadians!.toStringAsFixed(2)} rad)',
  );
}

/// Escenario 3: Resolución de intenciones desde el teclado radial Wordsphere
/// (teletransporte a coordenadas, apertura de mini-app o POI terrestre).
void scenarioWordsphereIntentResolution() {
  final engine = VrSpatialSearchEngine();

  final teleport = engine.resolveIntent('12, 1.6, -8');
  final miniApp = engine.resolveIntent('wordsphere');
  final earthPoi = engine.resolveIntent('teotihuacan');

  assert(teleport.targetType == VrSearchTargetType.spatialCoordinate);
  assert(miniApp.targetType == VrSearchTargetType.miniApp);
  assert(earthPoi.targetType == VrSearchTargetType.earthCoordinate);
  debugPrint(
    '[3] Intenciones resueltas: ${teleport.targetType.name}, '
    '${miniApp.targetType.name}, ${earthPoi.targetType.name}',
  );
}

void main() {
  scenarioCoordinateAndDeepLinkParsing();
  scenarioSpatialProximitySearch();
  scenarioWordsphereIntentResolution();
}
