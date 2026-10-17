/// Sorting strategies for spatial search results in VRlizate.
enum VrSearchSortMode {
  /// Highest combined text + proximity relevance score first.
  relevance,

  /// Nearest 3D Euclidean distance from the viewer's current position first.
  nearestInSpace,

  /// Grouped by [VrSearchTargetType] declaration order, then relevance.
  targetType,
}
