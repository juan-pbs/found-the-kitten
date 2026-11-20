# Found the Kitten · Plantillas para Godot

Los dos atlas PNG usan celdas de **64 × 64 px**. En `AnimatedSprite2D`, crea un recurso `SpriteFrames` y selecciona **Añadir fotogramas desde una hoja de sprites**. Configura el filtro de textura en **Nearest**. Lee los cuadros de izquierda a derecha.

## Personajes · 4 columnas × 3 filas

| Fila | Cuadro 1 | Cuadro 2 | Cuadro 3 | Cuadro 4 |
| --- | --- | --- | --- | --- |
| 1 | Reposo | Paso A | Paso B | Salto |
| 2 | Caída | Golpe | Agacharse para saludar | Abrazo con el gato atigrado |
| 3 | Michi atigrado | Michi celebrando | Gato blanco y gris | Gata calicó |

Alterna los pasos A y B como ciclo de prueba. Usa `flip_h` al cambiar de dirección. Los cuadros tienen una línea de apoyo común en **y = 56 px**, medida desde el borde superior de la celda. Los gatos blanco y gris y calicó son propuestas para los niveles 2 y 3. Sus poses de celebración y abrazo quedan por dibujar.

## Objetos y HUD · 4 columnas × 2 filas

| Fila | Cuadro 1 | Cuadro 2 | Cuadro 3 | Cuadro 4 |
| --- | --- | --- | --- | --- |
| 1 | Picos | Charco | Pug quieto | Pug en carrera |
| 2 | Bañera con ratones | Corazón lleno | Corazón vacío | Estrella |

Los obstáculos comparten la línea de apoyo de los personajes. Usa una sola pose para la bañera y anímala con un balanceo leve al desplazarse. Para la pérdida de una vida, cambia el corazón lleno por el vacío con un destello breve.

## Paisaje

`fondo-vecindario.png` es una franja lateral de 1774 × 546 px para colocar detrás del piso. La carpeta `texturas` incluye muestras individuales de banqueta, ladrillo, césped y asfalto. Son recortes de material para preparar variantes de `TileSet` o usar en tramos como decoración. Sus bordes pueden mostrar una unión al repetirse.

## Mecánica propuesta · Saltos a tiempo

1. **Aprende el salto.** La niña camina con A/D, salta con W y encuentra primero un charco y luego picos. Deja una banqueta segura entre ellos para que pueda aterrizar.
2. **Lee la patrulla.** El pug recorre un tramo corto y se detiene un momento antes de girar. Esa pausa da una oportunidad clara para saltar por encima.
3. **Combina obstáculos.** Introduce la bañera móvil al final del recorrido. Los ratones se asoman antes de que arranque, de modo que la niña pueda esperar a que pase o saltarla.
4. **Rescata al Michi.** Cada choque le quita un corazón al gato. Aplica una breve invulnerabilidad de prueba de 0.9 s para evitar varios descuentos por el mismo choque. A cero corazones, muestra *Game Over* y permite reintentar con siete vidas. Al tocar al Michi, muestra el abrazo y otorga una estrella por cada corazón restante.
5. **Desbloquea el siguiente vecindario.** Para el prototipo, prueba con 4 estrellas acumuladas para el nivel 2 y 9 para el nivel 3. Guarda la mejor marca por nivel y suma esas marcas. Así, repetir un nivel sirve para mejorar el resultado.

En Godot, usa `CharacterBody2D` para la niña, `Area2D` para los peligros y la meta, y `CanvasLayer` para los corazones. El controlador del nivel conserva las vidas del Michi y decide cuándo cambiar al resumen o a *Game Over*.

## Prompts de generación

Se usó el generador de imágenes integrado. Las láminas de personajes y objetos se recortaron y alinearon a una cuadrícula común. En personajes, se limpió la transparencia de la lámina antes de empaquetar los cuadros.

### Personajes

Build a professional transparent game sprite TEMPLATE atlas, square 4 columns x 3 rows of evenly sized implied cells, 12 separated single silhouettes, large gutters and consistent scale. Found the Kitten, original friendly 16-bit retro handheld side-view urban platformer matching its design brief. Rows 1 and 2 same brave little girl, brown hair, brick red cap, green short overalls, cream undershirt, dark brown shoes facing right. Row 1 idle, walk left-foot leading, walk right-foot leading, upward jump with bent knees. Row 2 falling with arms raised, recoil from hit, crouching to greet, kneeling and hugging small tabby. Row 3: orange striped tabby sitting, orange tabby rejoicing with raised front paws, gray tuxedo kitten sitting, cream calico kitten sitting. Readable silhouettes, rich crisp large pixel clusters, dark chocolate selective outlines, green and warm terracotta palette, flat 2D sprites, clean shapes. One silhouette centered in each cell and feet of each row on a common baseline. No cell lines, typography, labels, item numbers, scenery, decorative effects, shadows under bodies or borders. Transparent outside all silhouettes.

### Objetos

Create a single transparent pixel art sprite template atlas for original Found the Kitten, friendly clean 16-bit handheld side view platformer. Exactly 4 columns x 2 rows of 8 isolated sprites in equally spaced implied square cells with broad transparent gutters. First row left to right: cartoon metal spike strip on dark ground-mounted wood base; low irregular blue water puddle with pixel highlights; cute tan pug with dark muzzle in clear right-facing profile, standing at ground level; right-facing tan pug running, same size markings. Second row: blue vintage clawfoot bathtub with two cartoon gray mice peeking over the rim; standalone red heart icon filled; standalone empty charcoal heart icon with brown outline; standalone golden five-point star icon. Requested style: readable cheerful clean large pixel clusters, dark chocolate outlines, subtle highlights, warm terracotta and rich blue. Strong silhouettes designed for children. Transparent PNG, no scenery, no cast shadows, no labels, no watermarks, no tile grid lines. Centered sprites, none touching.

### Paisaje

Create one pixel art landscape texture template sheet for Found the Kitten, original cheerful retro 2D side-view neighborhood platformer. Wide landscape. Top 2/3 of image a single wide sunny neighborhood side view environment layer, flat platformer elevation, bright clear cyan sky, subtle soft clouds, quiet small-town stucco houses in warm pastel colors and terracotta roofs; tree crowns, hedge, picket fence and small front gardens at consistent side-view ground height. Low contrast house shapes to allow bright foreground characters later. Bottom 1/3 exactly four different equal side-by-side FULL-BLEED texture swatches edge to edge with sharp rectangular boundaries at 25%, 50%, 75% of the image width: gray-beige stone sidewalk pavers, orange terracotta staggered brick, rich leafy green turf, slate-gray road asphalt. All four textures regular grid aligned to image plane, clean recognizable pixel clusters, usable as base for tiles, no outlines around the panels, no labels. No characters, no game UI, no decorative text, art only. Crisp deliberate large pixels, cheerful earthy palette. No white gaps.

