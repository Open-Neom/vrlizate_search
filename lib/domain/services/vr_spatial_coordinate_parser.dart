import 'package:vector_math/vector_math.dart';

import '../../utils/constants/vr_search_constants.dart';
import '../../utils/constants/vr_search_translation_constants.dart';
import '../../utils/enums/vr_search_target_type.dart';
import '../models/vr_metaverse_route_intent.dart';
import '../models/vr_spatial_search_entry.dart';

/// Parses 3D coordinates (`[x, y, z]` or `x:10 y:1.6 z:-5`), geographic
/// coordinates (`lat, lon`), shareable portal codes, and `vrlizate://` deep
/// links into synthetic [VrSpatialSearchEntry] and [VrMetaverseRouteIntent]
/// instances.
class VrSpatialCoordinateParser {
  const VrSpatialCoordinateParser();

  static final RegExp _labeledVector3Regex = RegExp(
    VrSearchConstants.labeledVector3Pattern,
    caseSensitive: false,
  );
  static final RegExp _tripleNumberRegex = RegExp(
    VrSearchConstants.tripleNumberPattern,
  );
  static final RegExp _labeledLatLonRegex = RegExp(
    VrSearchConstants.labeledLatLonPattern,
    caseSensitive: false,
  );
  static final RegExp _pairLatLonRegex = RegExp(
    VrSearchConstants.pairLatLonPattern,
  );
  static final RegExp _portalCodeRegex = RegExp(
    VrSearchConstants.portalCodePattern,
    caseSensitive: false,
  );

  /// Attempts to parse [rawInput] as a direct 3D [Vector3] coordinate in meters.
  Vector3? tryParseVector3(String rawInput) {
    final trimmed = rawInput.trim();
    if (trimmed.isEmpty) {
      return null;
    }

    final labeledMatch = _labeledVector3Regex.firstMatch(trimmed);
    if (labeledMatch != null) {
      final x = double.tryParse(
        labeledMatch.group(VrSearchConstants.regexGroupFirst) ??
            VrSearchConstants.emptyString,
      );
      final y = double.tryParse(
        labeledMatch.group(VrSearchConstants.regexGroupSecond) ??
            VrSearchConstants.emptyString,
      );
      final z = double.tryParse(
        labeledMatch.group(VrSearchConstants.regexGroupThird) ??
            VrSearchConstants.emptyString,
      );
      if (x != null && y != null && z != null) {
        return Vector3(x, y, z);
      }
    }

    final tripleMatch = _tripleNumberRegex.firstMatch(trimmed);
    if (tripleMatch != null) {
      final x = double.tryParse(
        tripleMatch.group(VrSearchConstants.regexGroupFirst) ??
            VrSearchConstants.emptyString,
      );
      final y = double.tryParse(
        tripleMatch.group(VrSearchConstants.regexGroupSecond) ??
            VrSearchConstants.emptyString,
      );
      final z = double.tryParse(
        tripleMatch.group(VrSearchConstants.regexGroupThird) ??
            VrSearchConstants.emptyString,
      );
      if (x != null && y != null && z != null) {
        return Vector3(x, y, z);
      }
    }

    return null;
  }

