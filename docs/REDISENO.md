# Informe del rediseño: "Asfalto, hueso y señal"

> **Documento histórico.** Describe una propuesta anterior al rediseño plata y
> negro de diciembre de 2026. Sus referencias a acentos elegibles, hormigón,
> rojo y paralaje de las portadas ya no describen la aplicación actual. Para
> cambiar el diseño vigente, consulta `docs/GUIA.md` y `theme/palette.dart`.

Rediseño completo de la interfaz de Lakra Launcher. Este informe explica **qué
se cambió, por qué, para qué sirve y cómo está hecho**. Las rutas son relativas
a `lib/` salvo que se indique otra cosa.

## 1. Resumen

| Antes | Ahora |
| --- | --- |
| Pared de ladrillo, carteles de papel con cinta, inclinaciones, pegatinas | Pared de hormigón nocturna, portadas planas a color, nada inclinado |
| Seis colores de acento sin jerarquía (naranja, dorado, rojo, amarillo, rosa, verde oliva) | Negro asfalto, blanco hueso, rojo de señal y oro viejo solo en detalles; un único color de acento elegible |
| Cinco tipografías (Impact, Ink Free, Courier, Segoe, más manuscrita) | Dos tipografías de marca (Anton y DM Serif Display) y dos de sistema para texto pequeño |
| Portadas en gris, con bandas desenfocadas arriba y abajo | Portadas a color que siempre llenan su marco; solo se apagan un poco las no enfocadas |
| Cuatro estilos de botón | Una familia: cuadrados de línea fina, rojo para jugar |
| Panel derecho "persiana" con la portada repetida | Panel de foco: la portada ocupa todo el panel y el texto sale sobre ella |
| Animaciones: entrada de carteles, inclinación 3D, marcador a mano | Entrada escalonada, paralaje, subrayado de spray con goteo, texto que sube desde una máscara, cinta de texto en el pie, esquinas de spray |

## 2. Dirección creativa

La referencia pedida eran **Trapstar** y **Amiri**, más el mundo del grafiti.
No se copia ninguna marca: se toma de cada una lo que se puede traducir a una
interfaz.

* **Trapstar (Londres)**: negro profundo, tipografía condensada en mayúsculas,
  logotipos que parecen estampados, rojo de alerta y un aire de "secreto de
  barrio". Se traduce en el fondo negro, los titulares en **Anton** y el rojo
  de señal del botón JUGAR.
* **Amiri (Los Ángeles)**: lujo desgastado, blanco hueso, serif elegante de
  contraste alto, herrajes dorados y un punto de pintura salpicada. Se traduce
  en el **hueso** como color de texto, la serif **DM Serif Display** para
  nombres y descripciones, y el **oro viejo** reservado para la firma "Lakra" y
  los favoritos.
* **Grafiti / arte urbano**: la pared sigue siendo el escenario, pero ahora es
  hormigón con parches de pintura gris que tapan tags antiguos (lo que hace la
  brigada de limpieza de una ciudad real). Lo único que "se pinta" encima es lo
  importante: el subrayado con goteo, las esquinas de spray de la selección y
  el título en contorno que se rellena.

La regla que gobierna todo: **un solo elemento memorable por pantalla** y el
resto, callado. El elemento memorable de la biblioteca es el panel de foco
(la portada gigante con el título en Anton); en las pestañas, la letra en
contorno que se rellena.

## 3. Sistema de diseño

### 3.1 Color (`theme/palette.dart`)

| Token | Valor | Uso |
| --- | --- | --- |
| `night` / `concrete` | `#09090A` / `#131314` | Fondos y paneles |
| `concreteLift` / `concreteLine` | `#1C1C1E` / `#2B2B2E` | Superficies elevadas y líneas finas |
| `cream` | `#F1ECDD` | Texto principal (el "blanco hueso") |
| `boneDim` | `#A8A396` | Texto secundario |
| `red` | `#E5232E` | Botón JUGAR y errores |
| `orange` | `#FF4B2B` | Subrayado de spray, plataforma y detalles |
| `yellow` / `tape` | `#E3B94F` / `#C8A24C` | Oro: favoritos y firma "Lakra" |

