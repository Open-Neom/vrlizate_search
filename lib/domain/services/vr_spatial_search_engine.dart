import 'dart:math' as math;

import 'package:vector_math/vector_math.dart';

import '../../utils/constants/vr_search_constants.dart';
import '../../utils/constants/vr_search_translation_constants.dart';
import '../../utils/enums/vr_search_sort_mode.dart';
import '../../utils/enums/vr_search_target_type.dart';
import '../models/vr_metaverse_route_intent.dart';
import '../models/vr_spatial_search_entry.dart';
import '../models/vr_spatial_search_hit.dart';
import '../models/vr_spatial_search_query.dart';
import 'vr_spatial_coordinate_parser.dart';

/// Spatial 3D search engine for VRlizate Metaverse discovery, proximity ranking,
/// bearing calculation, and Wordsphere navigation intent resolution.
class VrSpatialSearchEngine {
  VrSpatialSearchEngine({
    VrSpatialCoordinateParser? coordinateParser,
    bool includeBuiltInCatalog = true,
    this.currentWorldId = VrSearchConstants.defaultMallWorldId,
  }) : _coordinateParser = coordinateParser ?? const VrSpatialCoordinateParser() {
    if (includeBuiltInCatalog) {
      registerAll(buildDefaultCatalog());
    }
  }

  final VrSpatialCoordinateParser _coordinateParser;
  String currentWorldId;

  final Map<String, VrSpatialSearchEntry> _entriesById =
      <String, VrSpatialSearchEntry>{};

  static final RegExp _tokenSplitRegex = RegExp(
    VrSearchConstants.tokenSplitPattern,
  );

  /// Read-only list of all currently indexed [VrSpatialSearchEntry] items.
  List<VrSpatialSearchEntry> get entries =>
      List<VrSpatialSearchEntry>.unmodifiable(_entriesById.values);

  /// Registers or updates a single [entry] in the spatial index.
  void register(VrSpatialSearchEntry entry) {
    _entriesById[entry.id] = entry;
  }

  /// Registers or updates all [entries] in the spatial index.
  void registerAll(Iterable<VrSpatialSearchEntry> entries) {
    for (final entry in entries) {
      _entriesById[entry.id] = entry;
    }
  }

  /// Registers a dynamic 3D scene node anchor inside the active scene.
  void registerSceneNode({
    required String id,
    required String title,
    required Vector3 position,
    String subtitle = VrSearchTranslationConstants.directSceneNodeSubtitle,
    String? worldId,
    List<String> keywords = const <String>[],
  }) {
    final activeWorld = worldId ?? currentWorldId;
    final routeUri =
        '${VrSearchConstants.uriSchemePrefix}${VrSearchConstants.uriHostNode}'
        '${VrSearchConstants.slashPrefix}$id';
    register(
      VrSpatialSearchEntry(
        id: id,
        title: title,
        subtitle: subtitle,
        targetType: VrSearchTargetType.sceneNode,
        worldId: activeWorld,
        position: position,
        routeUri: routeUri,
        keywords: keywords,
      ),
    );
  }

  /// Removes an entry by [id]. Returns `true` if removed.
  bool unregister(String id) => _entriesById.remove(id) != null;

  /// Clears all indexed entries.
  void clear() => _entriesById.clear();

  /// Looks up a registered entry by [id].
  VrSpatialSearchEntry? findById(String id) => _entriesById[id];

