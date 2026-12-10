import 'package:vrlizate_search/vrlizate_search.dart';

/// Minimal example parsing a 3D spatial coordinate query with
/// `vrlizate_search`.
void main() {
  const parser = VrSpatialCoordinateParser();
  final target = parser.tryParseVector3('x:12.5 y:1.6 z:-8.0');
  assert(target != null && target.x == 12.5 && target.z == -8.0);
}
