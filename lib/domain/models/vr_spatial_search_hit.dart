import '../../utils/constants/vr_search_constants.dart';
import 'vr_spatial_search_entry.dart';

/// Ranked spatial search hit with 3D Euclidean distance and signed horizontal
/// bearing angle relative to the viewer's forward gaze.
class VrSpatialSearchHit {
  const VrSpatialSearchHit({
    required this.entry,
    required this.relevanceScore,
    this.distanceMeters,
    this.horizontalBearingRadians,
    this.isDirectCoordinate = false,
  });

  final VrSpatialSearchEntry entry;

  /// Normalized relevance score (`0.0` to `1.0`).
  final double relevanceScore;

  /// 3D Euclidean distance in meters from `viewerPosition` to `entry.position`,
  /// or `null` when the entry does not have a local 3D coordinate.
  final double? distanceMeters;

  /// Signed yaw angle in radians (`-pi` to `+pi`) on the XZ horizontal plane
  /// from the viewer's forward vector to the target entry so VR HUDs can render
  /// directional compass arrows or laser guides.
  final double? horizontalBearingRadians;

  /// Whether this hit was synthesized directly from coordinates, a portal code,
  /// or a `vrlizate://` deep-link URI.
  final bool isDirectCoordinate;

  Map<String, Object?> toJson() => <String, Object?>{
    VrSearchConstants.keyEntry: entry.toJson(),
    VrSearchConstants.keyRelevanceScore: relevanceScore,
    VrSearchConstants.keyDistanceMeters: distanceMeters,
    VrSearchConstants.keyHorizontalBearingRadians: horizontalBearingRadians,
    VrSearchConstants.keyIsDirectCoordinate: isDirectCoordinate,
  };

  factory VrSpatialSearchHit.fromJson(Map<String, Object?> json) {
    final rawEntry = json[VrSearchConstants.keyEntry];
    final entryMap = rawEntry is Map<String, Object?>
        ? rawEntry
        : (rawEntry is Map
              ? Map<String, Object?>.from(rawEntry)
              : const <String, Object?>{});
    final rawScore = json[VrSearchConstants.keyRelevanceScore];
    final rawDistance = json[VrSearchConstants.keyDistanceMeters];
    final rawBearing = json[VrSearchConstants.keyHorizontalBearingRadians];

    return VrSpatialSearchHit(
      entry: VrSpatialSearchEntry.fromJson(entryMap),
      relevanceScore: rawScore is num ? rawScore.toDouble() : 0.0,
      distanceMeters: rawDistance is num ? rawDistance.toDouble() : null,
      horizontalBearingRadians: rawBearing is num
          ? rawBearing.toDouble()
          : null,
      isDirectCoordinate:
          (json[VrSearchConstants.keyIsDirectCoordinate] as bool?) ?? false,
    );
  }
}