  /// Attempts to parse [rawInput] as geographic `(latitude, longitude)` in degrees.
  ({double latitude, double longitude})? tryParseLatLon(String rawInput) {
    var trimmed = rawInput.trim();
    if (trimmed.isEmpty) {
      return null;
    }
    if (trimmed.toLowerCase().startsWith(VrSearchConstants.geoUriPrefix)) {
      trimmed = trimmed.substring(VrSearchConstants.geoUriPrefix.length).trim();
    }

    final labeledMatch = _labeledLatLonRegex.firstMatch(trimmed);
    if (labeledMatch != null) {
      final lat = double.tryParse(
        labeledMatch.group(VrSearchConstants.regexGroupFirst) ??
            VrSearchConstants.emptyString,
      );
      final lon = double.tryParse(
        labeledMatch.group(VrSearchConstants.regexGroupSecond) ??
            VrSearchConstants.emptyString,
      );
      if (lat != null && lon != null && _isValidLatLon(lat, lon)) {
        return (latitude: lat, longitude: lon);
      }
    }

    final pairMatch = _pairLatLonRegex.firstMatch(trimmed);
    if (pairMatch != null) {
      final lat = double.tryParse(
        pairMatch.group(VrSearchConstants.regexGroupFirst) ??
            VrSearchConstants.emptyString,
      );
      final lon = double.tryParse(
        pairMatch.group(VrSearchConstants.regexGroupSecond) ??
            VrSearchConstants.emptyString,
      );
      if (lat != null && lon != null && _isValidLatLon(lat, lon)) {
        return (latitude: lat, longitude: lon);
      }
    }

    return null;
  }

  /// Parses [rawInput] into a synthetic [VrSpatialSearchEntry] when it matches
  /// a `vrlizate://` deep link, 3D coordinate, Earth coordinate, portal code,
  /// or explicit assistant command prefix.
  VrSpatialSearchEntry? tryParseEntry(
    String rawInput, {
    String currentWorldId = VrSearchConstants.defaultMallWorldId,
  }) {
    final trimmed = rawInput.trim();
    if (trimmed.isEmpty) {
      return null;
    }

    if (trimmed.toLowerCase().startsWith(VrSearchConstants.uriSchemePrefix)) {
      return _tryParseDeepLinkEntry(trimmed, currentWorldId: currentWorldId);
    }

    final vector = tryParseVector3(trimmed);
    if (vector != null) {
      return _buildSpatialCoordinateEntry(
        vector,
        worldId: currentWorldId,
      );
    }

    final geo = tryParseLatLon(trimmed);
    if (geo != null) {
      return _buildEarthCoordinateEntry(geo.latitude, geo.longitude);
    }

    if (_portalCodeRegex.hasMatch(trimmed)) {
      final normalizedCode = trimmed.startsWith(VrSearchConstants.hashPrefix)
          ? trimmed.substring(VrSearchConstants.hashPrefix.length).toUpperCase()
          : trimmed.toUpperCase();
      return _buildPortalCodeEntry(
        normalizedCode,
        worldId: currentWorldId,
      );
    }

    final assistantPrompt = _extractExplicitAssistantPrompt(trimmed);
    if (assistantPrompt != null && assistantPrompt.isNotEmpty) {
      return buildAssistantCommandEntry(
        assistantPrompt,
        worldId: currentWorldId,
      );
    }

    return null;
  }

  /// Parses [rawInput] directly into an executable [VrMetaverseRouteIntent] if
  /// it represents a coordinate, deep link, portal code, or explicit command.
  VrMetaverseRouteIntent? tryParseIntent(
    String rawInput, {
    String currentWorldId = VrSearchConstants.defaultMallWorldId,
  }) {
    final entry = tryParseEntry(rawInput, currentWorldId: currentWorldId);
    if (entry == null) {
      return null;
    }
    return VrMetaverseRouteIntent.fromEntry(entry, rawQuery: rawInput.trim());
  }

  /// Constructs a synthetic [VrSpatialSearchEntry] for a natural language
  /// command targeted at `vrlizate_assistant`.
  VrSpatialSearchEntry buildAssistantCommandEntry(
    String prompt, {
    String worldId = VrSearchConstants.defaultMallWorldId,
  }) {
    final cleanPrompt = prompt.trim();
    final encodedQuery = Uri.encodeQueryComponent(cleanPrompt);
    final uri =
        '${VrSearchConstants.uriSchemePrefix}${VrSearchConstants.uriHostAssistant}'
        '${VrSearchConstants.questionPrefix}${VrSearchConstants.queryKeyQuery}=$encodedQuery';
    return VrSpatialSearchEntry(
      id: '${VrSearchConstants.syntheticAssistantIdPrefix}${cleanPrompt.hashCode.abs()}',
      title:
          '${VrSearchTranslationConstants.directAssistantCommandTitlePrefix}'
          '${VrSearchConstants.colonSpaceSeparator}$cleanPrompt',
      subtitle: VrSearchTranslationConstants.directAssistantCommandSubtitle,
      targetType: VrSearchTargetType.assistantCommand,
      worldId: worldId,
      routeUri: uri,
      metadata: <String, Object?>{
        VrSearchConstants.keyAssistantPrompt: cleanPrompt,
      },
    );
  }

