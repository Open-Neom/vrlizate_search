/// Core constants, URI schemes, spatial defaults, scoring weights, and
/// JSON serialization keys for `vrlizate_search`.
abstract final class VrSearchConstants {
  // URI scheme & hosts
  static const String uriScheme = 'vrlizate';
  static const String uriSchemePrefix = 'vrlizate://';
  static const String geoUriPrefix = 'geo:';

  static const String uriHostWorld = 'world';
  static const String uriHostHome = 'home';
  static const String uriHostApp = 'app';
  static const String uriHostGame = 'game';
  static const String uriHostNode = 'node';
  static const String uriHostCoord = 'coord';
  static const String uriHostEarth = 'earth';
  static const String uriHostPortal = 'portal';
  static const String uriHostAssistant = 'assistant';

  // URI query parameters
  static const String queryKeyX = 'x';
  static const String queryKeyY = 'y';
  static const String queryKeyZ = 'z';
  static const String queryKeyLat = 'lat';
  static const String queryKeyLon = 'lon';
  static const String queryKeyLng = 'lng';
  static const String queryKeyWorld = 'world';
  static const String queryKeyQuery = 'q';

  // Coordinate & command prefixes
  static const String axisPrefixX = 'x';
  static const String axisPrefixY = 'y';
  static const String axisPrefixZ = 'z';
  static const String coordPrefixLat = 'lat';
  static const String coordPrefixLon = 'lon';
  static const String coordPrefixLng = 'lng';

  static const String portalCodePrefix = 'PORTAL-';
  static const String roomCodePrefix = 'ROOM-';
  static const String avatarCodePrefix = 'AVATAR-';
  static const String hashPrefix = '#';
  static const String slashPrefix = '/';
  static const String questionPrefix = '?';
  static const String atNeomagePrefix = '@neomage';
  static const String neomageColonPrefix = 'neomage:';
  static const String assistantColonPrefix = 'assistant:';
  static const String asistenteColonPrefix = 'asistente:';

  // Formatting & parsing patterns
  static const String emptyString = '';
  static const String spaceSeparator = ' ';
  static const String commaSeparator = ', ';
  static const String compactCommaSeparator = ',';
  static const String underscoreSeparator = '_';
  static const String colonSpaceSeparator = ': ';
  static const String openParen = '(';
  static const String closeParen = ')';
  static const String labeledVector3Pattern =
      r'^\s*x\s*[:=]\s*(-?\d+(?:\.\d+)?)\s*[,;\s]+\s*y\s*[:=]\s*(-?\d+(?:\.\d+)?)\s*[,;\s]+\s*z\s*[:=]\s*(-?\d+(?:\.\d+)?)\s*$';
  static const String tripleNumberPattern =
      r'^[\[\(\s]*(-?\d+(?:\.\d+)?)\s*(?:,\s*|\s+)(-?\d+(?:\.\d+)?)\s*(?:,\s*|\s+)(-?\d+(?:\.\d+)?)[\]\)\s]*$';
  static const String labeledLatLonPattern =
      r'^\s*lat\s*[:=]\s*(-?\d+(?:\.\d+)?)\s*[,;\s]+\s*(?:lon|lng)\s*[:=]\s*(-?\d+(?:\.\d+)?)\s*$';
  static const String pairLatLonPattern =
      r'^[\[\(\s]*(-?\d+(?:\.\d+)?)\s*,\s*(-?\d+(?:\.\d+)?)[\]\)\s]*$';
  static const String portalCodePattern =
      r'^#?(?:PORTAL|ROOM|AVATAR)-[A-Za-z0-9_-]{2,24}$';
  static const String tokenSplitPattern = r'[^a-z0-9ñ]+';

  // Diacritic folding pairs
  static const Map<String, String> diacriticReplacements = <String, String>{
    'á': 'a',
    'é': 'e',
    'í': 'i',
    'ó': 'o',
    'ú': 'u',
    'ü': 'u',
  };

  // Regex group indices
  static const int regexGroupFirst = 1;
  static const int regexGroupSecond = 2;
  static const int regexGroupThird = 3;

