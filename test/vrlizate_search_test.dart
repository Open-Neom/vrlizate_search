import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:vector_math/vector_math.dart';
import 'package:vrlizate_search/vrlizate_search.dart';

void main() {
  group('VrSpatialCoordinateParser', () {
    const parser = VrSpatialCoordinateParser();

    test('parses bracketed, comma-separated, and labeled 3D Vector3 coordinates', () {
      final v1 = parser.tryParseVector3('10, 1.6, -5');
      expect(v1, isNotNull);
      expect(v1!.x, closeTo(10.0, 1e-5));
      expect(v1.y, closeTo(1.6, 1e-5));
      expect(v1.z, closeTo(-5.0, 1e-5));

      final v2 = parser.tryParseVector3('[ -12.5, 0.0, 8.25 ]');
      expect(v2, isNotNull);
      expect(v2!.x, closeTo(-12.5, 1e-5));
      expect(v2.y, closeTo(0.0, 1e-5));
      expect(v2.z, closeTo(8.25, 1e-5));

      final v3 = parser.tryParseVector3('x:14 y:1.4 z:-9');
      expect(v3, isNotNull);
      expect(v3!.x, closeTo(14.0, 1e-5));
      expect(v3.y, closeTo(1.4, 1e-5));
      expect(v3.z, closeTo(-9.0, 1e-5));
    });

    test('parses geographic latitude/longitude pairs and rejects out-of-range values', () {
      final geo1 = parser.tryParseLatLon('19.6925, -98.8438');
      expect(geo1, isNotNull);
      expect(geo1!.latitude, closeTo(19.6925, 1e-5));
      expect(geo1.longitude, closeTo(-98.8438, 1e-5));

      final geo2 = parser.tryParseLatLon('lat: 20.6843, lon: -88.5678');
      expect(geo2, isNotNull);
      expect(geo2!.latitude, closeTo(20.6843, 1e-5));
      expect(geo2.longitude, closeTo(-88.5678, 1e-5));

      expect(parser.tryParseLatLon('125.0, -98.0'), isNull);
      expect(parser.tryParseLatLon('19.0, -220.0'), isNull);
    });

    test('parses portal codes and vrlizate:// deep links into entries and intents', () {
      final portalEntry = parser.tryParseEntry('#portal-neom_2026');
      expect(portalEntry, isNotNull);
      expect(portalEntry!.targetType, VrSearchTargetType.portalCode);
      expect(
        portalEntry.metadata[VrSearchConstants.keyPortalCode],
        'PORTAL-NEOM_2026',
      );

      final worldIntent = parser.tryParseIntent(
        'vrlizate://world/world_zen_sanctuary?x=4&y=0&z=-18',
      );
      expect(worldIntent, isNotNull);
      expect(worldIntent!.targetType, VrSearchTargetType.world);
      expect(worldIntent.targetId, VrSearchConstants.worldZenSanctuaryId);
      expect(worldIntent.teleportPosition, isNotNull);
      expect(worldIntent.teleportPosition!.x, closeTo(4.0, 1e-5));
      expect(worldIntent.teleportPosition!.z, closeTo(-18.0, 1e-5));
    });
  });

  group('VrSpatialSearchEngine', () {
    test('calculates 3D Euclidean distance and signed horizontal bearing angle', () {
      final viewerPos = Vector3(0.0, 1.6, 0.0);
      final viewerForward = Vector3(0.0, 0.0, -1.0); // Looking North (-Z)

      // Target directly ahead (0, 1.6, -10) -> bearing = 0
      final aheadBearing = VrSpatialSearchEngine.computeHorizontalBearingRadians(
        viewerPosition: viewerPos,
        viewerForward: viewerForward,
        targetPosition: Vector3(0.0, 1.6, -10.0),
      );
      expect(aheadBearing, closeTo(0.0, 1e-5));

      // Target to the right (+X = +10, Z = 0) -> bearing = +pi/2
      final rightBearing = VrSpatialSearchEngine.computeHorizontalBearingRadians(
        viewerPosition: viewerPos,
        viewerForward: viewerForward,
        targetPosition: Vector3(10.0, 1.6, 0.0),
      );
      expect(rightBearing, closeTo(math.pi / 2, 1e-5));

      // Target to the left (-X = -10, Z = 0) -> bearing = -pi/2
      final leftBearing = VrSpatialSearchEngine.computeHorizontalBearingRadians(
        viewerPosition: viewerPos,
        viewerForward: viewerForward,
        targetPosition: Vector3(-10.0, 1.6, 0.0),
      );
      expect(leftBearing, closeTo(-math.pi / 2, 1e-5));
    });

    test('searches built-in catalog by keyword and ranks hits with spatial metadata', () {
      final engine = VrSpatialSearchEngine();
      final hits = engine.search(
        VrSpatialSearchQuery(
          rawText: 'arcade',
          viewerPosition: Vector3(0.0, 1.6, 0.0),
          viewerForward: Vector3(0.0, 0.0, -1.0),
        ),
      );

      expect(hits, isNotEmpty);
      expect(hits.first.entry.id, VrSearchConstants.zoneArcadeHallId);
      expect(hits.first.distanceMeters, isNotNull);
      expect(hits.first.horizontalBearingRadians, isNotNull);
      expect(hits.first.horizontalBearingRadians!, lessThan(0.0)); // Arcade is at -X
    });

    test('supports nearestInSpace sort mode and dynamic sceneNode registration', () {
      final engine = VrSpatialSearchEngine(includeBuiltInCatalog: false);
      engine.registerSceneNode(
        id: 'anchor_far',
        title: 'Far Anchor Beacon',
        position: Vector3(0.0, 1.6, -30.0),
        keywords: const <String>['beacon'],
      );
      engine.registerSceneNode(
        id: 'anchor_near',
        title: 'Near Anchor Beacon',
        position: Vector3(0.0, 1.6, -3.0),
        keywords: const <String>['beacon'],
      );

      final hits = engine.search(
        VrSpatialSearchQuery(
          rawText: 'beacon',
          viewerPosition: Vector3(0.0, 1.6, 0.0),
          sortMode: VrSearchSortMode.nearestInSpace,
        ),
      );

      expect(hits.length, 2);
      expect(hits.first.entry.id, 'anchor_near');
      expect(hits.first.distanceMeters, closeTo(3.0, 1e-5));
      expect(hits.last.entry.id, 'anchor_far');
      expect(hits.last.distanceMeters, closeTo(30.0, 1e-5));
    });

    test('resolves Wordsphere input into coordinates, catalog entries, or assistant command', () {
      final engine = VrSpatialSearchEngine();

      final coordIntent = engine.resolveIntent('12, 1.6, -8');
      expect(coordIntent.targetType, VrSearchTargetType.spatialCoordinate);
      expect(coordIntent.teleportPosition, isNotNull);
      expect(coordIntent.teleportPosition!.x, closeTo(12.0, 1e-5));

      final wordsphereAppIntent = engine.resolveIntent('wordsphere');
      expect(wordsphereAppIntent.targetType, VrSearchTargetType.miniApp);
      expect(
        wordsphereAppIntent.targetId,
        VrSearchConstants.appWordsphereStudioId,
      );

      final earthPoiIntent = engine.resolveIntent('teotihuacan');
      expect(earthPoiIntent.targetType, VrSearchTargetType.earthCoordinate);
      expect(
        earthPoiIntent.targetId,
        VrSearchConstants.earthPoiTeotihuacanId,
      );

      final assistantFallback = engine.resolveIntent(
        'crea una esfera azul flotante frente a mi',
      );
      expect(
        assistantFallback.targetType,
        VrSearchTargetType.assistantCommand,
      );
    });

    test('serializes and deserializes entries, queries, hits, and intents via JSON', () {
      final engine = VrSpatialSearchEngine();
      final query = VrSpatialSearchQuery(
        rawText: 'santuario',
        viewerPosition: Vector3(1.0, 1.6, -2.0),
        viewerForward: Vector3(0.0, 0.0, -1.0),
        allowedTypes: const <VrSearchTargetType>{
          VrSearchTargetType.homeZone,
          VrSearchTargetType.world,
        },
        sortMode: VrSearchSortMode.relevance,
        maxResults: 5,
      );
      final restoredQuery = VrSpatialSearchQuery.fromJson(query.toJson());
      expect(restoredQuery.rawText, 'santuario');
      expect(restoredQuery.maxResults, 5);
      expect(
        restoredQuery.allowsType(VrSearchTargetType.homeZone),
        isTrue,
      );
      expect(
        restoredQuery.allowsType(VrSearchTargetType.arcadeGame),
        isFalse,
      );

      final hits = engine.search(restoredQuery);
      expect(hits, isNotEmpty);
      final restoredHit = VrSpatialSearchHit.fromJson(hits.first.toJson());
      expect(restoredHit.entry.id, hits.first.entry.id);

      final intent = VrMetaverseRouteIntent.fromHit(
        restoredHit,
        rawQuery: restoredQuery.rawText,
      );
      final restoredIntent = VrMetaverseRouteIntent.fromJson(intent.toJson());
      expect(restoredIntent.targetId, intent.targetId);
      expect(restoredIntent.deepLinkUri, intent.deepLinkUri);
    });
  });
}
