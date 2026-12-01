# Guía de cambios: dónde está cada cosa

Rutas relativas a `lib/`.

## Cómo está organizado

```text
lib/
├── main.dart        Arranque
├── app/             Ventana, bandeja, atajos globales y MaterialApp
├── config/          Nombre, tamaño de ventana y atajos de teclado
├── theme/           TODO el aspecto: colores, fuentes, sombras y duraciones
│   └── components/  Un archivo de colores por cada parte de la pantalla
├── shared/          Piezas que usan varias pantallas (papel, pegatinas, animaciones, mando)
└── features/        Una carpeta por función
    ├── home/          Pantalla principal, cabecera y pie
    ├── library/       Juegos: modelos, escaneo, muro, lista, persiana y diálogos
    ├── game_detail/   Ficha de un juego
    ├── big_picture/   Modo Big Picture
    ├── store/         La tienda de la esquina
    ├── settings/      Configuración
    └── updates/       Actualizaciones automáticas
```

Dentro de cada función, las carpetas significan siempre lo mismo:

| Carpeta | Contiene |
| --- | --- |
| `models/` | Datos sin interfaz |
| `data/` | Lectura y escritura: disco, red, registro de Windows |
| `providers/` | Estado compartido (Riverpod) |
| `widgets/` | Piezas visuales de esa función |
| `dialogs/`, `sections/` | Ventanas emergentes y apartados de una ventana |

## Quiero cambiar un color

Hay dos niveles:

1. **En toda la app** (por ejemplo, el rojo o la tinta): `theme/palette.dart`.
2. **Solo en una parte**: su archivo en `theme/components/`. Cambia ahí la línea, por ejemplo
   `static const fill = LakraColors.red;` por `static const fill = LakraColors.blue;`
   o por un color propio: `static const fill = Color(0xFF00AA88);`

| Qué | Archivo |
| --- | --- |
| Paleta general | `theme/palette.dart` |
| Colores de acento que se eligen en Configuración | `theme/accent_colors.dart` |
| Color e icono de cada plataforma (Steam, Epic…) | `theme/platform_style.dart` |
| Botones, campos de texto, diálogos y avisos estándar | `theme/app_theme.dart` |
| Sombras de carteles y papeles | `theme/shadows.dart` |
| Pared de ladrillo | `theme/components/wall_style.dart` |
| Fondo de la ventana y carteles de carga | `theme/components/home_style.dart` |
| Cabecera: pestañas y búsqueda | `theme/components/header_style.dart` |
| Título grande de sección | `theme/components/title_style.dart` |
| Botones redondos de la cabecera | `theme/components/grit_button_style.dart` |
| Pie de la biblioteca | `theme/components/footer_style.dart` |
| Carteles del muro | `theme/components/poster_style.dart` |
| Filas de la vista de lista | `theme/components/ticket_style.dart` |
| Persiana del juego enfocado | `theme/components/featured_door_style.dart` |
| Botón **JUGAR** | `theme/components/play_button_style.dart` |
| Ficha del juego | `theme/components/game_detail_style.dart` |
| Big Picture | `theme/components/big_picture_style.dart` |
| La tienda de la esquina | `theme/components/store_style.dart` |
| Ventana de configuración | `theme/components/settings_style.dart` |
| Selector de géneros y teclado en pantalla | `theme/components/dialog_style.dart` |
| Pegatinas | `theme/components/sticker_style.dart` |
| Tiras de rotuladora | `theme/components/label_strip_style.dart` |
| Papel y cinta adhesiva | `theme/components/paper_style.dart` |
| Botones del mando y teclas | `theme/components/button_prompt_style.dart` |
| Aviso de biblioteca vacía | `theme/components/empty_state_style.dart` |
| Encendido de la luz al abrir | `theme/components/lights_style.dart` |

Regla del proyecto: **ningún color se escribe fuera de `theme/`**. La prueba
`test/architecture/theme_colors_test.dart` falla si ocurre.

## Quiero cambiar otra cosa

| Qué | Archivo |
| --- | --- |
| Fuentes y tamaños mínimos de texto | `theme/typography.dart` |
| Velocidad de las animaciones comunes | `theme/motion.dart` |
| Nombre, tamaño de la ventana, icono de la bandeja | `config/app_config.dart` |
| Atajo para abrir el launcher | `config/hotkeys.dart` (el aviso del pie está en `features/home/widgets/home_footer.dart`) |
| Menú del icono junto al reloj | `app/shell/tray_menu.dart` |
| Nombres de las pestañas | `features/home/widgets/header/wall_header.dart` |
| Botones de la cabecera | `features/home/widgets/header/wall_header.dart` |
| Columnas y separación del muro | `features/library/widgets/poster_wall.dart` |
| Tamaño y animación de un cartel | `features/library/widgets/poster_card.dart` |
| Altura de las filas de la lista | `features/library/widgets/game_list.dart` |
| Textos de «no hay juegos» | `features/library/widgets/library_view.dart` |
| Añadir, editar o quitar juegos | `features/library/actions/library_actions.dart` |
| Búsqueda, favoritos y filtro por género | `features/library/providers/library_filter.dart` |
| Extensiones de juegos y ROM admitidas | `features/library/data/supported_files.dart` |
| Cómo se abre un juego | `features/library/data/game_launcher.dart` |
| Apartados de Configuración | `features/settings/sections/` (orden en `settings_dialog.dart`) |
| Inicio con Windows | `features/settings/services/windows_startup_service.dart` |
| Botones de catálogos de la tienda | `features/store/catalog_choice.dart` |

## Recetas

**Soportar otra plataforma de juegos**

1. Añádela al `enum` de `features/library/models/game_platform.dart`.
2. Dale color e icono en `theme/platform_style.dart`.
3. Si guarda sus juegos en el registro, añade una línea en
   `features/library/data/scanners/registry_platforms.dart`. Si no, crea un
   `PlatformScanner` en esa carpeta y súmalo a la lista de `game_scanner.dart`.
4. Indica cómo se lanza en `features/library/data/game_launcher.dart`.

**Añadir un ajuste**

1. Campo nuevo en `features/settings/models/launcher_settings.dart`.
2. Guardarlo y leerlo en `features/settings/data/launcher_settings_store.dart`.
3. Método para cambiarlo en `features/settings/providers/launcher_settings_provider.dart`.
4. Control en un archivo nuevo de `features/settings/sections/`.

## Comprobar que nada se rompió

```powershell
flutter analyze
```

```powershell
flutter test
```

Si cambias a propósito el dibujo de la pared de ladrillo, regenera su imagen de
referencia:

```powershell
flutter test test/shared --update-goldens
```