  // Vector component indices
  static const int vectorIndexX = 0;
  static const int vectorIndexY = 1;
  static const int vectorIndexZ = 2;

  // Comparison constants
  static const int compareBefore = -1;
  static const int compareEqual = 0;
  static const int compareAfter = 1;

  // Default World & Mall Zone IDs
  static const String defaultMallWorldId = 'vrlizate_home_mall';
  static const String zoneCentralAtriumId = 'central_atrium';
  static const String zoneArcadeHallId = 'arcade_hall';
  static const String zoneAppGalleryId = 'app_gallery';
  static const String zoneWorldPortalBayId = 'world_portal_bay';
  static const String zoneRelaxationSanctuaryId = 'relaxation_sanctuary';

  // Built-in Worlds (`vrlizate_world`)
  static const String worldCyberMallId = 'world_cyber_mall';
  static const String worldZenSanctuaryId = 'world_zen_sanctuary';
  static const String worldEarthGlobeId = 'world_earth_globe';

  // Built-in Spatial Mini-Apps (`vrlizate_apps`)
  static const String appWordsphereStudioId = 'app_wordsphere_studio';
  static const String appSpatialNotesId = 'app_spatial_notes';
  static const String appAudioFrequencyChamberId =
      'app_audio_frequency_chamber';

  // Built-in Arcade & VR Games (`vrlizate_games`)
  static const String gameNeonRhythmId = 'game_neon_rhythm';
  static const String gameRetroAsteroidsId = 'game_retro_asteroids';
  static const String gameVoxelDefenderId = 'game_voxel_defender';

  // Built-in Earth POIs (`vrlizate_earth`)
  static const String earthPoiTeotihuacanId = 'earth_poi_teotihuacan';
  static const String earthPoiChichenItzaId = 'earth_poi_chichen_itza';

  // Synthetic IDs
  static const String syntheticCoordIdPrefix = 'coord_';
  static const String syntheticEarthIdPrefix = 'earth_';
  static const String syntheticPortalIdPrefix = 'portal_';
  static const String syntheticNodeIdPrefix = 'node_';
  static const String syntheticAssistantIdPrefix = 'assistant_cmd_';

  // Default viewer pose & 3D coordinates (meters)
  static const double originCoordinate = 0.0;
  static const double defaultEyeHeightMeters = 1.6;
  static const double defaultForwardX = 0.0;
  static const double defaultForwardY = 0.0;
  static const double defaultForwardZ = -1.0;

  static const double zoneAtriumX = 0.0;
  static const double zoneAtriumY = 0.0;
  static const double zoneAtriumZ = 0.0;

  static const double zoneArcadeX = -12.0;
  static const double zoneArcadeY = 0.0;
  static const double zoneArcadeZ = -8.0;

  static const double zoneAppGalleryX = 12.0;
  static const double zoneAppGalleryY = 0.0;
  static const double zoneAppGalleryZ = -8.0;

  static const double zonePortalBayX = 0.0;
  static const double zonePortalBayY = 0.0;
  static const double zonePortalBayZ = -18.0;

  static const double zoneSanctuaryX = 0.0;
  static const double zoneSanctuaryY = 0.0;
  static const double zoneSanctuaryZ = 14.0;

  static const double appWordsphereX = 10.0;
  static const double appWordsphereY = 1.4;
  static const double appWordsphereZ = -6.0;

  static const double appSpatialNotesX = 14.0;
  static const double appSpatialNotesY = 1.4;
  static const double appSpatialNotesZ = -9.0;

  static const double appAudioChamberX = 0.0;
  static const double appAudioChamberY = 1.2;
  static const double appAudioChamberZ = 16.0;

  static const double gameNeonRhythmX = -10.0;
  static const double gameNeonRhythmY = 1.2;
  static const double gameNeonRhythmZ = -6.0;

  static const double gameRetroAsteroidsX = -14.0;
  static const double gameRetroAsteroidsY = 1.2;
  static const double gameRetroAsteroidsZ = -9.0;