  /// Executes a spatial search for [query], combining text relevance,
  /// 3D Euclidean distance, horizontal yaw bearing relative to viewer gaze,
  /// and direct coordinate/deep-link parsing.
  List<VrSpatialSearchHit> search(VrSpatialSearchQuery query) {
    final hits = <VrSpatialSearchHit>[];
    final viewerPos = query.viewerPosition;
    final viewerFwd = query.viewerForward;
    final trimmedQuery = query.rawText.trim();
    final normalizedQuery = _normalizeText(trimmedQuery);
    final queryTokens = _tokenize(normalizedQuery);

    final directEntry = _coordinateParser.tryParseEntry(
      trimmedQuery,
      currentWorldId: currentWorldId,
    );
    if (directEntry != null && query.allowsType(directEntry.targetType)) {
      final entryPosition = directEntry.position;
      final distance = entryPosition != null
          ? computeDistanceMeters(viewerPos, entryPosition)
          : null;
      final bearing = entryPosition != null
          ? computeHorizontalBearingRadians(
              viewerPosition: viewerPos,
              viewerForward: viewerFwd,
              targetPosition: entryPosition,
            )
          : null;
      hits.add(
        VrSpatialSearchHit(
          entry: directEntry,
          relevanceScore: VrSearchConstants.scoreDirectCoordinateHit,
          distanceMeters: distance,
          horizontalBearingRadians: bearing,
          isDirectCoordinate: true,
        ),
      );
    }

    for (final entry in _entriesById.values) {
      if (!query.allowsType(entry.targetType)) {
        continue;
      }

      final entryPosition = entry.position;
      final distance = entryPosition != null
          ? computeDistanceMeters(viewerPos, entryPosition)
          : null;
      final bearing = entryPosition != null
          ? computeHorizontalBearingRadians(
              viewerPosition: viewerPos,
              viewerForward: viewerFwd,
              targetPosition: entryPosition,
            )
          : null;

      final textScore = _scoreEntryText(
        entry: entry,
        normalizedQuery: normalizedQuery,
        queryTokens: queryTokens,
      );
      if (normalizedQuery.isNotEmpty &&
          textScore < VrSearchConstants.minRelevanceThreshold) {
        continue;
      }

      final proximityBoost = distance != null
          ? VrSearchConstants.maxProximityBoost *
                math.exp(-distance / VrSearchConstants.proximityDecayMeters)
          : VrSearchConstants.minNormalizedScore;

      final combinedScore = (textScore + proximityBoost).clamp(
        VrSearchConstants.minNormalizedScore,
        VrSearchConstants.maxNormalizedScore,
      );

      hits.add(
        VrSpatialSearchHit(
          entry: entry,
          relevanceScore: combinedScore,
          distanceMeters: distance,
          horizontalBearingRadians: bearing,
        ),
      );
    }

    _sortHits(hits, query.sortMode);

    final effectiveMax = query.maxResults.clamp(
      VrSearchConstants.minMaxResults,
      VrSearchConstants.maxMaxResults,
    );
    if (hits.length > effectiveMax) {
      return List<VrSpatialSearchHit>.unmodifiable(
        hits.sublist(0, effectiveMax),
      );
    }
    return List<VrSpatialSearchHit>.unmodifiable(hits);
  }

  /// Resolves raw text traced on Wordsphere directly into an executable
  /// [VrMetaverseRouteIntent].
  ///
  /// Priority order:
  /// 1. Direct coordinate (`[x, y, z]`), Earth coordinate (`lat, lon`),
  ///    portal code (`PORTAL-...`), or `vrlizate://` deep link.
  /// 2. Highest-ranking spatial search hit matching [rawWordsphereInput].
  /// 3. Fallback natural-language command intent routed to `vrlizate_assistant`.
  VrMetaverseRouteIntent resolveIntent(
    String rawWordsphereInput, {
    Vector3? viewerPosition,
    Vector3? viewerForward,
  }) {
    final trimmed = rawWordsphereInput.trim();
    if (trimmed.isEmpty) {
      final fallbackEntry =
          _entriesById[VrSearchConstants.zoneCentralAtriumId] ??
          buildDefaultCatalog().first;
      return VrMetaverseRouteIntent.fromEntry(
        fallbackEntry,
        rawQuery: trimmed,
      );
    }

    final directIntent = _coordinateParser.tryParseIntent(
      trimmed,
      currentWorldId: currentWorldId,
    );
    if (directIntent != null) {
      return directIntent;
    }

    final hits = search(
      VrSpatialSearchQuery(
        rawText: trimmed,
        viewerPosition: viewerPosition,
        viewerForward: viewerForward,
        maxResults: VrSearchConstants.minMaxResults,
      ),
    );
    if (hits.isNotEmpty &&
        hits.first.relevanceScore >= VrSearchConstants.minIntentCatalogScore) {
      return VrMetaverseRouteIntent.fromHit(hits.first, rawQuery: trimmed);
    }

    final assistantEntry = _coordinateParser.buildAssistantCommandEntry(
      trimmed,
      worldId: currentWorldId,
    );
    return VrMetaverseRouteIntent.fromEntry(assistantEntry, rawQuery: trimmed);
  }

  /// Computes 3D Euclidean distance in meters between [a] and [b].
  static double computeDistanceMeters(Vector3 a, Vector3 b) => a.distanceTo(b);

