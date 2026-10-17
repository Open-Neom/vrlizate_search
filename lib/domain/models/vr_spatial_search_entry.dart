import 'package:vector_math/vector_math.dart';

import '../../utils/constants/vr_search_constants.dart';
import '../../utils/enums/vr_search_target_type.dart';

/// Represents an indexable 3D spatial or metaverse destination inside VRlizate.
class VrSpatialSearchEntry {
  VrSpatialSearchEntry({
    required this.id,
    required this.title,
    this.subtitle = '',
    required this.targetType,
    this.worldId = VrSearchConstants.defaultMallWorldId,
    Vector3? position,
    required this.routeUri,
    List<String> keywords = const <String>[],
    Map<String, Object?> metadata = const <String, Object?>{},
  }) : _position = position?.clone(),
       keywords = List<String>.unmodifiable(keywords),
       metadata = Map<String, Object?>.unmodifiable(metadata);

  final String id;
  final String title;
  final String subtitle;
  final VrSearchTargetType targetType;
  final String worldId;
  final Vector3? _position;
  final String routeUri;
  final List<String> keywords;
  final Map<String, Object?> metadata;

  /// Cloned 3D coordinates in meters within [worldId], or `null` if non-local.
  Vector3? get position => _position?.clone();

  VrSpatialSearchEntry copyWith({
    String? id,
    String? title,
    String? subtitle,
    VrSearchTargetType? targetType,
    String? worldId,
    Vector3? position,
    bool clearPosition = false,
    String? routeUri,
    List<String>? keywords,
    Map<String, Object?>? metadata,
  }) {
    return VrSpatialSearchEntry(
      id: id ?? this.id,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      targetType: targetType ?? this.targetType,
      worldId: worldId ?? this.worldId,
      position: clearPosition ? null : (position ?? _position),
      routeUri: routeUri ?? this.routeUri,
      keywords: keywords ?? this.keywords,
      metadata: metadata ?? this.metadata,
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
    VrSearchConstants.keyId: id,
    VrSearchConstants.keyTitle: title,
    VrSearchConstants.keySubtitle: subtitle,
    VrSearchConstants.keyTargetType: targetType.name,
    VrSearchConstants.keyWorldId: worldId,
    VrSearchConstants.keyPosition: _position == null
        ? null
        : <double>[_position.x, _position.y, _position.z],
    VrSearchConstants.keyRouteUri: routeUri,
    VrSearchConstants.keyKeywords: keywords,
    VrSearchConstants.keyMetadata: metadata,
  };

  factory VrSpatialSearchEntry.fromJson(Map<String, Object?> json) {
    final rawTargetType = json[VrSearchConstants.keyTargetType];
    final targetType = VrSearchTargetType.values.firstWhere(
      (type) => type.name == rawTargetType,
      orElse: () => VrSearchTargetType.world,
    );

    Vector3? parsedPosition;
    final rawPosition = json[VrSearchConstants.keyPosition];
    if (rawPosition is List &&
        rawPosition.length >= VrSearchConstants.coordinateComponentCount) {
      final x = rawPosition[0];
      final y = rawPosition[1];
      final z = rawPosition[2];
      if (x is num && y is num && z is num) {
        parsedPosition = Vector3(x.toDouble(), y.toDouble(), z.toDouble());
      }
    }

    final rawKeywords = json[VrSearchConstants.keyKeywords];
    final parsedKeywords = rawKeywords is List
        ? rawKeywords.whereType<String>().toList()
        : const <String>[];

    final rawMetadata = json[VrSearchConstants.keyMetadata];
    final parsedMetadata = rawMetadata is Map<String, Object?>
        ? rawMetadata
        : (rawMetadata is Map
              ? Map<String, Object?>.from(rawMetadata)
              : const <String, Object?>{});

    return VrSpatialSearchEntry(
      id: (json[VrSearchConstants.keyId] as String?) ?? '',
      title: (json[VrSearchConstants.keyTitle] as String?) ?? '',
      subtitle: (json[VrSearchConstants.keySubtitle] as String?) ?? '',
      targetType: targetType,
      worldId:
          (json[VrSearchConstants.keyWorldId] as String?) ??
          VrSearchConstants.defaultMallWorldId,
      position: parsedPosition,
      routeUri: (json[VrSearchConstants.keyRouteUri] as String?) ?? '',
      keywords: parsedKeywords,
      metadata: parsedMetadata,
    );
  }
}