  VrSpatialSearchEntry? _tryParseDeepLinkEntry(
    String rawUri, {
    required String currentWorldId,
  }) {
    final uri = Uri.tryParse(rawUri);
    if (uri == null ||
        uri.scheme.toLowerCase() != VrSearchConstants.uriScheme) {
      return null;
    }

    final host = uri.host.toLowerCase();
    final pathSegment = uri.pathSegments.isNotEmpty
        ? uri.pathSegments.first.trim()
        : VrSearchConstants.emptyString;
    final worldId =
        uri.queryParameters[VrSearchConstants.queryKeyWorld] ?? currentWorldId;
    final queryPosition = _extractVectorFromQuery(uri);

    switch (host) {
      case VrSearchConstants.uriHostCoord:
        final pos =
            queryPosition ??
            (pathSegment.isNotEmpty ? tryParseVector3(pathSegment) : null);
        if (pos == null) {
          return null;
        }
        return _buildSpatialCoordinateEntry(pos, worldId: worldId);

      case VrSearchConstants.uriHostEarth:
        final latParam = double.tryParse(
          uri.queryParameters[VrSearchConstants.queryKeyLat] ??
              VrSearchConstants.emptyString,
        );
        final lonParam = double.tryParse(
          uri.queryParameters[VrSearchConstants.queryKeyLon] ??
              uri.queryParameters[VrSearchConstants.queryKeyLng] ??
              VrSearchConstants.emptyString,
        );
        if (latParam != null &&
            lonParam != null &&
            _isValidLatLon(latParam, lonParam)) {
          return _buildEarthCoordinateEntry(latParam, lonParam);
        }
        final pathGeo = pathSegment.isNotEmpty
            ? tryParseLatLon(pathSegment)
            : null;
        if (pathGeo != null) {
          return _buildEarthCoordinateEntry(
            pathGeo.latitude,
            pathGeo.longitude,
          );
        }
        return null;

      case VrSearchConstants.uriHostPortal:
        if (pathSegment.isEmpty) {
          return null;
        }
        return _buildPortalCodeEntry(
          pathSegment.toUpperCase(),
          worldId: worldId,
          position: queryPosition,
        );

      case VrSearchConstants.uriHostAssistant:
        final q =
            uri.queryParameters[VrSearchConstants.queryKeyQuery] ?? pathSegment;
        if (q.trim().isEmpty) {
          return null;
        }
        return buildAssistantCommandEntry(q, worldId: worldId);

      case VrSearchConstants.uriHostWorld:
        if (pathSegment.isEmpty) {
          return null;
        }
        return VrSpatialSearchEntry(
          id: pathSegment,
          title: pathSegment,
          subtitle: VrSearchTranslationConstants.zoneWorldPortalBaySubtitle,
          targetType: VrSearchTargetType.world,
          worldId: pathSegment,
          position: queryPosition,
          routeUri: rawUri,
        );

      case VrSearchConstants.uriHostHome:
        if (pathSegment.isEmpty) {
          return null;
        }
        return VrSpatialSearchEntry(
          id: pathSegment,
          title: pathSegment,
          subtitle: VrSearchTranslationConstants.zoneCentralAtriumSubtitle,
          targetType: VrSearchTargetType.homeZone,
          worldId: worldId,
          position: queryPosition,
          routeUri: rawUri,
        );

      case VrSearchConstants.uriHostApp:
        if (pathSegment.isEmpty) {
          return null;
        }
        return VrSpatialSearchEntry(
          id: pathSegment,
          title: pathSegment,
          subtitle: VrSearchTranslationConstants.zoneAppGallerySubtitle,
          targetType: VrSearchTargetType.miniApp,
          worldId: worldId,
          position: queryPosition,
          routeUri: rawUri,
        );

      case VrSearchConstants.uriHostGame:
        if (pathSegment.isEmpty) {
          return null;
        }
        return VrSpatialSearchEntry(
          id: pathSegment,
          title: pathSegment,
          subtitle: VrSearchTranslationConstants.zoneArcadeHallSubtitle,
          targetType: VrSearchTargetType.arcadeGame,
          worldId: worldId,
          position: queryPosition,
          routeUri: rawUri,
        );

      case VrSearchConstants.uriHostNode:
        if (pathSegment.isEmpty) {
          return null;
        }
        return VrSpatialSearchEntry(
          id: pathSegment,
          title:
              '${VrSearchTranslationConstants.directSceneNodeTitlePrefix}'
              '${VrSearchConstants.colonSpaceSeparator}$pathSegment',
          subtitle: VrSearchTranslationConstants.directSceneNodeSubtitle,
          targetType: VrSearchTargetType.sceneNode,
          worldId: worldId,
          position: queryPosition,
          routeUri: rawUri,
        );

      default:
        return null;
    }
  }

