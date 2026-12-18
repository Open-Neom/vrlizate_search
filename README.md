# vrlizate_search

![Arquitectura de vrlizate_search](doc/overview.png)

Motor de búsqueda espacial 3D y navegación de metaverso para el **VRlizate SDK** (`v1.0.0`): índice multi-dominio, parser de coordenadas 3D/GPS y *deep links* `vrlizate://`, ranking por distancia real, cálculo de rumbo horizontal para guías HUD y resolvedor de intenciones desde el teclado radial **Wordsphere**.

> Versión actual: **1.0.0**. Consulta [CHANGELOG.md](CHANGELOG.md). Cero dependencias de backend o Firestore: funciona 100 % local y en tiempo real dentro del visor.

---

## ¿Qué resuelve y cuándo usarlo?

- **Un solo buscador para todo tu universo VR (`VrSearchTargetType`):** encuentra mundos (`world`), zonas del lobby (`homeZone`), mini-apps (`miniApp`), juegos arcade (`arcadeGame`), nodos 3D activos (`sceneNode`), coordenadas métricas `[x, y, z]`, coordenadas GPS `lat, lon`, códigos de portal (`PORTAL-...`) y comandos de voz para el asistente IA.
- **Brújula y proximidad real (`VrSpatialSearchHit`):** devuelve distancia euclidiana (`distanceMeters`) y ángulo horizontal con signo (`horizontalBearingRadians` en `[-π, +π]`) respecto a la mirada del usuario para dibujar flechas direccionales en el HUD.
- **De Wordsphere a acción inmediata (`resolveIntent`):** convierte palabras trazadas en el teclado radial directamente en un `VrMetaverseRouteIntent` listo para teletransportar, cambiar de sala o invocar IA.

---

## Instalación

```yaml
dependencies:
  vrlizate_search: ^1.0.0
  vector_math: ^2.1.4
```

---

## Ejemplos de implementación

Consulta los 3 escenarios verificables en [example/vrlizate_search_example.dart](example/vrlizate_search_example.dart).

### 1. Parsear coordenadas 3D, GPS y enlaces `vrlizate://`

```dart
import 'package:vrlizate_search/vrlizate_search.dart';

const parser = VrSpatialCoordinateParser();
final pos3d = parser.tryParseVector3('x:12.5 y:1.6 z:-8.0');
final gps = parser.tryParseLatLon('20.6767, -103.3475');
final intent = parser.tryParseIntent(
  'vrlizate://world/world_zen_sanctuary?x=4&y=0&z=-18',
);
```

### 2. Registrar nodos 3D dinámicos y buscar por cercanía y rumbo

```dart
import 'package:vector_math/vector_math.dart';

final engine = VrSpatialSearchEngine(includeBuiltInCatalog: false)
  ..registerSceneNode(
    id: 'portal_arcade',
    title: 'Portal Arcade',
    position: Vector3(4.0, 1.6, -3.0),
    keywords: const ['portal', 'juegos'],
  );

final hits = engine.search(
  VrSpatialSearchQuery(
    rawText: 'portal',
    viewerPosition: Vector3(0.0, 1.6, 0.0),
    viewerForward: Vector3(0.0, 0.0, -1.0),
    sortMode: VrSearchSortMode.nearestInSpace,
  ),
);
// hits.first.distanceMeters y hits.first.horizontalBearingRadians
```

### 3. Resolver intenciones de navegación desde Wordsphere

```dart
final engine = VrSpatialSearchEngine();
final teleport = engine.resolveIntent('12, 1.6, -8');   // spatialCoordinate
final app = engine.resolveIntent('wordsphere');          // miniApp
final poi = engine.resolveIntent('teotihuacan');         // earthCoordinate
```

---

## API principal

| Clase | Responsabilidad |
| --- | --- |
| `VrSpatialSearchEngine` | Índice en memoria, ranking híbrido (texto + proximidad), `computeHorizontalBearingRadians` y `resolveIntent`. |
| `VrSpatialCoordinateParser` | Detecta `[x, y, z]`, `lat, lon`, `#PORTAL-...` y enlaces `vrlizate://`. |
| `VrSpatialSearchEntry` & `VrSpatialSearchHit` | Entrada indexada y resultado enriquecido con distancia y rumbo horizontal. |
| `VrSpatialSearchQuery` & `VrSearchSortMode` | Consulta tipada con filtro de dominio y orden (`relevance`, `nearestInSpace`). |
| `VrMetaverseRouteIntent` | Intención estructurada de destino, teletransporte o comando del asistente. |

---

## Verificación

```sh
flutter analyze
flutter test
```

## Licencia

Apache License 2.0 — consulta [LICENSE](LICENSE).