  static const double gameVoxelDefenderX = -12.0;
  static const double gameVoxelDefenderY = 1.2;
  static const double gameVoxelDefenderZ = -12.0;

  static const double worldCyberMallPortalX = -4.0;
  static const double worldCyberMallPortalY = 0.0;
  static const double worldCyberMallPortalZ = -18.0;

  static const double worldZenSanctuaryPortalX = 4.0;
  static const double worldZenSanctuaryPortalY = 0.0;
  static const double worldZenSanctuaryPortalZ = -18.0;

  static const double worldEarthGlobePortalX = 0.0;
  static const double worldEarthGlobePortalY = 0.0;
  static const double worldEarthGlobePortalZ = -20.0;

  // Geographic limits & POI coordinates
  static const double minLatitude = -90.0;
  static const double maxLatitude = 90.0;
  static const double minLongitude = -180.0;
  static const double maxLongitude = 180.0;

  static const double teotihuacanLat = 19.6925;
  static const double teotihuacanLon = -98.8438;
  static const double chichenItzaLat = 20.6843;
  static const double chichenItzaLon = -88.5678;

  // Search & ranking parameters
  static const int defaultMaxResults = 12;
  static const int minMaxResults = 1;
  static const int maxMaxResults = 100;
  static const int coordinateComponentCount = 3;
  static const int geoComponentCount = 2;
  static const int coordinateDecimalPlaces = 2;
  static const int geoDecimalPlaces = 4;
  static const int portalCodeMinLength = 4;
  static const int portalCodeMaxLength = 24;

  static const double scoreDirectCoordinateHit = 1.0;
  static const double scoreExactIdOrRouteMatch = 0.98;
  static const double scoreExactTitleMatch = 0.95;
  static const double scoreTitlePrefixMatch = 0.85;
  static const double scoreTitleContainsMatch = 0.72;
  static const double scoreKeywordExactMatch = 0.68;
  static const double scoreKeywordPrefixMatch = 0.58;
  static const double scoreSubtitleContainsMatch = 0.45;
  static const double scoreTokenOverlapWeight = 0.65;
  static const double scoreEmptyQueryBase = 0.50;
  static const double maxProximityBoost = 0.15;
  static const double proximityDecayMeters = 25.0;
  static const double minRelevanceThreshold = 0.15;
  static const double minIntentCatalogScore = 0.45;
  static const int minPrefixTokenLength = 3;
  static const double maxNormalizedScore = 1.0;
  static const double minNormalizedScore = 0.0;
  static const double epsilonDistance = 1e-6;
  static const double unitLength = 1.0;

  // JSON & Metadata Keys
  static const String keyId = 'id';
  static const String keyTitle = 'title';
  static const String keySubtitle = 'subtitle';
  static const String keyTargetType = 'targetType';
  static const String keyWorldId = 'worldId';
  static const String keyPosition = 'position';
  static const String keyRouteUri = 'routeUri';
  static const String keyKeywords = 'keywords';
  static const String keyMetadata = 'metadata';
  static const String keyLat = 'lat';
  static const String keyLon = 'lon';
  static const String keyPortalCode = 'portalCode';
  static const String keyAssistantPrompt = 'assistantPrompt';

  static const String keyRawText = 'rawText';
  static const String keyViewerPosition = 'viewerPosition';
  static const String keyViewerForward = 'viewerForward';
  static const String keyAllowedTypes = 'allowedTypes';
  static const String keySortMode = 'sortMode';
  static const String keyMaxResults = 'maxResults';

  static const String keyEntry = 'entry';
  static const String keyRelevanceScore = 'relevanceScore';
  static const String keyDistanceMeters = 'distanceMeters';
  static const String keyHorizontalBearingRadians = 'horizontalBearingRadians';
  static const String keyIsDirectCoordinate = 'isDirectCoordinate';

  static const String keyTargetId = 'targetId';
  static const String keyTargetWorldId = 'targetWorldId';
  static const String keyTeleportPosition = 'teleportPosition';
  static const String keyDeepLinkUri = 'deepLinkUri';
  static const String keyRawQuery = 'rawQuery';
}