El acento que elige la persona en Configuración (`theme/accent_colors.dart`)
pinta las esquinas de spray y el subrayado del panel. **Una instalación nueva
empieza en rojo** (`LauncherSettings.defaultAccentIndex`) para que acompañe al
resto de la paleta; quien ya tenía otro guardado lo conserva.

La regla del proyecto se mantiene: ningún color se escribe fuera de `theme/`
(lo comprueba `test/architecture/theme_colors_test.dart`).

### 3.2 Tipografía (`theme/typography.dart`, fuentes en `assets/fonts/`)

| Rol | Fuente | Dónde |
| --- | --- | --- |
| Titulares | **Anton** (OFL) | Pestañas, título del juego, botones, reloj |
| Nombres y descripciones | **DM Serif Display** (OFL) | Nombre bajo cada portada, descripción en cursiva, firma "Lakra" |
| Datos pequeños | Consolas (sistema) | Etiquetas de plataforma, tiempos, atajos |
| Texto de diálogos | Segoe UI (sistema) | Configuración y formularios |

*Por qué dos y no cinco*: una condensada en mayúsculas da el golpe de
estampado; una serif de contraste alto da el lujo. Todo lo demás son datos y
se queda en tipografías de sistema para leerse bien a poco tamaño. Las
licencias están en `assets/fonts/OFL-*.txt`.

### 3.3 Forma y movimiento

* Esquinas rectas (radio 0 a 2 px) en botones, paneles, diálogos y fichas.
* Sombras de una sola capa profunda (`theme/shadows.dart`); en un diseño
  oscuro las sombras separan, no decoran.
* Curva principal `easeOutExpo` (arranque rápido, aterrizaje largo), la misma
  sensación de las webs de estudio de referencia.

## 4. Cambios por pantalla

### 4.1 Cabecera (`features/home/widgets/header/`)

* **Qué**: desaparece el título gigante duplicado ("BIBLIOTECA" arriba y otra
  vez en la pestaña). Las **pestañas son el título**: letra enorme en contorno
  que se rellena de hueso al pasar el cursor o al activarla, y se subraya con
  spray.
* **Por qué**: la captura original repetía el mismo dato dos veces y mezclaba
  cuatro estilos de botón.
* **Para qué**: menos ruido, una jerarquía clara (pestañas, luego acciones) y
  un gesto tipográfico propio.
* **Cómo**: `HeaderTab` apila un texto con trazo y otro relleno que aparece con
  un fundido; `SprayUnderline` dibuja la línea y el goteo. La búsqueda queda
  reducida a una línea inferior que se vuelve del color de acento al enfocarla.
  En ventanas estrechas (<1100 px) la cabecera pasa a dos filas para que nada
  se pise (antes las pestañas quedaban debajo de la búsqueda).

### 4.2 Cuadrícula de portadas (`features/library/widgets/poster_card.dart`, `poster_wall.dart`)

