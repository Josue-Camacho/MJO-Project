# MJO Project

Team repository for building our own Android game.
The idea for the game is still to be defined.

For now it contains **Star Catcher**, a test game used to check that everything
works and as sample code. It is not the final game.

## Tools

- **[Godot](https://godotengine.org) 4.8**, standard edition. The whole team must use the same version.
- **GDScript** as the programming language.
- **Git and GitHub** to share the work.

On Linux, Godot can be installed with Flatpak:

```
flatpak install flathub org.godotengine.Godot
```

On Windows and macOS, download it from the [official site](https://godotengine.org/download).

## Opening the project

1. Clone the repository and switch to the `develop` branch:
   ```
   git clone https://github.com/Josue-Camacho/MJO-Project.git
   cd MJO-Project
   git switch develop
   ```
2. Open Godot, click *Import* and choose the `project.godot` file.
3. Press F5 to play.

## Architecture

We use a **scene and component based architecture, with signals for communication**.

```
entities/   player/, enemies/, items/ (scene and script together)
levels/     game levels
ui/         menus, score, pause
autoload/   global systems
assets/     images/, sounds/, fonts/
tests/      automated tests
examples/   sample code, not part of the final game
```

Rules:

1. Each game element is its own scene, with its script next to it.
2. Parents call their children; children notify their parents with signals.
3. Three autoloads at most: `SaveManager`, `AudioManager` and `SceneManager`. Create each one only when it is needed.
4. Add components or state machines only when code repeats or gets complicated.
5. Use `snake_case` for files, and `PascalCase` for nodes and classes.

Starting areas, which can rotate:

| Area | Folders |
|---|---|
| Player and controls | `entities/player/` |
| Enemies, items and levels | `entities/enemies/`, `entities/items/`, `levels/` |
| Menus, score and sound | `ui/`, `autoload/`, `assets/sounds/` |

## Test game: Star Catcher

A vertical 2D game, already implemented. Move a ship, catch stars and dodge rocks.

- Each star adds one point, and hitting a rock ends the game.
- The speed increases with the score.
- It saves the best score and lets you play again.

**Controls:** on a phone, tap or drag your finger. On a PC, click and drag, or use the left and right arrow keys.

**To do:** set up the Android export and test it on a phone.

The code is in `examples/star_catcher/`. It opens when you press F5 until our own game has a main scene.

### Automated test

With Godot available as `godot` in the terminal:

```
godot --headless --path . --import
godot --headless --path . --script res://examples/star_catcher/test_star_catcher.gd
```

With Flatpak, replace `godot` with `flatpak run org.godotengine.Godot`.

## Workflow

- `main`: stable versions.
- `develop`: where the team's work comes together.
- Run `git pull` before you start, and keep commits small.
- For larger tasks, create a branch from `develop` and open a pull request back into it:
  ```
  git switch develop
  git pull
  git switch -c feature/task-name
  ```
- Avoid editing the same scene (`.tscn`) at the same time, because those conflicts are hard to resolve.