  /// Computes the signed horizontal yaw angle in radians (`-pi` to `+pi`) on
  /// the XZ plane from [viewerForward] to the vector `(targetPosition - viewerPosition)`.
  ///
  /// Returns `0.0` when the target is directly ahead of the viewer or coincides
  /// horizontally with [viewerPosition].
  static double computeHorizontalBearingRadians({
    required Vector3 viewerPosition,
    required Vector3 viewerForward,
    required Vector3 targetPosition,
  }) {
    final dx = targetPosition.x - viewerPosition.x;
    final dz = targetPosition.z - viewerPosition.z;
    final targetHorizLen = math.sqrt(dx * dx + dz * dz);
    if (targetHorizLen <= VrSearchConstants.epsilonDistance) {
      return VrSearchConstants.minNormalizedScore;
    }

    var fx = viewerForward.x;
    var fz = viewerForward.z;
    var forwardHorizLen = math.sqrt(fx * fx + fz * fz);
    if (forwardHorizLen <= VrSearchConstants.epsilonDistance) {
      fx = VrSearchConstants.defaultForwardX;
      fz = VrSearchConstants.defaultForwardZ;
      forwardHorizLen = VrSearchConstants.unitLength;
    }

    final normFx = fx / forwardHorizLen;
    final normFz = fz / forwardHorizLen;
    final normTx = dx / targetHorizLen;
    final normTz = dz / targetHorizLen;

    final dot = (normFx * normTx + normFz * normTz).clamp(
      -VrSearchConstants.unitLength,
      VrSearchConstants.unitLength,
    );
    final crossY = normFx * normTz - normFz * normTx;
    return math.atan2(crossY, dot);
  }

