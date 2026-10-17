import 'package:vector_math/vector_math.dart';

import '../../utils/constants/vr_search_constants.dart';
import '../../utils/enums/vr_search_target_type.dart';
import 'vr_spatial_search_entry.dart';
import 'vr_spatial_search_hit.dart';

/// Executable teleport, world switch, app launch, or assistant command intent
/// resolved from Wordsphere text input or a selected [VrSpatialSearchHit].
class VrMetaverseRouteIntent {
  VrMetaverseRouteIntent({
    required this.targetType,
    required this.targetId,
    required this.title,
    this.targetWorldId = VrSearchConstants.defaultMallWorldId,
    Vector3? teleportPosition,
    required this.deepLinkUri,
    required this.rawQuery,
  }) : _teleportPosition = teleportPosition?.clone();

  final VrSearchTargetType targetType;
  final String targetId;
  final String title;
  final String targetWorldId;
  final Vector3? _teleportPosition;
  final String deepLinkUri;
  final String rawQuery;

  /// Target 3D teleport position in meters within [targetWorldId], if any.
  Vector3? get teleportPosition => _teleportPosition?.clone();

  factory VrMetaverseRouteIntent.fromEntry(
    VrSpatialSearchEntry entry, {
    String rawQuery = '',
  }) {
    return VrMetaverseRouteIntent(
      targetType: entry.targetType,
      targetId: entry.id,
      title: entry.title,
      targetWorldId: entry.worldId,
      teleportPosition: entry.position,
      deepLinkUri: entry.routeUri,
      rawQuery: rawQuery,
    );
  }

  factory VrMetaverseRouteIntent.fromHit(
    VrSpatialSearchHit hit, {
    String rawQuery = '',
  }) {
    return VrMetaverseRouteIntent.fromEntry(hit.entry, rawQuery: rawQuery);
  }

  Map<String, Object?> toJson() => <String, Object?>{
    VrSearchConstants.keyTargetType: targetType.name,
    VrSearchConstants.keyTargetId: targetId,
    VrSearchConstants.keyTitle: title,
    VrSearchConstants.keyTargetWorldId: targetWorldId,
    VrSearchConstants.keyTeleportPosition: _teleportPosition == null
        ? null
        : <double>[
            _teleportPosition.x,
            _teleportPosition.y,
            _teleportPosition.z,
          ],
    VrSearchConstants.keyDeepLinkUri: deepLinkUri,
    VrSearchConstants.keyRawQuery: rawQuery,
  };

  factory VrMetaverseRouteIntent.fromJson(Map<String, Object?> json) {
    final rawTargetType = json[VrSearchConstants.keyTargetType];
    final targetType = VrSearchTargetType.values.firstWhere(
      (type) => type.name == rawTargetType,
      orElse: () => VrSearchTargetType.world,
    );

    Vector3? parsedPosition;
    final rawPosition = json[VrSearchConstants.keyTeleportPosition];
    if (rawPosition is List &&
        rawPosition.length >= VrSearchConstants.coordinateComponentCount) {
      final x = rawPosition[0];
      final y = rawPosition[1];
      final z = rawPosition[2];
      if (x is num && y is num && z is num) {
        parsedPosition = Vector3(x.toDouble(), y.toDouble(), z.toDouble());
      }
    }

    return VrMetaverseRouteIntent(
      targetType: targetType,
      targetId: (json[VrSearchConstants.keyTargetId] as String?) ?? '',
      title: (json[VrSearchConstants.keyTitle] as String?) ?? '',
      targetWorldId:
          (json[VrSearchConstants.keyTargetWorldId] as String?) ??
          VrSearchConstants.defaultMallWorldId,
      teleportPosition: parsedPosition,
      deepLinkUri: (json[VrSearchConstants.keyDeepLinkUri] as String?) ?? '',
      rawQuery: (json[VrSearchConstants.keyRawQuery] as String?) ?? '',
    );
  }
}