  Vector3? _extractVectorFromQuery(Uri uri) {
    final x = double.tryParse(
      uri.queryParameters[VrSearchConstants.queryKeyX] ??
          VrSearchConstants.emptyString,
    );
    final y = double.tryParse(
      uri.queryParameters[VrSearchConstants.queryKeyY] ??
          VrSearchConstants.emptyString,
    );
    final z = double.tryParse(
      uri.queryParameters[VrSearchConstants.queryKeyZ] ??
          VrSearchConstants.emptyString,
    );
    if (x != null && y != null && z != null) {
      return Vector3(x, y, z);
    }
    return null;
  }

  VrSpatialSearchEntry _buildSpatialCoordinateEntry(
    Vector3 position, {
    required String worldId,
  }) {
    final xStr = position.x.toStringAsFixed(
      VrSearchConstants.coordinateDecimalPlaces,
    );
    final yStr = position.y.toStringAsFixed(
      VrSearchConstants.coordinateDecimalPlaces,
    );
    final zStr = position.z.toStringAsFixed(
      VrSearchConstants.coordinateDecimalPlaces,
    );
    final uri =
        '${VrSearchConstants.uriSchemePrefix}${VrSearchConstants.uriHostCoord}'
        '${VrSearchConstants.questionPrefix}'
        '${VrSearchConstants.queryKeyX}=$xStr&'
        '${VrSearchConstants.queryKeyY}=$yStr&'
        '${VrSearchConstants.queryKeyZ}=$zStr&'
        '${VrSearchConstants.queryKeyWorld}=$worldId';
    return VrSpatialSearchEntry(
      id:
          '${VrSearchConstants.syntheticCoordIdPrefix}'
          '${xStr}_${yStr}_$zStr',
      title:
          '${VrSearchTranslationConstants.directSpatialCoordinateTitlePrefix} '
          '${VrSearchConstants.openParen}'
          '$xStr${VrSearchConstants.commaSeparator}'
          '$yStr${VrSearchConstants.commaSeparator}'
          '$zStr${VrSearchConstants.closeParen}',
      subtitle: VrSearchTranslationConstants.directSpatialCoordinateSubtitle,
      targetType: VrSearchTargetType.spatialCoordinate,
      worldId: worldId,
      position: position,
      routeUri: uri,
    );
  }