  /// Builds the default built-in VRlizate Metaverse catalog covering Mall zones,
  /// 3D worlds, spatial mini-apps, arcade games, and Earth POIs.
  static List<VrSpatialSearchEntry> buildDefaultCatalog() {
    return <VrSpatialSearchEntry>[
      // Home Mall Zones (`vrlizate_home`)
      VrSpatialSearchEntry(
        id: VrSearchConstants.zoneCentralAtriumId,
        title: VrSearchTranslationConstants.zoneCentralAtriumTitle,
        subtitle: VrSearchTranslationConstants.zoneCentralAtriumSubtitle,
        targetType: VrSearchTargetType.homeZone,
        worldId: VrSearchConstants.defaultMallWorldId,
        position: Vector3(
          VrSearchConstants.zoneAtriumX,
          VrSearchConstants.zoneAtriumY,
          VrSearchConstants.zoneAtriumZ,
        ),
        routeUri:
            '${VrSearchConstants.uriSchemePrefix}${VrSearchConstants.uriHostHome}'
            '${VrSearchConstants.slashPrefix}${VrSearchConstants.zoneCentralAtriumId}',
        keywords: VrSearchTranslationConstants.zoneCentralAtriumKeywords,
      ),
      VrSpatialSearchEntry(
        id: VrSearchConstants.zoneArcadeHallId,
        title: VrSearchTranslationConstants.zoneArcadeHallTitle,
        subtitle: VrSearchTranslationConstants.zoneArcadeHallSubtitle,
        targetType: VrSearchTargetType.homeZone,
        worldId: VrSearchConstants.defaultMallWorldId,
        position: Vector3(
          VrSearchConstants.zoneArcadeX,
          VrSearchConstants.zoneArcadeY,
          VrSearchConstants.zoneArcadeZ,
        ),
        routeUri:
            '${VrSearchConstants.uriSchemePrefix}${VrSearchConstants.uriHostHome}'
            '${VrSearchConstants.slashPrefix}${VrSearchConstants.zoneArcadeHallId}',
        keywords: VrSearchTranslationConstants.zoneArcadeHallKeywords,
      ),
      VrSpatialSearchEntry(
        id: VrSearchConstants.zoneAppGalleryId,
        title: VrSearchTranslationConstants.zoneAppGalleryTitle,
        subtitle: VrSearchTranslationConstants.zoneAppGallerySubtitle,
        targetType: VrSearchTargetType.homeZone,
        worldId: VrSearchConstants.defaultMallWorldId,
        position: Vector3(
          VrSearchConstants.zoneAppGalleryX,
          VrSearchConstants.zoneAppGalleryY,
          VrSearchConstants.zoneAppGalleryZ,
        ),
        routeUri:
            '${VrSearchConstants.uriSchemePrefix}${VrSearchConstants.uriHostHome}'
            '${VrSearchConstants.slashPrefix}${VrSearchConstants.zoneAppGalleryId}',
        keywords: VrSearchTranslationConstants.zoneAppGalleryKeywords,
      ),
      VrSpatialSearchEntry(
        id: VrSearchConstants.zoneWorldPortalBayId,
        title: VrSearchTranslationConstants.zoneWorldPortalBayTitle,
        subtitle: VrSearchTranslationConstants.zoneWorldPortalBaySubtitle,
        targetType: VrSearchTargetType.homeZone,
        worldId: VrSearchConstants.defaultMallWorldId,
        position: Vector3(
          VrSearchConstants.zonePortalBayX,
          VrSearchConstants.zonePortalBayY,
          VrSearchConstants.zonePortalBayZ,
        ),
        routeUri:
            '${VrSearchConstants.uriSchemePrefix}${VrSearchConstants.uriHostHome}'
            '${VrSearchConstants.slashPrefix}${VrSearchConstants.zoneWorldPortalBayId}',
        keywords: VrSearchTranslationConstants.zoneWorldPortalBayKeywords,
      ),
      VrSpatialSearchEntry(
        id: VrSearchConstants.zoneRelaxationSanctuaryId,
        title: VrSearchTranslationConstants.zoneRelaxationSanctuaryTitle,
        subtitle: VrSearchTranslationConstants.zoneRelaxationSanctuarySubtitle,
        targetType: VrSearchTargetType.homeZone,
        worldId: VrSearchConstants.defaultMallWorldId,
        position: Vector3(
          VrSearchConstants.zoneSanctuaryX,
          VrSearchConstants.zoneSanctuaryY,
          VrSearchConstants.zoneSanctuaryZ,
        ),
        routeUri:
            '${VrSearchConstants.uriSchemePrefix}${VrSearchConstants.uriHostHome}'
            '${VrSearchConstants.slashPrefix}${VrSearchConstants.zoneRelaxationSanctuaryId}',
        keywords: VrSearchTranslationConstants.zoneRelaxationSanctuaryKeywords,
      ),

      // 3D Worlds (`vrlizate_world`)
      VrSpatialSearchEntry(
        id: VrSearchConstants.worldCyberMallId,
        title: VrSearchTranslationConstants.worldCyberMallTitle,
        subtitle: VrSearchTranslationConstants.worldCyberMallSubtitle,
        targetType: VrSearchTargetType.world,
        worldId: VrSearchConstants.worldCyberMallId,
        position: Vector3(
          VrSearchConstants.worldCyberMallPortalX,
          VrSearchConstants.worldCyberMallPortalY,
          VrSearchConstants.worldCyberMallPortalZ,
        ),
        routeUri:
            '${VrSearchConstants.uriSchemePrefix}${VrSearchConstants.uriHostWorld}'
            '${VrSearchConstants.slashPrefix}${VrSearchConstants.worldCyberMallId}',
        keywords: VrSearchTranslationConstants.worldCyberMallKeywords,
      ),
      VrSpatialSearchEntry(
        id: VrSearchConstants.worldZenSanctuaryId,
        title: VrSearchTranslationConstants.worldZenSanctuaryTitle,
        subtitle: VrSearchTranslationConstants.worldZenSanctuarySubtitle,
        targetType: VrSearchTargetType.world,
        worldId: VrSearchConstants.worldZenSanctuaryId,
        position: Vector3(
          VrSearchConstants.worldZenSanctuaryPortalX,
          VrSearchConstants.worldZenSanctuaryPortalY,
          VrSearchConstants.worldZenSanctuaryPortalZ,
        ),
        routeUri:
            '${VrSearchConstants.uriSchemePrefix}${VrSearchConstants.uriHostWorld}'
            '${VrSearchConstants.slashPrefix}${VrSearchConstants.worldZenSanctuaryId}',
        keywords: VrSearchTranslationConstants.worldZenSanctuaryKeywords,
      ),
      VrSpatialSearchEntry(
        id: VrSearchConstants.worldEarthGlobeId,
        title: VrSearchTranslationConstants.worldEarthGlobeTitle,
        subtitle: VrSearchTranslationConstants.worldEarthGlobeSubtitle,
        targetType: VrSearchTargetType.world,
        worldId: VrSearchConstants.worldEarthGlobeId,
        position: Vector3(
          VrSearchConstants.worldEarthGlobePortalX,
          VrSearchConstants.worldEarthGlobePortalY,
          VrSearchConstants.worldEarthGlobePortalZ,
        ),
        routeUri:
            '${VrSearchConstants.uriSchemePrefix}${VrSearchConstants.uriHostWorld}'
            '${VrSearchConstants.slashPrefix}${VrSearchConstants.worldEarthGlobeId}',
        keywords: VrSearchTranslationConstants.worldEarthGlobeKeywords,
      ),

      // Spatial Mini-Apps (`vrlizate_apps`)
      VrSpatialSearchEntry(
        id: VrSearchConstants.appWordsphereStudioId,
        title: VrSearchTranslationConstants.appWordsphereStudioTitle,
        subtitle: VrSearchTranslationConstants.appWordsphereStudioSubtitle,
        targetType: VrSearchTargetType.miniApp,
        worldId: VrSearchConstants.defaultMallWorldId,
        position: Vector3(
          VrSearchConstants.appWordsphereX,
          VrSearchConstants.appWordsphereY,
          VrSearchConstants.appWordsphereZ,
        ),
        routeUri:
            '${VrSearchConstants.uriSchemePrefix}${VrSearchConstants.uriHostApp}'
            '${VrSearchConstants.slashPrefix}${VrSearchConstants.appWordsphereStudioId}',
        keywords: VrSearchTranslationConstants.appWordsphereStudioKeywords,
      ),
      VrSpatialSearchEntry(
        id: VrSearchConstants.appSpatialNotesId,
        title: VrSearchTranslationConstants.appSpatialNotesTitle,
        subtitle: VrSearchTranslationConstants.appSpatialNotesSubtitle,
        targetType: VrSearchTargetType.miniApp,
        worldId: VrSearchConstants.defaultMallWorldId,
        position: Vector3(
          VrSearchConstants.appSpatialNotesX,
          VrSearchConstants.appSpatialNotesY,
          VrSearchConstants.appSpatialNotesZ,
        ),
        routeUri:
            '${VrSearchConstants.uriSchemePrefix}${VrSearchConstants.uriHostApp}'
            '${VrSearchConstants.slashPrefix}${VrSearchConstants.appSpatialNotesId}',
        keywords: VrSearchTranslationConstants.appSpatialNotesKeywords,
      ),
      VrSpatialSearchEntry(
        id: VrSearchConstants.appAudioFrequencyChamberId,
        title: VrSearchTranslationConstants.appAudioFrequencyChamberTitle,
        subtitle: VrSearchTranslationConstants.appAudioFrequencyChamberSubtitle,
        targetType: VrSearchTargetType.miniApp,
        worldId: VrSearchConstants.defaultMallWorldId,
        position: Vector3(
          VrSearchConstants.appAudioChamberX,
          VrSearchConstants.appAudioChamberY,
          VrSearchConstants.appAudioChamberZ,
        ),
        routeUri:
            '${VrSearchConstants.uriSchemePrefix}${VrSearchConstants.uriHostApp}'
            '${VrSearchConstants.slashPrefix}${VrSearchConstants.appAudioFrequencyChamberId}',
        keywords: VrSearchTranslationConstants.appAudioFrequencyChamberKeywords,
      ),

      // Arcade & VR Games (`vrlizate_games`)
      VrSpatialSearchEntry(
        id: VrSearchConstants.gameNeonRhythmId,
        title: VrSearchTranslationConstants.gameNeonRhythmTitle,
        subtitle: VrSearchTranslationConstants.gameNeonRhythmSubtitle,
        targetType: VrSearchTargetType.arcadeGame,
        worldId: VrSearchConstants.defaultMallWorldId,
        position: Vector3(
          VrSearchConstants.gameNeonRhythmX,
          VrSearchConstants.gameNeonRhythmY,
          VrSearchConstants.gameNeonRhythmZ,
        ),
        routeUri:
            '${VrSearchConstants.uriSchemePrefix}${VrSearchConstants.uriHostGame}'
            '${VrSearchConstants.slashPrefix}${VrSearchConstants.gameNeonRhythmId}',
        keywords: VrSearchTranslationConstants.gameNeonRhythmKeywords,
      ),
      VrSpatialSearchEntry(
        id: VrSearchConstants.gameRetroAsteroidsId,
        title: VrSearchTranslationConstants.gameRetroAsteroidsTitle,
        subtitle: VrSearchTranslationConstants.gameRetroAsteroidsSubtitle,
        targetType: VrSearchTargetType.arcadeGame,
        worldId: VrSearchConstants.defaultMallWorldId,
        position: Vector3(
          VrSearchConstants.gameRetroAsteroidsX,
          VrSearchConstants.gameRetroAsteroidsY,
          VrSearchConstants.gameRetroAsteroidsZ,
        ),
        routeUri:
            '${VrSearchConstants.uriSchemePrefix}${VrSearchConstants.uriHostGame}'
            '${VrSearchConstants.slashPrefix}${VrSearchConstants.gameRetroAsteroidsId}',
        keywords: VrSearchTranslationConstants.gameRetroAsteroidsKeywords,
      ),
      VrSpatialSearchEntry(
        id: VrSearchConstants.gameVoxelDefenderId,
        title: VrSearchTranslationConstants.gameVoxelDefenderTitle,
        subtitle: VrSearchTranslationConstants.gameVoxelDefenderSubtitle,
        targetType: VrSearchTargetType.arcadeGame,
        worldId: VrSearchConstants.defaultMallWorldId,
        position: Vector3(
          VrSearchConstants.gameVoxelDefenderX,
          VrSearchConstants.gameVoxelDefenderY,
          VrSearchConstants.gameVoxelDefenderZ,
        ),
        routeUri:
            '${VrSearchConstants.uriSchemePrefix}${VrSearchConstants.uriHostGame}'
            '${VrSearchConstants.slashPrefix}${VrSearchConstants.gameVoxelDefenderId}',
        keywords: VrSearchTranslationConstants.gameVoxelDefenderKeywords,
      ),

      // Earth POIs (`vrlizate_earth`)
      VrSpatialSearchEntry(
        id: VrSearchConstants.earthPoiTeotihuacanId,
        title: VrSearchTranslationConstants.earthPoiTeotihuacanTitle,
        subtitle: VrSearchTranslationConstants.earthPoiTeotihuacanSubtitle,
        targetType: VrSearchTargetType.earthCoordinate,
        worldId: VrSearchConstants.worldEarthGlobeId,
        routeUri:
            '${VrSearchConstants.uriSchemePrefix}${VrSearchConstants.uriHostEarth}'
            '${VrSearchConstants.questionPrefix}'
            '${VrSearchConstants.queryKeyLat}=${VrSearchConstants.teotihuacanLat}&'
            '${VrSearchConstants.queryKeyLon}=${VrSearchConstants.teotihuacanLon}',
        keywords: VrSearchTranslationConstants.earthPoiTeotihuacanKeywords,
        metadata: const <String, Object?>{
          VrSearchConstants.keyLat: VrSearchConstants.teotihuacanLat,
          VrSearchConstants.keyLon: VrSearchConstants.teotihuacanLon,
        },
      ),
      VrSpatialSearchEntry(
        id: VrSearchConstants.earthPoiChichenItzaId,
        title: VrSearchTranslationConstants.earthPoiChichenItzaTitle,
        subtitle: VrSearchTranslationConstants.earthPoiChichenItzaSubtitle,
        targetType: VrSearchTargetType.earthCoordinate,
        worldId: VrSearchConstants.worldEarthGlobeId,
        routeUri:
            '${VrSearchConstants.uriSchemePrefix}${VrSearchConstants.uriHostEarth}'
            '${VrSearchConstants.questionPrefix}'
            '${VrSearchConstants.queryKeyLat}=${VrSearchConstants.chichenItzaLat}&'
            '${VrSearchConstants.queryKeyLon}=${VrSearchConstants.chichenItzaLon}',
        keywords: VrSearchTranslationConstants.earthPoiChichenItzaKeywords,
        metadata: const <String, Object?>{
          VrSearchConstants.keyLat: VrSearchConstants.chichenItzaLat,
          VrSearchConstants.keyLon: VrSearchConstants.chichenItzaLon,
        },
      ),
    ];
  }

