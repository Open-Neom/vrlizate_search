import 'package:sint/sint.dart';
import 'package:vrlizate_commons/vrlizate_commons.dart';

/// Translation and catalog copy constants for `vrlizate_search`.
abstract final class VrSearchTranslationConstants {
  // Home Mall Zones (`vrlizate_home`)
  static const String zoneCentralAtriumTitle = 'Atrium Central';
  static const String zoneCentralAtriumSubtitle =
      'Plaza principal de bienvenida y punto de aparición en VRlizate Home.';
  static const List<String> zoneCentralAtriumKeywords = <String>[
    'atrium',
    'atrio',
    'central',
    'lobby',
    'home',
    'inicio',
    'spawn',
    'plaza',
    'centro',
  ];

  static const String zoneArcadeHallTitle = 'Arcade Hall';
  static const String zoneArcadeHallSubtitle =
      'Salón de máquinas recreativas retro y experiencias competitivas VR.';
  static const List<String> zoneArcadeHallKeywords = <String>[
    'arcade',
    'hall',
    'games',
    'juegos',
    'recreativas',
    'retro',
    'consolas',
    'jugar',
  ];

  static const String zoneAppGalleryTitle = 'App Gallery';
  static const String zoneAppGallerySubtitle =
      'Galería espacial de mini-apps 3D, productividad y herramientas creativas.';
  static const List<String> zoneAppGalleryKeywords = <String>[
    'app',
    'apps',
    'gallery',
    'galeria',
    'aplicaciones',
    'tools',
    'herramientas',
    'productividad',
  ];

  static const String zoneWorldPortalBayTitle = 'World Portal Bay';
  static const String zoneWorldPortalBaySubtitle =
      'Bahía de portales interdimensionales hacia mundos 3D y Tierra.';
  static const List<String> zoneWorldPortalBayKeywords = <String>[
    'portal',
    'portales',
    'bay',
    'bahia',
    'worlds',
    'mundos',
    'teletransporte',
    'viajar',
  ];

  static const String zoneRelaxationSanctuaryTitle = 'Relaxation Sanctuary';
  static const String zoneRelaxationSanctuarySubtitle =
      'Santuario de meditación, cámara de frecuencias y descanso sensorial.';
  static const List<String> zoneRelaxationSanctuaryKeywords = <String>[
    'relaxation',
    'sanctuary',
    'santuario',
    'relax',
    'meditacion',
    'zen',
    'calma',
    'frecuencias',
  ];

  // Built-in Worlds (`vrlizate_world`)
  static const String worldCyberMallTitle = 'Cyber Neom Mall';
  static const String worldCyberMallSubtitle =
      'Metaverso arquitectónico iluminado con neón y pasillos holográficos.';
  static const List<String> worldCyberMallKeywords = <String>[
    'cyber',
    'mall',
    'neom',
    'neon',
    'metaverse',
    'metaverso',
    'ciudad',
    'world',
    'mundo',
  ];

  static const String worldZenSanctuaryTitle = 'Zen Bioluminescent Sanctuary';
  static const String worldZenSanctuarySubtitle =
      'Mundo natural contemplativo con flora bioluminiscente y audio espacial.';
  static const List<String> worldZenSanctuaryKeywords = <String>[
    'zen',
    'bioluminescent',
    'sanctuary',
    'naturaleza',
    'bosque',
    'meditacion',
    'world',
    'mundo',
  ];

  static const String worldEarthGlobeTitle = 'VRlizate Earth Globe';
  static const String worldEarthGlobeSubtitle =
      'Explorador planetario interactivo 3D con coordenadas geográficas reales.';
  static const List<String> worldEarthGlobeKeywords = <String>[
    'earth',
    'tierra',
    'globe',
    'globo',
    'planeta',
    'mapa',
    'geografia',
    'world',
  ];

  // Built-in Mini-Apps (`vrlizate_apps`)
  static const String appWordsphereStudioTitle = 'Wordsphere 3D Studio';
  static const String appWordsphereStudioSubtitle =
      'Teclado esférico 3D de trazado continuo por mirada y láser en VR.';
  static const List<String> appWordsphereStudioKeywords = <String>[
    'wordsphere',
    'teclado',
    'keyboard',
    'swipe',
    'escritura',
    'texto',
    'esfera',
    'studio',
  ];

  static const String appSpatialNotesTitle = 'Spatial Holo Notes';
  static const String appSpatialNotesSubtitle =
      'Pizarras y notas holográficas ancladas en el espacio tridimensional.';
  static const List<String> appSpatialNotesKeywords = <String>[
    'notes',
    'notas',
    'holo',
    'pizarra',
    'apuntes',
    'spatial',
    'espacial',
  ];

  static const String appAudioFrequencyChamberTitle = 'Audio Frequency Chamber';
  static const String appAudioFrequencyChamberSubtitle =
      'Generador binaural y cámara resonante 3D para armonización acústica.';
  static const List<String> appAudioFrequencyChamberKeywords = <String>[
    'audio',
    'frequency',
    'frecuencia',
    'chamber',
    'camara',
    'binaural',
    'sonido',
    'musica',
  ];

