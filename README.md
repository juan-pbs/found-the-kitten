# Found the Kitten

Plataformas lateral en el que una niña recorre ocho niveles para rescatar a los michis. Abre `project.godot` con Godot 4.7.2 y pulsa **F6** desde una escena de nivel para probarla, o **F5** para jugar desde el menú.

## Jugar en Windows

Descarga [Found-the-Kitten.exe](https://github.com/juan-pbs/found-the-kitten/raw/refs/heads/main/dist/Found-the-Kitten.exe) y ábrelo en Windows de 64 bits. El ejecutable lleva los datos del juego integrados. Si clonas el repositorio, Git LFS descarga el archivo completo.

Cada barrio tiene un tema musical propio y una barra de avance en la interfaz. El botón **Volumen** del menú y de la pausa permite ajustar por separado la música y los efectos.

Para volver a compilar, instala las plantillas de exportación de Godot 4.7.2 y exporta el preajuste **Windows Desktop** en modo *Release*.

| Acción | Tecla |
| --- | --- |
| Moverse | A/D o flechas izquierda y derecha |
| Saltar | W, Espacio o flecha arriba |
| Pausar o continuar | Esc o botón de dos barras para pausar |

Cada nivel comienza con siete corazones. Al chocar con un obstáculo, el Michi pierde un corazón y la niña recibe 0.9 s de invulnerabilidad. Para desbloquear el siguiente nivel, rescata al Michi con al menos una vida en el primer nivel, dos en el segundo y así hasta el séptimo. Solo puedes entrar al nivel 8 después de superar el nivel 7 con las siete vidas. El rescate final se completa con al menos una vida. Al rescatar al gato recibes una estrella por corazón restante y se guarda la mejor marca de cada nivel.

## Editar la interfaz en Godot

Abre la escena desde **Sistema de archivos**, selecciona un nodo del árbol **Escena** y cambia sus propiedades en el **Inspector**. Puedes mover los controles en la vista **2D** y cambiar el texto, las imágenes y los estilos en el Inspector.

| Escena | Componentes |
| --- | --- |
| `menu.tscn` | Encabezado, mapa de rescate, paradas y vista previa del barrio seleccionado |
| `escenas/interfaz_nivel.tscn` | Corazones, nombre del nivel, botón de pausa y ayuda de controles |
| `escenas/pausa.tscn` | Pantalla de pausa |
| `escenas/victoria.tscn` | Pantalla de victoria, estrellas y botones para repetir o avanzar |
| `escenas/derrota.tscn` | Pantalla de derrota, botón para reintentar y animación `game_over` en el nodo `Animacion` |

Conserva los nombres y la jerarquía de los nodos para que sigan conectados a la lógica del juego. Los textos con llaves, como `{nivel}`, `{estrellas}`, `{meta}` o `{vidas}`, se completan al jugar. Puedes editar lo que rodea a esas etiquetas. Para ver un control oculto mientras lo editas, activa su visibilidad desde el árbol de la escena.

En el menú, las flechas recorren el mapa y **Enter** abre la parada seleccionada si está disponible. Con el ratón puedes seleccionar una parada y pulsar **Jugar**. Edita el nombre, el fondo, el michi y los colores de cada parada en `Mapa/Niveles`. Para cambiar el nombre que se muestra durante el juego, edita **Nombre Nivel** en la raíz del nivel. Los títulos del menú usan Pixelify Sans, distribuida con su licencia en `assets/ui/pixelify-sans`.

En la raíz de cada nivel, el grupo **Interfaz** del Inspector contiene **Color Panel** y **Color Acento**. Los marcos, botones y estilos de texto se editan en `assets/ui/tema-barrio.tres`.

## Editar los mapas

| Escena | Vecindario | Michi |
| --- | --- | --- |
| `nivel_1.tscn` | La vecindad | Atigrado naranja |
| `nivel_2.tscn` | El parque de jacarandas | Blanco y gris |
| `nivel_3.tscn` | La plaza al atardecer | Calicó |
| `nivel_4.tscn` | El callejón | Atigrado naranja |
| `nivel_5.tscn` | Barrio de azoteas | Blanco y gris |
| `nivel_6.tscn` | Casas del jardín | Calicó |
| `nivel_7.tscn` | La avenida | Blanco y gris |
| `nivel_8.tscn` | El último tejado | Calicó |

En cada escena, edita el terreno en `PisosYMuros`. El recurso `assets/terrain/vecindarios.tres` usa el atlas `pisos-barrios.png` de 32 × 32 px. Sus tres columnas contienen piso, muro y relleno, con una fila por nivel. En `Paisaje` puedes cambiar el fondo con paralaje. `Ambiente` contiene faroles y macetas a ras del piso, que se desplazan con el mapa.

Mueve o duplica las estructuras dentro de `Tejados`. Además de tejados y terrazas, hay escenas reutilizables para arcos, pasarelas de madera, jardineras, toldos y balcones. Todas tienen superficies que permiten saltar desde abajo y aterrizar encima. Algunos tramos ofrecen una ruta alta para pasar por encima de los obstáculos. En otros puedes seguir por la calle. El edificio con balcones tiene un segundo piso transitable.

Coloca las trampas y las patrullas de `Obstaculos` a ras del suelo. Alinea el origen de los charcos y las rejillas de pinchos al pavimento para que queden integrados, incluso en zonas elevadas. En el Inspector del perro y de la bañera puedes ajustar la distancia, la velocidad y la pausa al girar. Ambos se dan la vuelta si encuentran un muro, otro obstáculo o el borde de una superficie. En el perro, `ZonaAlerta/Alcance` define dónde detecta al personaje. **Multiplicador Alerta** ajusta cuánto acelera mientras lo detecta.

## Editar los sprites

Las escenas reutilizables están en `escenas`. Los recursos `SpriteFrames` apuntan a celdas de 64 × 64 px de los atlas en `assets/sprites`. También se pueden ver y editar desde cada nodo `AnimatedSprite2D`.

En `escenas/nina.tscn`, selecciona el nodo raíz para ajustar velocidad, gravedad, fuerza de salto y aceleración en **Movimiento**. También puedes cambiar esos valores solo para un nivel seleccionando su instancia `Nina`.

| Elemento | Fotogramas por animación |
| --- | --- |
| Niña | Ocho de caminata. Cuatro de reposo, salto, caída, golpe y cada abrazo |
| Tres michis | Seis de espera y seis de celebración por gato |
| Pug y bañera | Cuatro de aviso y seis de movimiento por obstáculo |
| Charco | Cuatro de reflejos en el agua |
| Picos | Un cuadro estático |

Los fondos del parque y la plaza y las cinco panorámicas de los niveles 4 a 8 se generaron con el generador de imágenes integrado. Su dirección visual toma el pixel art del documento de diseño y usa paisajes laterales sin personajes. Los atlas jugables se trabajaron a partir de las láminas en `plantillas`, con recortes, poses de transición y alineación al suelo. El terreno y el audio se crearon para este proyecto.

<details>
<summary>Indicaciones de generación de las panorámicas de los niveles 4 a 8</summary>

Use case: game environment. Produce one original ultra-wide landscape pixel-art backdrop for Found the Kitten, a warm hand-crafted side-scrolling 2D game. Orthogonal side elevation seen from the street, buildings broadside, no converging roadway or forced center perspective. Layered foliage, pixel clusters and convincing architectural proportions reminiscent of polished independent 32-bit pixel art. Compose for approximately 3.2:1 aspect ratio: main band of scenery spanning the whole panorama with most sky in top quarter, facade bases and street at the bottom edge; no frame or margins. Keep the lower half slightly muted to keep the separate playable foreground easy to distinguish, with medium-size architecture and continuous scenery across the left and right edges for camera panning. It is BACKGROUND ART only, no playable terrain, characters, cats, dogs, interface, letters, title, logos, or proprietary game assets.

- `callejon.png` — A quiet narrow Mexican colonial alley in honey-colored late-afternoon sunlight; archways, ochre plaster, exposed adobe brick, hanging papel picado without symbols or letters, indigo doors, a distant hillside visible in the gaps. Warm golden ochre and clay, with deep warm shadows. The dominant landmark is a large shaded stone arch in the middle distance.
- `azoteas.png` — A dense skyline of inhabited Mexican rooftops on a clear breezy afternoon; terracotta roofs, colorful stepped stucco houses in teal and rose, water tanks and quiet laundry lines in the middle distance, layered blue mountains. Rustic tile and vivid turquoise contrast. The horizon is high enough to show walls and roof forms.
- `jardin.png` — The garden district of a Mexican town next to a glasshouse; wrought iron greenhouse panes, pots with cacti and broad agave leaves, white garden walls, a backdrop of lush cypress trees, soft sage morning and warm pale yellow sunlight. Very green and botanical, with the glasshouse and its window rhythm the most recognizable landmark.
- `avenida.png` — An old-town Mexican avenue just after rain at blue hour; navy and muted plum sky, varied two-story storefront facades without text or lettering, warm lanterns, rhythmic arches and simplified reflections on damp pavement in the far backdrop, soft cool hills. Cool indigo atmosphere with small amber lights; recognizable as a wide boulevard.
- `ultimo-tejado.png` — High Mexican hillside district just before sunrise; an old brick bell tower, distant terraced stucco homes, one tiled cupola, violet mountain silhouettes and a slim waning moon, clouds edged with peach. Majestic wide violet-to-rose dawn, providing a clear sense of height and a distinct final-stage silhouette.

</details>

La organización de menú, escenas por nivel y scripts compartidos toma como referencia local *The Only Bacon*.
