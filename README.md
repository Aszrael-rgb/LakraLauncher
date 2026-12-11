<div align="center">

<img src="docs/images/banner.png" alt="Lakra Launcher. Tus juegos. Tus plataformas. Un solo launcher." width="100%">

# Lakra Launcher

**Un launcher. Tus juegos.**
Tu biblioteca de Steam, Epic, EA, GOG, Battle.net, Rockstar y juegos propios en un solo sitio, con implementación para mando.

![Flutter](https://img.shields.io/badge/Flutter-3.41-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-%E2%89%A53.11-0175C2?logo=dart&logoColor=white)
![Windows](https://img.shields.io/badge/Windows-10%20%7C%2011-0078D4?logo=windows&logoColor=white)
![Estado](https://img.shields.io/badge/estado-en%20desarollo-F28C28)
![Datos](https://img.shields.io/badge/datos-100%25%20locales-3FA34D)

</div>

---

> [!WARNING]
> **Antes de ejecutarlo, lee esto**
>
> - **Pide permisos de administrador (UAC)** cada vez que arranca. Todo lo que lances desde Lakra hereda esos permisos.
> - **Añade solo `.bat` y `.cmd` de confianza.** Se ejecutan con permisos de administrador.
> - **Se inicia con Windows siempre, oculto.** Crea la tarea `LakraLauncher (tu usuario)` en el Programador de tareas (o, si no puede, escribe en `HKCU\Software\Microsoft\Windows\CurrentVersion\Run`). Para desactivarlo, deshabilita esa tarea.
> - **Solo Windows 10 u 11 (64 bits).** No hay versión para Linux ni macOS.
> - Windows SmartScreen o tu antivirus pueden avisar porque el ejecutable no está firmado. Es normal en proyectos sin certificado.
> - Si Steam o Epic ya estaban abiertos sin permisos elevados, ciérralos antes de lanzar un juego desde Lakra.

## Índice

- [Qué es](#qué-es)
- [Cómo se ve](#cómo-se-ve)
- [Características](#características)
- [Controles](#controles)
- [De dónde salen tus juegos](#de-dónde-salen-tus-juegos)
- [La tienda de la esquina](#la-tienda-de-la-esquina)
- [Instalación](#instalación)
- [Desarrollo](#desarrollo)
- [Cómo está armado](#cómo-está-armado)
- [Privacidad y seguridad](#privacidad-y-seguridad)
- [Solución de problemas](#solución-de-problemas)
- [Aviso legal y uso responsable](#aviso-legal-y-uso-responsable)
- [Créditos](#créditos)

## Qué es

Lakra Launcher reúne los juegos instalados en tu PC y los muestra como **portadas a color sobre fondo casi negro**, con un panel para el juego enfocado y **una mascota que asoma por la esquina de la ventana**: el mono con Verde Nuclear, y otra distinta con cada color. Vive en segundo plano como un popup: sin botón en la barra de tareas, se abre con `Alt + Espacio` y se oculta al hacer clic fuera. Si conectas un mando, un gesto lo convierte en una pantalla de salón (**Big Picture**).

### Capturas reales

| Biblioteca | Big Picture |
| :---: | :---: |
| ![Biblioteca](docs/images/screenshots/biblioteca.png) | ![Big Picture](docs/images/screenshots/bigpicture.png) |

## Características

| | |
| --- | --- |
| 🧱 **Cuadrícula de portadas** | Cada juego es una portada a color con su nombre debajo. Las que no están enfocadas se apagan un poco; la enfocada sube y la imagen se acerca suavemente. |
| 🔦 **Panel de foco** | El juego enfocado ocupa todo el panel derecho con su título, géneros, tiempo jugado, descripción y los botones **JUGAR**, favorito y **FICHA**. |
| 📺 **Big Picture** | Galería a pantalla completa pensada para mando o TV. Se activa con **Start + Back** durante 1 segundo o desde el botón de la cabecera. |
| 🎮 **Navegación con mando** | Moverse, abrir, buscar con teclado en pantalla y cambiar de pestaña sin tocar el ratón. |
| 🔎 **Búsqueda difusa** | Escribe `strdew` y encuentra *Stardew Valley*. Filtra también por género. |
| ⭐ **Favoritos y géneros** | Marca favoritos y filtra la biblioteca por etiquetas. |
| 🖼️ **Portadas siempre completas** | La portada se centra en el marco; si no tiene proporción de póster se muestra entera sobre una copia desenfocada en lugar de recortarse. |
| 🛒 **La tienda de la esquina** | Catálogos de Steam, GOG, SteamRip, SteamUnlocked y PiviGames. Solo fichas y portadas. |
| 🐒 **Mascotas y colores** | Siete colores, cada uno con su mascota: Verde Nuclear (el mono), 8M, Rojo Puton, Pastas Sonrientes, Peppa, Doritos Blue y Polvito Magico. El color marca botones, bordes y selección. |
| 🎬 **Intro del mono** | Al abrir Lakra se ve la intro del mono. Se salta con `Esc`. |
| ✨ **Animaciones** | La luz parpadea al encenderse, las portadas suben escalonadas, la imagen enfocada se acerca con paralaje, el subrayado se pinta, los textos del panel suben desde una máscara, una cinta de texto recorre el pie y las pestañas y el modo Big Picture entran con transición. Hay opción de **reducir animaciones**. |
| 🪟 **Popup en segundo plano** | Sin botones de ventana ni icono en la barra de tareas. Arranca oculto con Windows y vive en el icono junto al reloj. |

## Controles

| Acción | Teclado y ratón | Mando |
| --- | --- | --- |
| Mostrar u ocultar | `Alt + Espacio` · `Alt + Mayús + Espacio` · icono junto al reloj | `LB + RB` |
| Ocultar · salir | `Esc`, `Alt + F4` o clic fuera · menú del icono → *Salir* | — |
| Volver atrás | Botón **VOLVER** | `B` |
| Moverse entre juegos | Pasar el cursor sobre el cartel | Cruceta o stick izquierdo |
| Abrir la ficha / jugar | Clic en el cartel abre la ficha · botón **JUGAR** · `Enter` en la búsqueda lanza el primer resultado | `A` abre la ficha; `A` de nuevo lanza el juego |
| Búsqueda con teclado en pantalla | Botón del teclado en la barra | `X` |
| Cambiar de pestaña | Clic en la pestaña | `LB` / `RB` |
| Entrar o salir de Big Picture | Botón de la tele en la cabecera | `Start + Back` (1 s) |
| En Big Picture: saltar 5 juegos | — | `LB` / `RB` |
| En Big Picture: moverse | `←` / `→` · `Enter` jugar · `Esc` salir | Cruceta · `A` jugar · `B` salir |
| En Big Picture: favoritos / biblioteca | `↑` / `↓` | `↑` / `↓` |

> [!NOTE]
> Si Gemini u otra aplicación ya usa `Alt + Espacio`, usa `Alt + Mayús + Espacio`.

## De dónde salen tus juegos

El escaneo es asíncrono y se salta carpetas o archivos que no se puedan leer.

| Origen | Cómo se detecta | Cómo se lanza |
| --- | --- | --- |
| **Steam** | `appmanifest_*.acf` en las bibliotecas por defecto y en las de `libraryfolders.vdf` | Protocolo `steam://rungameid/<id>` |
| **Epic Games** | Manifiestos `.item` en `%PROGRAMDATA%\Epic\EpicGamesLauncher\Data\Manifests` | Protocolo de Epic |
| **EA app, GOG, Battle.net, Rockstar** | Claves de registro de cada plataforma | Ejecutable directo |
| **Carpeta Custom** | `.exe`, `.lnk`, `.url`, `.bat`, `.cmd` en `%USERPROFILE%\LakraLauncher\Custom` (cámbiala con la variable `LAKRA_CUSTOM_DIR`) | Ejecutable o shell de Windows |
| **Juegos manuales** | Botón `+` de la cabecera, desde cualquier carpeta | Ejecutable o shell de Windows |
| **Emuladores** | Eliges el emulador y la ROM | Emulador con la ROM como argumento |

Las portadas y los nombres oficiales se buscan automáticamente en la tienda pública de Steam (idioma español, región ES). **No necesitas cuenta ni claves.** Si Steam no responde, tu biblioteca local sigue funcionando y se conservan las portadas personalizadas.

> Quitar un juego manual solo lo saca de la biblioteca. **No borra ningún archivo.**

## La tienda de la esquina

Un catálogo de **solo metadatos**: título, portada y un enlace a la ficha del juego en la tienda de preferencia que hayas elegido.

- **Steam**: más vendidos, ofertas, novedades y búsqueda.
- **GOG**, **SteamRip**, **SteamUnlocked** y **PiviGames**: catálogos servidos por el backend local (`backend/`), con búsqueda y portadas.

## Instalación

### Para usar el programa

1. Descarga `LakraLauncher-Setup-x64.exe` desde [Releases](https://github.com/Aszrael-rgb/LakraLauncher/releases).
2. Ejecuta el instalador y sigue los pasos. La instalación es por usuario y no requiere permisos de administrador.
3. LakraLauncher comprueba las releases estables al iniciar y ofrece descargar e instalar las nuevas versiones. También verifica el SHA-256 del instalador antes de ejecutarlo.

Las releases se generan automáticamente al publicar una etiqueta de versión `vX.Y.Z` en GitHub. Por ejemplo, `v1.0.1` compila y publica el instalador para Windows x64.

## Desarrollo

**Requisitos:** Windows 10/11, [Flutter](https://docs.flutter.dev/get-started/install/windows) estable con soporte de escritorio, Dart 3.11 o superior y Visual Studio con la carga de trabajo *Desarrollo para el escritorio con C++*.

```powershell
git clone https://github.com/Aszrael-rgb/LakraLauncher.git
cd LakraLauncher
flutter pub get
flutter run -d windows
```

Comprobar y empaquetar:

```powershell
flutter analyze
flutter test
flutter build windows --release
```

Para crear una release instalable, publica una etiqueta semántica (`v1.0.1`). El workflow de GitHub Actions compila Flutter y el backend local, crea el instalador y adjunta el checksum a la release.

El ejecutable queda en `build\windows\x64\runner\Release\`.

> [!TIP]
> La app pide administrador, así que `flutter run` puede no arrancarla desde una terminal normal. Ejecuta la terminal como administrador o abre el `.exe` generado.

## Cómo está armado

<img src="docs/images/architecture.svg" alt="Arquitectura: app Flutter, runner nativo en C++, tiendas locales y catálogos web" width="100%">

> **¿Quieres cambiar algo?** La [guía de cambios](docs/GUIA.md) dice en qué archivo está cada color, texto y función.

```text
lib/
├── main.dart            Arranque
├── app/                 Ventana, bandeja, atajos globales y MaterialApp
├── config/              Nombre, tamaño de ventana y atajos
├── theme/               Todos los colores, fuentes, sombras y duraciones
├── shared/              Botones, etiquetas, animaciones y mando
└── features/            home · library · game_detail · big_picture · store · settings · updates
windows/runner/          Runner C++: sondeo XInput y ventana
backend/                 Servicio local de catálogos (FastAPI + SQLite) y su empaquetado
installer/ · tool/       Instalador y versión portable
website/                 Web del proyecto
test/                    Pruebas, con la misma estructura que lib/
docs/                    Guía de cambios, banner y diagramas
```

**Detalles técnicos que importan**

- El mando se lee con **XInput** desde el runner nativo, incluso con la ventana oculta, y se envía a Flutter por un `MethodChannel`.
- La navegación entre carteles es **espacial**: como tienen tamaños distintos, se elige el vecino más cercano según su posición real en pantalla.
- La biblioteca se actualiza con **Riverpod**; los filtros y la búsqueda son proveedores derivados.
- Hay un servicio **FastAPI** local en `backend/` (solo `127.0.0.1`, con token y validación HTTPS). La app lo arranca sola para los catálogos locales de la tienda. Consulta [`backend/README.md`](backend/README.md).

## Privacidad y seguridad

- **Tus datos se quedan en tu PC.** Ajustes, favoritos y juegos manuales se guardan localmente.
- **Conexiones de red:** solo a los catálogos de la tienda (Steam, GOG, SteamRip, SteamUnlocked y PiviGames) para nombres y portadas. No hay telemetría ni cuentas.
- **Persistencia en el sistema:** solo la clave `Run` del usuario actual para el inicio automático.
- **Elevación:** el manifiesto exige administrador. Es una decisión de diseño para que los juegos y emuladores no pidan permisos por separado. Ten en cuenta que **todo lo que lances hereda ese nivel**.

## Solución de problemas

| Problema | Qué hacer |
| --- | --- |
| No pasa nada al pulsar `Alt + Espacio` | Otra aplicación lo usa. Prueba `Alt + Mayús + Espacio` o el icono de la bandeja. |
| Al iniciar sesión no veo nada | Es normal: arranca oculto. Pulsa `Alt + Espacio` o abre el icono junto al reloj (puede estar en los iconos ocultos). |
| Falta un juego | Los de EA, GOG, Battle.net y Rockstar dependen del registro. Añádelo con el botón `+`. |
| Una portada sale mal | Usa el lápiz del cartel para elegir otra imagen o buscarla en Steam. |
| La tienda dice “TimeoutException” | Revisa tu conexión o el cortafuegos; la tienda necesita llegar a Steam. |
| Steam o Epic no abren el juego | Ciérralos si estaban abiertos sin permisos elevados y vuelve a lanzar. |
| La app no abre tras mover la carpeta | Desactiva y reactiva *Iniciar con Windows* para actualizar la ruta en el registro. |
| SmartScreen bloquea el ejecutable | El programa no está firmado. Elige *Más información → Ejecutar de todas formas* solo si confías en el origen. |

## Aviso legal y uso responsable

- **Lakra Launcher no se responsabiliza del uso malintencionado o fraudulento de este programa** Solo lanza los juegos que ya tienes instalados y muestra información pública.
- Este programa no incita la pírateria de juegos, respeta las licencias y los términos de cada plataforma.
- Steam, Epic Games, EA, GOG, Battle.net, Rockstar Games y los demás nombres son **marcas de sus propietarios**. Este proyecto **no está afiliado ni respaldado** por ninguno.
- Las portadas se cargan desde fuentes públicas o desde tus propias imágenes; pertenecen a sus autores.

## Créditos

- [Flutter](https://flutter.dev) · [Riverpod](https://riverpod.dev) · [window_manager](https://pub.dev/packages/window_manager) · [hotkey_manager](https://pub.dev/packages/hotkey_manager) · [tray_manager](https://pub.dev/packages/tray_manager)
- Fuente UnifrakturCook (SIL Open Font License) en el nombre del launcher y en la web, con su licencia en `assets/fonts/` y `website/assets/`.

**Licencia:** propietaria, solo visualización. Consulta el archivo [LICENSE](LICENSE) para los términos completos y el aviso legal de la web.

<div align="center">

Hecho con ladrillo, paciencia y mucho café ☕

</div>