  VrSpatialSearchEntry _buildEarthCoordinateEntry(
    double latitude,
    double longitude,
  ) {
    final latStr = latitude.toStringAsFixed(VrSearchConstants.geoDecimalPlaces);
    final lonStr = longitude.toStringAsFixed(
      VrSearchConstants.geoDecimalPlaces,
    );
    final uri =
        '${VrSearchConstants.uriSchemePrefix}${VrSearchConstants.uriHostEarth}'
        '${VrSearchConstants.questionPrefix}'
        '${VrSearchConstants.queryKeyLat}=$latStr&'
        '${VrSearchConstants.queryKeyLon}=$lonStr';
    return VrSpatialSearchEntry(
      id: '${VrSearchConstants.syntheticEarthIdPrefix}${latStr}_$lonStr',
      title:
          '${VrSearchTranslationConstants.directEarthCoordinateTitlePrefix} '
          '${VrSearchConstants.openParen}'
          '$latStr${VrSearchConstants.commaSeparator}$lonStr'
          '${VrSearchConstants.closeParen}',
      subtitle: VrSearchTranslationConstants.directEarthCoordinateSubtitle,
      targetType: VrSearchTargetType.earthCoordinate,
      worldId: VrSearchConstants.worldEarthGlobeId,
      routeUri: uri,
      metadata: <String, Object?>{
        VrSearchConstants.keyLat: latitude,
        VrSearchConstants.keyLon: longitude,
      },
    );
  }

  VrSpatialSearchEntry _buildPortalCodeEntry(
    String normalizedCode, {
    required String worldId,
    Vector3? position,
  }) {
    final uri =
        '${VrSearchConstants.uriSchemePrefix}${VrSearchConstants.uriHostPortal}'
        '${VrSearchConstants.slashPrefix}$normalizedCode';
    return VrSpatialSearchEntry(
      id: '${VrSearchConstants.syntheticPortalIdPrefix}$normalizedCode',
      title:
          '${VrSearchTranslationConstants.directPortalCodeTitlePrefix}'
          '${VrSearchConstants.colonSpaceSeparator}$normalizedCode',
      subtitle: VrSearchTranslationConstants.directPortalCodeSubtitle,
      targetType: VrSearchTargetType.portalCode,
      worldId: worldId,
      position: position,
      routeUri: uri,
      metadata: <String, Object?>{
        VrSearchConstants.keyPortalCode: normalizedCode,
      },
    );
  }

  String? _extractExplicitAssistantPrompt(String trimmed) {
    final lower = trimmed.toLowerCase();
    if (lower.startsWith(VrSearchConstants.slashPrefix) ||
        lower.startsWith(VrSearchConstants.questionPrefix)) {
      return trimmed.substring(VrSearchConstants.slashPrefix.length).trim();
    }
    if (lower.startsWith(VrSearchConstants.atNeomagePrefix)) {
      return trimmed.substring(VrSearchConstants.atNeomagePrefix.length).trim();
    }
    if (lower.startsWith(VrSearchConstants.neomageColonPrefix)) {
      return trimmed
          .substring(VrSearchConstants.neomageColonPrefix.length)
          .trim();
    }
    if (lower.startsWith(VrSearchConstants.assistantColonPrefix)) {
      return trimmed
          .substring(VrSearchConstants.assistantColonPrefix.length)
          .trim();
    }
    if (lower.startsWith(VrSearchConstants.asistenteColonPrefix)) {
      return trimmed
          .substring(VrSearchConstants.asistenteColonPrefix.length)
          .trim();
    }
    return null;
  }

  bool _isValidLatLon(double latitude, double longitude) {
    return latitude >= VrSearchConstants.minLatitude &&
        latitude <= VrSearchConstants.maxLatitude &&
        longitude >= VrSearchConstants.minLongitude &&
        longitude <= VrSearchConstants.maxLongitude;
  }
}
