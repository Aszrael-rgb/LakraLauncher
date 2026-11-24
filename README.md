<div align="center">

<img src="docs/images/banner.svg" alt="Lakra Launcher" width="100%">

# Lakra Launcher

**Un launcher de juegos para Windows con alma de muro de calle.**
Tu biblioteca de Steam, Epic, EA, GOG, Battle.net, Rockstar y juegos propios en un solo sitio, con modo Big Picture para mando.

![Flutter](https://img.shields.io/badge/Flutter-3.41-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-%E2%89%A53.11-0175C2?logo=dart&logoColor=white)
![Windows](https://img.shields.io/badge/Windows-10%20%7C%2011-0078D4?logo=windows&logoColor=white)
![Estado](https://img.shields.io/badge/estado-proyecto%20escolar-F28C28)
![Datos](https://img.shields.io/badge/datos-100%25%20locales-3FA34D)

</div>

---

> [!WARNING]
> **Antes de ejecutarlo, lee esto**
>
> - **Pide permisos de administrador (UAC)** cada vez que arranca. Todo lo que lances desde Lakra hereda esos permisos.
> - **Añade solo `.bat` y `.cmd` de confianza.** Se ejecutan con permisos de administrador.
> - **Se inicia con Windows de forma predeterminada.** Escribe en `HKCU\Software\Microsoft\Windows\CurrentVersion\Run`. Puedes desactivarlo en *Configuración*.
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

Lakra Launcher reúne los juegos instalados en tu PC y los muestra como **carteles pegados en una pared de ladrillo**, con un panel tipo persiana de garaje para el juego enfocado. Funciona como cualquier programa de Windows: ventana con minimizar, maximizar y cerrar, botón en la barra de tareas y acceso directo en el escritorio. Si conectas un mando, un gesto lo convierte en una pantalla de salón (**Big Picture**).

Es un proyecto escolar de Desarrollo de Aplicaciones y Ciberseguridad, hecho con **Flutter** y un runner nativo en C++ para el mando y las ventanas de Windows.

## Cómo se ve

Estos esquemas muestran cómo se organiza la interfaz.

### Pantalla principal

<img src="docs/images/layout.svg" alt="Distribución de la pantalla principal: cabecera, muro de carteles, persiana y pie con los botones del mando" width="100%">

### Modo Big Picture

<img src="docs/images/bigpicture.svg" alt="Modo Big Picture: carrusel de carteles con el juego enfocado en el centro" width="100%">

<!--
CAPTURAS REALES (pendiente): guarda las imágenes en docs/images/screenshots/
y descomenta este bloque.

| Biblioteca | Ficha del juego |
| :---: | :---: |
| ![Biblioteca](docs/images/screenshots/biblioteca.png) | ![Ficha](docs/images/screenshots/ficha.png) |
| **Big Picture** | **La tienda de la esquina** |
| ![Big Picture](docs/images/screenshots/bigpicture.png) | ![Tienda](docs/images/screenshots/tienda.png) |
-->

## Características

| | |
| --- | --- |
| 🧱 **Muro de carteles** | Cada juego es un cartel de papel con cinta y su propia inclinación. Los que no tienes enfocados se ven en gris; al pasar el cursor se enderezan y se colorean. |
| 🚪 **Persiana destacada** | El juego enfocado aparece en grande con su título en stencil, la plataforma, la descripción y los botones **JUGAR**, favorito y **FICHA**. |
| 📺 **Big Picture** | Galería a pantalla completa pensada para mando o TV. Se activa con **Start + Back** durante 1 segundo o desde el botón de la cabecera. |
| 🎮 **Navegación con mando** | Moverse, abrir, buscar con teclado en pantalla y cambiar de pestaña sin tocar el ratón. |
| 🔎 **Búsqueda difusa** | Escribe `strdew` y encuentra *Stardew Valley*. Filtra también por género. |
| ⭐ **Favoritos y géneros** | Marca favoritos y filtra la biblioteca por etiquetas. |
| 🖼️ **Portadas siempre completas** | La portada se centra en el marco; si no tiene proporción de póster se muestra entera sobre una copia desenfocada en lugar de recortarse. |
| 🛒 **La tienda de la esquina** | Catálogo público de Steam o un feed JSON propio. Solo fichas y portadas. |
| 🧱 **Pared con relieve** | Ladrillos con luz y sombra propias, juntas hundidas, grietas, desconchones, humedad y restos de carteles, iluminados por un foco. |
| ✨ **Animaciones** | La luz parpadea al encenderse, los carteles se “pegan” con rebote y se inclinan en 3D hacia el cursor, el marcador se dibuja al seleccionar, la persiana sube con sus piezas escalonadas y las pestañas y el modo Big Picture entran con transición. Hay opción de **reducir animaciones**. |
| 🪟 **Ventana normal** | Minimizar, maximizar y cerrar arriba a la derecha, botón en la barra de tareas y acceso directo desde Ajustes. `Alt + Espacio` la trae al frente. |

## Controles

| Acción | Teclado y ratón | Mando |
| --- | --- | --- |
| Traer al frente | `Alt + Espacio` · `Alt + Mayús + Espacio` · barra de tareas o bandeja | `LB + RB` |
| Minimizar / maximizar / cerrar | Botones arriba a la derecha | — |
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
> Si Gemini u otra aplicación ya usa `Alt + Espacio`, Lakra registra automáticamente `Alt + Mayús + Espacio`.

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

Un catálogo de **solo metadatos**: título, portada y un enlace a la ficha oficial. No contiene ni enlaza descargas.

- **Steam**: más vendidos, ofertas, novedades y búsqueda.
- **Feed JSON**: pega la URL de tu propio catálogo.

Formato del feed (una lista, o un objeto con la clave `games`; máximo 120 entradas):

```json
{
  "games": [
    {
      "id": "mi-juego",
      "title": "Mi Juego",
      "url": "https://ejemplo.com/mi-juego",
      "coverUrl": "https://ejemplo.com/portada.jpg"
    }
  ]
}
```

Solo se aceptan URLs **HTTPS sin credenciales**; las entradas que no cumplan se descartan. Para usar otro catálogo basta con cambiar la URL del feed.

## Instalación

### Para usar el programa

1. Descarga el `.zip` de la última versión (sección *Releases* del repositorio, si está publicada) o compílalo tú.
2. **Descomprímelo entero** en una carpeta. No muevas el `.exe` solo: necesita `flutter_windows.dll`, las demás DLL y la carpeta `data`.
3. Ejecuta `lakra_launcher.exe` y acepta el aviso de administrador.
4. Se abre en una ventana normal. Para abrirlo con doble clic, ve a *Configuración → Crear acceso directo en el escritorio*, o ánclalo con clic derecho en su botón de la barra de tareas → *Anclar a la barra de tareas*.
5. Si lo dejas en el inicio de Windows, arranca **minimizado** en la barra de tareas.

### Fuentes

Los títulos usan fuentes que ya trae Windows (**Impact**, **Ink Free** y **Courier New**). No se incluyen en el programa; si faltan, Windows usa otra parecida y el aspecto cambia un poco.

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

El ejecutable queda en `build\windows\x64\runner\Release\`.

> [!TIP]
> La app pide administrador, así que `flutter run` puede no arrancarla desde una terminal normal. Ejecuta la terminal como administrador o abre el `.exe` generado.

## Cómo está armado

<img src="docs/images/architecture.svg" alt="Arquitectura: app Flutter, runner nativo en C++, tiendas locales y catálogos web" width="100%">

```text
lib/
├── main.dart · desktop_shell.dart     Arranque, ventana, atajo global y bandeja
├── models/                            Game, plataformas y ajustes
├── providers/                         Estado con Riverpod (biblioteca, filtros, modo, ajustes)
├── services/                          Escáner, lanzador, metadatos de Steam,
│                                      fuentes de catálogo, mando, inicio con Windows
├── theme/                             Paleta, tipografías y tokens de movimiento
└── widgets/
    ├── wall_header.dart               Cabecera: título, pestañas, búsqueda, acciones
    ├── poster_card.dart               Cartel del muro
    ├── featured_door.dart             Persiana con el juego enfocado
    ├── big_picture_screen.dart        Modo Big Picture
    ├── corner_store_screen.dart       La tienda de la esquina
    ├── game_detail_view.dart          Ficha del juego
    ├── cover_art.dart                 Portadas centradas y completas
    ├── window_controls.dart           Minimizar, maximizar y cerrar
    └── paper_kit.dart                 Papel, cinta, pegatinas, ladrillo y sombras
windows/runner/                        Runner C++: sondeo XInput y ventana
backend/                               Servicio local opcional (FastAPI + SQLite)
test/                                  Pruebas de ajustes, metadatos, catálogo y UI
docs/images/                           Banner y diagramas de este README
```

**Detalles técnicos que importan**

- El mando se lee con **XInput** desde el runner nativo, incluso con la ventana oculta, y se envía a Flutter por un `MethodChannel`.
- La navegación entre carteles es **espacial**: como tienen tamaños distintos, se elige el vecino más cercano según su posición real en pantalla.
- La biblioteca se actualiza con **Riverpod**; los filtros y la búsqueda son proveedores derivados.
- Hay un servicio **FastAPI** local en `backend/` (solo `127.0.0.1`, con token y validación HTTPS). **Todavía no está conectado a la app Flutter.** Consulta [`backend/README.md`](backend/README.md).

## Privacidad y seguridad

- **Tus datos se quedan en tu PC.** Ajustes, favoritos y juegos manuales se guardan localmente.
- **Conexiones de red:** solo a la tienda pública de Steam (`store.steampowered.com` y `cdn.akamai.steamstatic.com`) para nombres y portadas, y a la URL del feed JSON si tú la configuras. No hay telemetría ni cuentas.
- **El feed JSON exige HTTPS**, rechaza credenciales dentro de la URL y limita el número de entradas.
- **Persistencia en el sistema:** solo la clave `Run` del usuario actual para el inicio automático.
- **Elevación:** el manifiesto exige administrador. Es una decisión de diseño para que los juegos y emuladores no pidan permisos por separado. Ten en cuenta que **todo lo que lances hereda ese nivel**.

## Solución de problemas

| Problema | Qué hacer |
| --- | --- |
| No pasa nada al pulsar `Alt + Espacio` | Otra aplicación lo usa. Prueba `Alt + Mayús + Espacio` o el icono de la bandeja. |
| Al iniciar sesión solo veo el botón en la barra de tareas | Es normal: con el inicio de Windows arranca minimizado. Haz clic en el botón. |
| Falta un juego | Los de EA, GOG, Battle.net y Rockstar dependen del registro. Añádelo con el botón `+`. |
| Una portada sale mal | Usa el lápiz del cartel para elegir otra imagen o buscarla en Steam. |
| La tienda dice “TimeoutException” | Revisa tu conexión o el cortafuegos; la tienda necesita llegar a Steam. |
| Steam o Epic no abren el juego | Ciérralos si estaban abiertos sin permisos elevados y vuelve a lanzar. |
| La app no abre tras mover la carpeta | Desactiva y reactiva *Iniciar con Windows* para actualizar la ruta en el registro. |
| SmartScreen bloquea el ejecutable | El programa no está firmado. Elige *Más información → Ejecutar de todas formas* solo si confías en el origen. |

## Aviso legal y uso responsable

- **Lakra Launcher no distribuye, enlaza ni facilita descargas de juegos.** Solo lanza los que ya tienes instalados y muestra información pública.
- Úsalo únicamente con software que tengas **derecho a usar**. Respeta las licencias y los términos de cada plataforma.
- Steam, Epic Games, EA, GOG, Battle.net, Rockstar Games y los demás nombres son **marcas de sus propietarios**. Este proyecto **no está afiliado ni respaldado** por ninguno.
- Las portadas se cargan desde fuentes públicas o desde tus propias imágenes; pertenecen a sus autores.

## Créditos

- [Flutter](https://flutter.dev) · [Riverpod](https://riverpod.dev) · [window_manager](https://pub.dev/packages/window_manager) · [hotkey_manager](https://pub.dev/packages/hotkey_manager) · [tray_manager](https://pub.dev/packages/tray_manager)
- Inspiración de interfaz: los menús de calle de *Def Jam: Fight for NY* y el modo Big Picture de Steam.
- Fuente UnifrakturCook (SIL Open Font License), con su licencia en `windows/runner/resources/`.

**Licencia:** aún no se ha definido ninguna. Mientras no exista un archivo `LICENSE`, todos los derechos quedan reservados por el autor.

<div align="center">

Hecho con ladrillo, cinta y mucho café ☕

</div>