  double _scoreEntryText({
    required VrSpatialSearchEntry entry,
    required String normalizedQuery,
    required List<String> queryTokens,
  }) {
    if (normalizedQuery.isEmpty) {
      return VrSearchConstants.scoreEmptyQueryBase;
    }

    final normalizedId = _normalizeText(entry.id);
    final normalizedRoute = _normalizeText(entry.routeUri);
    if (normalizedId == normalizedQuery || normalizedRoute == normalizedQuery) {
      return VrSearchConstants.scoreExactIdOrRouteMatch;
    }

    final normalizedTitle = _normalizeText(entry.title);
    if (normalizedTitle == normalizedQuery) {
      return VrSearchConstants.scoreExactTitleMatch;
    }
    if (normalizedTitle.startsWith(normalizedQuery)) {
      return VrSearchConstants.scoreTitlePrefixMatch;
    }
    if (normalizedTitle.contains(normalizedQuery)) {
      return VrSearchConstants.scoreTitleContainsMatch;
    }

    final normalizedKeywords = entry.keywords.map(_normalizeText).toList();
    for (final keyword in normalizedKeywords) {
      if (keyword == normalizedQuery) {
        return VrSearchConstants.scoreKeywordExactMatch;
      }
      if (keyword.startsWith(normalizedQuery)) {
        return VrSearchConstants.scoreKeywordPrefixMatch;
      }
    }

    final normalizedSubtitle = _normalizeText(entry.subtitle);
    if (normalizedSubtitle.contains(normalizedQuery)) {
      return VrSearchConstants.scoreSubtitleContainsMatch;
    }

    if (queryTokens.isEmpty) {
      return VrSearchConstants.minNormalizedScore;
    }

    final candidateTokens = <String>{
      ..._tokenize(normalizedTitle),
      ..._tokenize(normalizedId),
      ..._tokenize(normalizedSubtitle),
      for (final kw in normalizedKeywords) ..._tokenize(kw),
    };

    var matchedTokens = 0;
    for (final qToken in queryTokens) {
      final matched = candidateTokens.any(
        (cToken) =>
            cToken == qToken ||
            (qToken.length >= VrSearchConstants.minPrefixTokenLength &&
                cToken.startsWith(qToken)),
      );
      if (matched) {
        matchedTokens++;
      }
    }

    if (matchedTokens == 0) {
      return VrSearchConstants.minNormalizedScore;
    }

    return (matchedTokens / queryTokens.length) *
        VrSearchConstants.scoreTokenOverlapWeight;
  }

