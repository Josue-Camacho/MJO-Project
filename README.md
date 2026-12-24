# Juego para Android con Godot

Repositorio del equipo para crear un juego propio para Android.
El nombre y la idea del juego están por definir.

Por ahora contiene **Atrapa Estrellas**, un juego de prueba que sirve para
comprobar que todo funciona y como ejemplo de código. No es el juego final.

## Programa que usamos

- **[Godot](https://godotengine.org) 4.8**, edición estándar. Todo el equipo debe usar la misma versión.
- **GDScript** como lenguaje.
- **Git y GitHub** para compartir el trabajo.

En Linux se puede instalar con Flatpak:

```
flatpak install flathub org.godotengine.Godot
```

En Windows y macOS se descarga desde la [página oficial](https://godotengine.org/download).

## Cómo abrir el proyecto

1. Clona el repositorio y entra en la rama `develop`:
   ```
   git clone https://github.com/Josue-Camacho/juego-android-godot.git
   cd juego-android-godot
   git switch develop
   ```
2. Abre Godot, pulsa *Importar* y elige el archivo `project.godot`.
3. Pulsa F5 para jugar.

## Juego de prueba: Atrapa Estrellas

Juego 2D vertical, ya implementado. Mueves una nave, atrapas estrellas y esquivas rocas.

- Cada estrella suma un punto y chocar con una roca termina la partida.
- La velocidad aumenta con la puntuación.
- Guarda el récord y permite volver a jugar.

**Controles:** en el móvil, toca o arrastra el dedo. En PC, haz clic y arrastra, o usa las flechas izquierda y derecha.

**Pendiente:** configurar la exportación a Android y probarlo en un teléfono.

### Estructura

- `scenes/`: escenas (partida, nave y objetos que caen)
- `scripts/`: código del juego
- `tests/`: prueba automática

### Prueba automática

Con Godot disponible como `godot` en la terminal:

```
godot --headless --path . --import
godot --headless --path . --script res://tests/test_game.gd
```

Con Flatpak, sustituye `godot` por `flatpak run org.godotengine.Godot`.

## Cómo trabajamos

- `main`: versión estable.
- `develop`: donde se une el trabajo del equipo.
- Cada tarea va en su propia rama, creada desde `develop`:
  ```
  git switch develop
  git pull
  git switch -c feature/nombre-de-la-tarea
  ```
- Al terminar, abre un pull request hacia `develop`.
- Eviten editar la misma escena (`.tscn`) a la vez, porque esos conflictos son difíciles de resolver.