* **Qué**: portada 2:3 a color, sin marco, cinta ni inclinación. Debajo, el
  nombre en serif y un dato útil (horas jugadas, o el primer género, o "Sin
  jugar"). La plataforma va en una etiqueta sobre la imagen.
* **Por qué**: el problema más visible era el arte horizontal metido en marcos
  verticales con bandas grises desenfocadas, y las portadas en gris que
  parecían desactivadas.
* **Para qué**: reconocer el juego de un vistazo, que la imagen sea la
  protagonista y que se sepa qué hay seleccionado sin leer.
* **Cómo**: `CoverArt` ahora siempre recorta (`BoxFit.cover`) y hace un
  fundido al cargar; el blur precalculado de antes se eliminó. Las no
  enfocadas llevan un velo negro al 40 %, no un filtro de gris. Los botones de
  editar y quitar aparecen solo al enfocar, **separados 28 px** y con el de
  quitar en rojo solo al pasar el cursor (antes eran dos botones pegados sobre
  la imagen). Todos miden 36 px.
* `WallGeometry` (navegación con mando) se sigue calculando con las mismas
  medidas: ancho de portada por 1,5 más la zona de texto
  (`posterCaptionHeight`).

### 4.3 Panel de foco (`features/library/widgets/spotlight/spotlight_panel.dart`)

* **Qué**: sustituye a la "persiana" (`featured_door/`, eliminada). La portada
  del juego enfocado ocupa todo el panel y se funde hacia abajo con el negro;
  encima van plataforma, título, subrayado de spray, géneros, tiempo jugado,
  descripción en cursiva y las acciones **JUGAR**, favorito y **FICHA**.
* **Por qué**: el panel anterior repetía la portada pequeña, tenía un recuadro
  vacío arriba y una descripción en un solo párrafo sobre fondo oliva.
* **Para qué**: es la pantalla que más se mira; debe responder "¿qué juego es,
  cuánto lo he jugado, cómo lo abro?" en un vistazo.
* **Cómo**: `AnimatedSwitcher` para el fundido entre portadas, un zoom lento de
  1,1 a 1,0 (la imagen "se asienta"), y `MaskedReveal` para que cada línea de
  texto suba desde una máscara con un pequeño retardo. El tamaño del título se
  ajusta por longitud del nombre y todo el bloque se reduce solo si la ventana
  es baja (`FittedBox`). Los botones se envuelven en `Wrap` para no desbordar.

### 4.4 Pie (`features/home/widgets/home_footer.dart`)

* **Qué**: indicaciones del mando en fino, una **cinta de texto** que corre por
  el centro (solo en ventanas anchas) y el atajo `ALT + ESPACIO`.
* **Por qué**: antes mezclaba tres formas de chip y un texto en minúsculas
  suelto ("mostrar").
* **Cómo**: `ButtonPromptBar` pierde los bordes blancos y las sombras duras;
  `KeyHint` es un contorno fino; `Marquee` es un `AnimationController` que
  repite sin fin y se detiene si se activa "Reducir animaciones".

### 4.5 Lista (`ticket_row.dart`)

Filas planas con miniatura, nombre en serif y una barra de color a la
izquierda (la de la plataforma; al enfocar crece y toma el acento). Acciones al
final, con el borrado separado de la edición.

### 4.6 Ficha (`features/game_detail/`)

Portada grande sin papel ni cinta y un panel oscuro con el nombre en Anton, los
datos y la descripción. El botón de volver pasa a ser un `GritButton` con
flecha.

### 4.7 La tienda de la esquina (`features/store/`)

Se quita el cartel inclinado y el toldo de rayas rojas y blancas. Ahora hay una
**cinta de precaución** (rayas diagonales rojas y negras) que separa la cabecera
del catálogo, botones de origen de la misma familia que el resto y fichas con la
misma mecánica que las portadas (esquinas de spray, zoom). Se elimina el título
duplicado: ya está en la pestaña.

### 4.8 Big Picture (`features/big_picture/`)

Portadas planas con zoom y fundido entre vecinas (sin papel, sin cinta y sin
giro), título en Anton con el mismo efecto de máscara, pestañas con línea roja,
reloj tipográfico y un resplandor de la portada enfocada mucho más desenfocado
como fondo. Se mantienen los controles de mando.

### 4.9 Diálogos y ajustes (`theme/app_theme.dart`)

El tema pasa de claro ("papel") a **oscuro**: diálogos de hormigón con línea
fina, campos con foco naranja, botones rectos. Así Configuración, el selector
de géneros y el teclado en pantalla dejan de aparecer como hojas claras sobre
una app negra. Los estilos de cada pieza están en `theme/components/`.

### 4.10 Estados vacíos y de carga

`EmptyState` es ahora un titular grande con una línea de ayuda en serif y un
subrayado de spray. El esqueleto de carga son bloques lisos que parpadean.
Los mensajes dicen qué hacer ("Añade un juego…", "Prueba con otro nombre.").

## 5. Animaciones dentro del launcher

Referencias pedidas: unseen.co, eszterbial.com, epic.net y
uncommondesign.group. No se copió código, texto ni imagen de ninguna: se
tradujeron **principios de movimiento** a Flutter.

| Animación | Dónde | Principio tomado | Archivo |
| --- | --- | --- | --- |
| Entrada escalonada (suben y aparecen) | Cuadrícula, listas y tienda | Entradas en cascada con aterrizaje largo | `shared/animations/reveal_in.dart` |
| Texto que sube desde una máscara | Título y datos del panel, Big Picture | Titulares que se revelan en línea, muy usados en webs de estudio | `MaskedReveal` en `reveal_in.dart` |
| Subrayado de spray con goteo | Pestaña activa, panel de foco, estados vacíos | Gesto firma de la marca, que se dibuja una sola vez | `shared/animations/spray_underline.dart` |
| Esquinas de spray al enfocar | Portadas, fichas de la tienda, Big Picture | Marcador de selección que "se pinta" | `shared/animations/spray_corners.dart` |
| Paralaje y zoom de la portada | Portadas de la cuadrícula | Imágenes que reaccionan al cursor, de Eszter Bial y Uncommon | `poster_card.dart` |
| Zoom que se asienta y fundido de portadas | Panel de foco | Transiciones de imagen lentas y suaves de Unseen | `spotlight_panel.dart` |
| Pestañas en contorno que se rellenan | Cabecera | Tipografía grande y expresiva de Epic y Uncommon | `header_tab.dart` |
| Cinta de texto en movimiento | Pie | Marquesinas de Epic | `shared/animations/marquee.dart` |
| Botón JUGAR con resplandor y flecha que se desliza | Panel y ficha | Respuesta inmediata del botón principal | `shared/widgets/play_stamp.dart` |
| Encendido de luz inicial | Al abrir | Se conserva el parpadeo original | `shared/animations/lights_on_overlay.dart` |

Todas respetan **"Reducir animaciones"** de Configuración y la preferencia del
sistema (`MediaQuery.disableAnimations`): en ese caso aparecen ya colocadas y la
cinta se detiene. Se evitó a propósito el movimiento decorativo continuo (solo
la cinta del pie se mueve sin que nadie haga nada); lo demás responde a una
acción o ocurre una vez.

## 6. Comodidad para el uso diario

* **Legibilidad**: el texto más pequeño pasa de 11 a 12 px; el contraste del
  texto secundario sube (`boneDim` sobre `night`).
* **Reconocimiento**: portadas a color y con nombre siempre visible. El tiempo
  jugado se ve sin abrir la ficha.
* **Menos errores**: editar y quitar quedan separados; quitar solo se vuelve
  rojo al acercar el cursor.
* **Consistencia**: una sola familia de botones, un solo estilo de enfoque
  (esquinas de spray), un solo color de acción (rojo).
* **Mando y teclado**: sin cambios de comportamiento. `WallGeometry`, la
  selección y los atajos se mantienen; los textos de ayuda del pie siguen las
  mismas acciones.
* **Ventanas pequeñas**: cabecera a dos filas, pie que se encoge y panel de
  foco que se oculta por debajo de 860 px, como antes.

## 7. Archivos

**Nuevos**

* `assets/fonts/` (Anton, DM Serif Display y sus licencias)
* `shared/animations/reveal_in.dart`, `spray_underline.dart`,
  `spray_corners.dart`, `marquee.dart`
* `features/library/widgets/spotlight/spotlight_panel.dart`
* `theme/components/spotlight_style.dart`

**Eliminados**

* `features/library/widgets/featured_door/` (persiana, lámpara y su pintor)
* `features/library/widgets/desaturate.dart` (el filtro de gris)
* `theme/components/featured_door_style.dart`
* `test/shared/goldens/brick_wall.png` (sustituido por `concrete_wall.png`)

**Reescritos o muy cambiados**: paleta, tipografía, tema, sombras, pared,
cabecera, tarjeta de portada, cuadrícula, lista, pie, ficha, tienda, Big
Picture y los widgets compartidos (`Sticker`, `LabelStrip`, `Tape`,
`PaperSheet`, botones). `Tape` y `PaperSheet` se conservan con la misma
interfaz pero ya no dibujan cinta ni giran, para no romper otras pantallas.

## 8. Cómo personalizarlo

* **Cambiar un color** o la fuente: `theme/palette.dart`, `theme/typography.dart`
  y el archivo de la pieza en `theme/components/` (la tabla de `docs/GUIA.md`
  está actualizada).
* **Cambiar el acento por defecto**: `LauncherSettings.defaultAccentIndex`
  (posición en `launcherAccentOptions`; no reordenar la lista).
* **Bajar el movimiento**: en Configuración, "Reducir animaciones".
* **Quitar la cinta del pie**: borrar el `Marquee` de `home_footer.dart`.

## 9. Verificación y límites

* `flutter analyze lib`: sin avisos. `flutter test`: pasan las pruebas de
  arquitectura, de funcionalidad y la de la pared (golden regenerado).
* Se ajustaron los tests existentes al diseño nuevo (pestañas en mayúsculas,
  esquinas de spray en vez del marcador dibujado, panel de foco en vez de
  persiana).
* Se compiló y se abrió la versión de Windows en modo debug (arranca y sigue
  viva; las fuentes aparecen en `FontManifest.json`).
* Las capturas de revisión se generaron con un test de renderizado, con
  portadas descargadas del CDN público de Steam solo para esa prueba. **No se
  probó con un mando físico ni con tu biblioteca real**; conviene mirar la
  primera apertura con tus juegos y ajustar si alguna portada horizontal queda
  recortada de forma poco afortunada (`CoverArt` admite una `alignment` por
  juego si hace falta).
* Los iconos de Material no salen en las capturas de prueba (la fuente no se
  carga en el entorno de test); en la app real sí.
* Pendiente de decisión: el nombre del acento "Rojo Puton" se mantiene porque
  está guardado por posición; si quieres renombrarlo es un cambio de una línea
  en `theme/accent_colors.dart`.

## 10. Herramientas usadas

Se usó la skill **frontend-design** (ya instalada) para el proceso: brief,
decisión de dirección, autocrítica de lo genérico (se descartaron el negro con
verde ácido y el crema con serif y terracota) y una sola cosa memorable por
pantalla. No se instaló ninguna skill de terceros: las ya disponibles cubrían
el trabajo y no merecía la pena añadir código externo sin revisar.

---

## Actualización: vuelve la personalidad de Lakra

- **Mascotas**: cada color de Configuración trae su mascota (Verde Nuclear es el mono), que asoma por la esquina superior derecha de la ventana. La pinta el runner nativo (`windows/runner/mascot_overlay.cpp`) y se oculta durante la intro y en Big Picture.
- **Colores**: Verde Nuclear, 8M, Rojo Puton, Pastas Sonrientes, Peppa, Doritos Blue y Polvito Magico. El fondo es casi negro con un poco del color; el texto, hueso; el color de la mascota marca botones, bordes y selección (`theme/palette.dart`).
- **Letras**: "LAKRA LAUNCHER" en gótica (UnifrakturCook) y el resto en Segoe UI.
- **Intro**: vuelve el vídeo del mono (`assets/videos/lakra_intro.mp4`).
- La distribución de la interfaz (cabecera, muro de portadas, panel de foco, pie y Big Picture) no cambia.