  void _sortHits(List<VrSpatialSearchHit> hits, VrSearchSortMode sortMode) {
    hits.sort((a, b) {
      if (a.isDirectCoordinate != b.isDirectCoordinate) {
        return a.isDirectCoordinate
            ? VrSearchConstants.compareBefore
            : VrSearchConstants.compareAfter;
      }

      switch (sortMode) {
        case VrSearchSortMode.nearestInSpace:
          final distA = a.distanceMeters;
          final distB = b.distanceMeters;
          if (distA != null && distB != null) {
            final cmp = distA.compareTo(distB);
            if (cmp != VrSearchConstants.compareEqual) {
              return cmp;
            }
          } else if (distA != null) {
            return VrSearchConstants.compareBefore;
          } else if (distB != null) {
            return VrSearchConstants.compareAfter;
          }
          return b.relevanceScore.compareTo(a.relevanceScore);

        case VrSearchSortMode.targetType:
          final typeCmp = a.entry.targetType.index.compareTo(
            b.entry.targetType.index,
          );
          if (typeCmp != VrSearchConstants.compareEqual) {
            return typeCmp;
          }
          return b.relevanceScore.compareTo(a.relevanceScore);

        case VrSearchSortMode.relevance:
          final scoreCmp = b.relevanceScore.compareTo(a.relevanceScore);
          if (scoreCmp != VrSearchConstants.compareEqual) {
            return scoreCmp;
          }
          final distA = a.distanceMeters;
          final distB = b.distanceMeters;
          if (distA != null && distB != null) {
            return distA.compareTo(distB);
          }
          return a.entry.title.compareTo(b.entry.title);
      }
    });
  }

  static String _normalizeText(String input) {
    var result = input.trim().toLowerCase();
    VrSearchConstants.diacriticReplacements.forEach((accented, plain) {
      result = result.replaceAll(accented, plain);
    });
    return result;
  }

  static List<String> _tokenize(String normalized) {
    if (normalized.isEmpty) {
      return const <String>[];
    }
    return normalized
        .split(_tokenSplitRegex)
        .where((token) => token.isNotEmpty)
        .toList(growable: false);
  }
}