  // Built-in Games (`vrlizate_games`)
  static const String gameNeonRhythmTitle = 'Neon Rhythm Arena';
  static const String gameNeonRhythmSubtitle =
      'Juego rítmico espacial de precisión con objetivos luminosos en 3D.';
  static const List<String> gameNeonRhythmKeywords = <String>[
    'neon',
    'rhythm',
    'ritmo',
    'arena',
    'musica',
    'beat',
    'game',
    'juego',
  ];

  static const String gameRetroAsteroidsTitle = 'Retro Vector Asteroids';
  static const String gameRetroAsteroidsSubtitle =
      'Cabina arcade clásica de combate espacial vectorial en 360 grados.';
  static const List<String> gameRetroAsteroidsKeywords = <String>[
    'retro',
    'asteroids',
    'asteroides',
    'vector',
    'arcade',
    'nave',
    'espacio',
    'juego',
  ];

  static const String gameVoxelDefenderTitle = 'Voxel Citadel Defender';
  static const String gameVoxelDefenderSubtitle =
      'Defensa estratégica de ciudadela voxel con perspectiva estereoscópica.';
  static const List<String> gameVoxelDefenderKeywords = <String>[
    'voxel',
    'citadel',
    'defender',
    'defensa',
    'estrategia',
    'torres',
    'game',
    'juego',
  ];

  // Built-in Earth POIs (`vrlizate_earth`)
  static const String earthPoiTeotihuacanTitle = 'Teotihuacán, México';
  static const String earthPoiTeotihuacanSubtitle =
      'Zona arqueológica mesoamericana y Pirámide del Sol en VRlizate Earth.';
  static const List<String> earthPoiTeotihuacanKeywords = <String>[
    'teotihuacan',
    'mexico',
    'piramide',
    'sol',
    'luna',
    'arqueologia',
    'earth',
    'tierra',
  ];

  static const String earthPoiChichenItzaTitle = 'Chichén Itzá, México';
  static const String earthPoiChichenItzaSubtitle =
      'Templo de Kukulcán y observatorio maya en VRlizate Earth.';
  static const List<String> earthPoiChichenItzaKeywords = <String>[
    'chichen',
    'itza',
    'kukulcan',
    'maya',
    'yucatan',
    'mexico',
    'earth',
    'tierra',
  ];

  // Synthetic Entry Labels
  static const String directSpatialCoordinateTitlePrefix = 'Coordenada 3D';
  static const String directSpatialCoordinateSubtitle =
      'Teletransporte directo a posición espacial (x, y, z) en metros.';
  static const String directEarthCoordinateTitlePrefix = 'Coordenada Terrestre';
  static const String directEarthCoordinateSubtitle =
      'Vuelo planetario directo a latitud y longitud en VRlizate Earth.';
  static const String directPortalCodeTitlePrefix = 'Portal / Código';
  static const String directPortalCodeSubtitle =
      'Enlace profundo o código compartido de sala, portal o avatar.';
  static const String directSceneNodeTitlePrefix = 'Nodo Escénico';
  static const String directSceneNodeSubtitle =
      'Ancla o nodo tridimensional dentro de la escena activa.';
  static const String directAssistantCommandTitlePrefix = 'Comando Neomage';
  static const String directAssistantCommandSubtitle =
      'Instrucción espacial en lenguaje natural para el asistente VR.';

  static const Map<String, String> esTranslations = <String, String>{
    zoneCentralAtriumTitle: zoneCentralAtriumTitle,
    directSpatialCoordinateTitlePrefix: directSpatialCoordinateTitlePrefix,
    directSpatialCoordinateSubtitle: directSpatialCoordinateSubtitle,
    directEarthCoordinateTitlePrefix: directEarthCoordinateTitlePrefix,
    directEarthCoordinateSubtitle: directEarthCoordinateSubtitle,
    directPortalCodeTitlePrefix: directPortalCodeTitlePrefix,
    directPortalCodeSubtitle: directPortalCodeSubtitle,
    directSceneNodeTitlePrefix: directSceneNodeTitlePrefix,
    directSceneNodeSubtitle: directSceneNodeSubtitle,
    directAssistantCommandTitlePrefix: directAssistantCommandTitlePrefix,
    directAssistantCommandSubtitle: directAssistantCommandSubtitle,
  };

  static const Map<String, String> enTranslations = <String, String>{
    zoneCentralAtriumTitle: 'Central Atrium',
    directSpatialCoordinateTitlePrefix: '3D Coordinate',
    directSpatialCoordinateSubtitle:
        'Direct teleport to spatial position (x, y, z) in meters.',
    directEarthCoordinateTitlePrefix: 'Earth Coordinate',
    directEarthCoordinateSubtitle:
        'Direct planetary flight to latitude and longitude in VRlizate Earth.',
    directPortalCodeTitlePrefix: 'Portal / Code',
    directPortalCodeSubtitle:
        'Deep link or shared room, portal, or avatar code.',
    directSceneNodeTitlePrefix: 'Scene Node',
    directSceneNodeSubtitle: '3D anchor or node inside the active scene.',
    directAssistantCommandTitlePrefix: 'Neomage Command',
    directAssistantCommandSubtitle:
        'Natural-language spatial instruction for the VR assistant.',
  };

  static void registerTranslations() {
    VrTranslationRegistry.registerModule(
      moduleId: 'vrlizate_search',
      es: esTranslations,
      en: enTranslations,
    );
  }

  static String localized(String key) {
    registerTranslations();
    return key.tr;
  }
}
