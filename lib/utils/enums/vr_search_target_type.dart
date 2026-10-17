/// Target categories discoverable and routable inside the VRlizate metaverse.
enum VrSearchTargetType {
  /// 3D worlds hosted in `vrlizate_world`.
  world,

  /// Architectural zones or rooms inside `vrlizate_home` Mall
  /// (Atrium, Arcade Hall, App Gallery, World Portal Bay, Relaxation Sanctuary).
  homeZone,

  /// Spatial 3D mini-applications hosted in `vrlizate_apps`.
  miniApp,

  /// Retro cabinets or stereoscopic VR games in `vrlizate_games`.
  arcadeGame,

  /// Named 3D scene nodes or interactive anchors in the active `vrlizate_scene`.
  sceneNode,

  /// Direct 3D `[x, y, z]` coordinates in meters within the active world.
  spatialCoordinate,

  /// Geographic `lat, lon` coordinates or planetary POIs in `vrlizate_earth`.
  earthCoordinate,

  /// Shareable room/avatar/portal codes or `vrlizate://` deep links.
  portalCode,

  /// Natural language spatial command routed to `vrlizate_assistant`.
  assistantCommand,
}
