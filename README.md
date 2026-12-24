# Atrapa Estrellas

Juego 2D para móvil hecho con [Godot](https://godotengine.org) 4.8 y GDScript.
Mueve la nave, atrapa las estrellas y esquiva las rocas. Cada vez va más rápido.

## Controles

- **Móvil:** toca o arrastra el dedo.
- **PC:** clic y arrastrar, o las flechas izquierda y derecha.

## Cómo ejecutarlo

1. Instala Godot 4.8.
2. Importa `project.godot` desde el gestor de proyectos.
3. Pulsa F5.

## Pruebas

```
godot --headless --path . --import
godot --headless --path . --script res://tests/test_game.gd
```

## Estructura

- `scenes/`: escenas (partida, nave y objetos que caen)
- `scripts/`: código del juego
- `tests/`: prueba automática
