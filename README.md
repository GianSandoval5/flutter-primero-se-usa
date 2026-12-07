<!-- mobile-factory:hero -->
<div align="center">

# Primero se Usa

### Haz visible lo que ya tienes.

[![CI](https://github.com/GianSandoval5/flutter-primero-se-usa/actions/workflows/ci.yml/badge.svg)](https://github.com/GianSandoval5/flutter-primero-se-usa/actions/workflows/ci.yml)
[![Flutter](https://img.shields.io/badge/Flutter-stable-02569B?logo=flutter)](https://flutter.dev/)
[![MobileLab](https://img.shields.io/badge/MobileLab-1.1.0-177C72)](https://github.com/GianSandoval5/MobileLab)
[![License: MIT](https://img.shields.io/badge/License-MIT-E59635.svg)](LICENSE)

**[Problema](#problema) · [Funciones](#funcionalidades) · [Inicio](#instalación-desde-cero) · [MobileLab](#mobilelab-y-sqlite) · [Pruebas](#calidad-y-pruebas) · [Arquitectura](#arquitectura)**

</div>

Primero se Usa hace visible el inventario doméstico y ayuda a elegir qué alimentos aprovechar primero. La persona conserva la decisión final: la app ordena fechas orientativas, ubicación y momento de consumo, sin diagnosticar frescura ni seguridad alimentaria.

> Todos los registros incluidos son **sintéticos y demostrativos**. No hay cuentas, datos reales ni un backend cloud conectado.

## Problema

Los alimentos olvidados en la refrigeradora o despensa terminan fuera del plan cotidiano. La aplicación permite registrarlos, detectar afinidades explicables y crear un plan manual que puede iniciarse, marcarse alimento por alimento y cerrarse.

La idea se inspira en las recomendaciones de la EPA para revisar primero lo que ya existe en casa y planificar alrededor de esos productos. Las fechas son ingresadas por la persona y no sustituyen una evaluación de conservación.

## Funcionalidades

- Inicio adaptable con carga, error, estado vacío, reintento y actualización.
- Alta validada con ubicación, fecha orientativa, porciones, momento y notas.
- Afinidad transparente por ubicación, cercanía de fechas y momento de consumo.
- Composición manual de planes con al menos dos alimentos disponibles.
- Plan activo con confirmación individual y cierre condicionado.
- Resumen calculado de alimentos usados y planes completados.
- Semántica accesible, etiquetas, contraste y superficies táctiles amplias.

## Pantallas

La versión inicial incluye seis pantallas: inicio, inventario, registro, composición, plan activo y resumen. La pieza de lanzamiento de [`docs/media`](docs/media) representa fielmente estas funciones, pero no se presenta como captura de un emulador.

## Stack y requisitos

| Componente | Uso |
|---|---|
| Flutter estable / Dart 3 | Interfaz Android, iOS y web |
| `http` 1.x | CRUD HTTP ordinario |
| MobileLab 1.1.0 | Data API local persistente en SQLite |
| `flutter_test` | Dominio, DTO, adaptador, estado y widgets |

Necesitas Flutter estable compatible con Dart 3.6+, Android Studio o un dispositivo configurado, Python 3 y el ejecutable de MobileLab 1.1.0.

## Instalación desde cero

```bash
git clone https://github.com/GianSandoval5/flutter-primero-se-usa.git
cd flutter-primero-se-usa
flutter pub get
```

Descarga MobileLab 1.1.0 desde sus [Releases oficiales](https://github.com/GianSandoval5/MobileLab/releases/tag/v1.1.0), verifica el archivo contra `SHA256SUMS`, dale permisos de ejecución y colócalo en `PATH`.

```bash
mobilelab start --headless
```

En otra terminal, ejecuta la app. Android Emulator usa el valor predeterminado:

```bash
flutter run
```

Para otro entorno configura la URL en compilación:

```bash
flutter run --dart-define=MOBILELAB_URL=http://127.0.0.1:4566
```

## MobileLab y SQLite

[MobileLab](https://github.com/GianSandoval5/MobileLab) es un sandbox de desarrollo y CI. Su proceso local debe permanecer en ejecución; no es una URL alojada, no exige cuenta y sus SDK de eventos no son clientes de base de datos.

[`mobilelab/data.yaml`](mobilelab/data.yaml) declara exactamente dos recursos:

```text
GET / PUT / DELETE  /api/foods/:id
GET / PUT           /api/plans/:id
```

Las colecciones admiten además los métodos CRUD definidos por la Data API. La app usa GET para listar, PUT para crear o reemplazar por ID estable y DELETE para retirar alimentos.

| Plataforma | URL base |
|---|---|
| Android Emulator | `http://10.0.2.2:4566` |
| iOS Simulator | `http://127.0.0.1:4566` |
| Web/escritorio | `http://127.0.0.1:4566` |
| Dispositivo físico | `http://IP_DE_TU_EQUIPO:4566` |

El primer inicio crea `mobilelab/data.db`; los siguientes conservan sus documentos. Las semillas se aplican solo a recursos vacíos. Los archivos `*.db`, `*.db-*`, `*.state.json`, claves y datos reales están excluidos.

La integración real crea un entorno temporal y un puerto libre, escribe alimentos y plan mediante el adaptador Flutter, detiene MobileLab, lo reinicia, comprueba la persistencia y ejecuta DELETE:

```bash
python3 scripts/run_mobilelab_checks.py .
```

## Calidad y pruebas

```bash
dart format --output=none --set-exit-if-changed lib test tool
flutter analyze
flutter test --coverage
flutter build apk --debug
python3 scripts/verify_mobilelab.py
```

GitHub Actions repite formato, análisis, pruebas, cobertura, integración MobileLab y APK Android debug. El publicador añade las auditorías de dependencias/licencias y conserva los resultados exactos en `FACTORY_PROVENANCE.json`.

## Arquitectura

```text
lib/features/pantry/
├── domain/        # modelos, reglas y contrato del repositorio
├── data/          # DTO y adaptador HTTP inyectable
└── presentation/  # estado observable y seis pantallas
```

`PantryStore` depende de `PantryRepository`, mientras `MobileLabPantryRepository` recibe un `http.Client`. Esto permite probar dominio y presentación sin red y sustituir solamente el adaptador. Consulta la [guía de integración remota](docs/integracion-remota.md).

## Límites reales

- No reconoce productos, escanea códigos ni genera recetas con IA.
- No determina caducidad, frescura, inocuidad ni condiciones de almacenamiento.
- La prioridad es una ayuda explicable; la persona decide qué consumir.
- MobileLab es solo desarrollo/CI y debe ejecutarse localmente.
- El resumen no calcula dinero ahorrado ni desperdicio evitado.

## Sustituir el sandbox

Implementa `PantryRepository` con HTTPS, autenticación de corta duración, autorización por recurso, paginación, control de concurrencia, auditoría y observabilidad. Conserva DTOs separados e inyéctalo en `main.dart`. No incluyas secretos en `--dart-define` ni publiques una app real apuntando a MobileLab local.

## Hoja de ruta

- Reordenamiento accesible de alimentos dentro del plan.
- Categorías y filtros de almacenamiento.
- Recordatorios locales opcionales.
- Adaptador productivo de referencia con ETag.

## Autor y comunidad

Creado por **Gian Sandoval — Arquitecto Mobile**.

- GitHub: https://github.com/GianSandoval5
- LinkedIn: https://www.linkedin.com/in/giansandoval/
- Web: https://giansandoval.com

Si el proyecto te resulta útil, te invito amablemente a dejar una ⭐. Antes de contribuir revisa [`CONTRIBUTING.md`](CONTRIBUTING.md) y [`CODE_OF_CONDUCT.md`](CODE_OF_CONDUCT.md).

## Licencia y terceros

El código original se distribuye bajo [MIT](LICENSE). Flutter, Dart, `http`, MobileLab y las herramientas de prueba conservan sus licencias y marcas; consulta [`THIRD_PARTY_NOTICES.md`](THIRD_PARTY_NOTICES.md).



## Conecta con Gian Sandoval

Si este proyecto te sirve, deja una ⭐ en el repositorio para apoyar la serie de proyectos abiertos.

- GitHub: https://github.com/GianSandoval5
- LinkedIn: https://www.linkedin.com/in/giansandoval/
- Web: https://giansandoval.com

**Gian Sandoval — Arquitecto Mobile**
