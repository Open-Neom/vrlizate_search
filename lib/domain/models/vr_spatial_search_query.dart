import 'package:vector_math/vector_math.dart';

import '../../utils/constants/vr_search_constants.dart';
import '../../utils/enums/vr_search_sort_mode.dart';
import '../../utils/enums/vr_search_target_type.dart';

/// Represents a spatial search query originated from Wordsphere or VR HUD.
class VrSpatialSearchQuery {
  VrSpatialSearchQuery({
    required this.rawText,
    Vector3? viewerPosition,
    Vector3? viewerForward,
    Set<VrSearchTargetType> allowedTypes = const <VrSearchTargetType>{},
    this.sortMode = VrSearchSortMode.relevance,
    this.maxResults = VrSearchConstants.defaultMaxResults,
  }) : _viewerPosition =
           viewerPosition?.clone() ??
           Vector3(
             VrSearchConstants.originCoordinate,
             VrSearchConstants.defaultEyeHeightMeters,
             VrSearchConstants.originCoordinate,
           ),
       _viewerForward =
           viewerForward?.clone() ??
           Vector3(
             VrSearchConstants.defaultForwardX,
             VrSearchConstants.defaultForwardY,
             VrSearchConstants.defaultForwardZ,
           ),
       allowedTypes = Set<VrSearchTargetType>.unmodifiable(allowedTypes);

  final String rawText;
  final Vector3 _viewerPosition;
  final Vector3 _viewerForward;
  final Set<VrSearchTargetType> allowedTypes;
  final VrSearchSortMode sortMode;
  final int maxResults;

  /// Viewer's 3D head/rig position in meters.
  Vector3 get viewerPosition => _viewerPosition.clone();

  /// Viewer's 3D forward gaze direction vector.
  Vector3 get viewerForward => _viewerForward.clone();

  /// Returns `true` when [type] is permitted by [allowedTypes]
  /// (an empty [allowedTypes] set permits all target types).
  bool allowsType(VrSearchTargetType type) =>
      allowedTypes.isEmpty || allowedTypes.contains(type);

  Map<String, Object?> toJson() => <String, Object?>{
    VrSearchConstants.keyRawText: rawText,
    VrSearchConstants.keyViewerPosition: <double>[
      _viewerPosition.x,
      _viewerPosition.y,
      _viewerPosition.z,
    ],
    VrSearchConstants.keyViewerForward: <double>[
      _viewerForward.x,
      _viewerForward.y,
      _viewerForward.z,
    ],
    VrSearchConstants.keyAllowedTypes: allowedTypes
        .map((type) => type.name)
        .toList(),
    VrSearchConstants.keySortMode: sortMode.name,
    VrSearchConstants.keyMaxResults: maxResults,
  };

  factory VrSpatialSearchQuery.fromJson(Map<String, Object?> json) {
    Vector3? parseVector(Object? raw) {
      if (raw is List &&
          raw.length >= VrSearchConstants.coordinateComponentCount) {
        final x = raw[0];
        final y = raw[1];
        final z = raw[2];
        if (x is num && y is num && z is num) {
          return Vector3(x.toDouble(), y.toDouble(), z.toDouble());
        }
      }
      return null;
    }

    final rawAllowed = json[VrSearchConstants.keyAllowedTypes];
    final parsedAllowed = <VrSearchTargetType>{};
    if (rawAllowed is List) {
      for (final item in rawAllowed) {
        for (final value in VrSearchTargetType.values) {
          if (value.name == item) {
            parsedAllowed.add(value);
          }
        }
      }
    }

    final rawSort = json[VrSearchConstants.keySortMode];
    final parsedSort = VrSearchSortMode.values.firstWhere(
      (mode) => mode.name == rawSort,
      orElse: () => VrSearchSortMode.relevance,
    );

    final rawMax = json[VrSearchConstants.keyMaxResults];

    return VrSpatialSearchQuery(
      rawText: (json[VrSearchConstants.keyRawText] as String?) ?? '',
      viewerPosition: parseVector(json[VrSearchConstants.keyViewerPosition]),
      viewerForward: parseVector(json[VrSearchConstants.keyViewerForward]),
      allowedTypes: parsedAllowed,
      sortMode: parsedSort,
      maxResults: rawMax is num
          ? rawMax.toInt()
          : VrSearchConstants.defaultMaxResults,
    );
  }
}
