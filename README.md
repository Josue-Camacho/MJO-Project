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

## Test game: Star Catcher

A vertical 2D game, already implemented. Move a ship, catch stars and dodge rocks.

- Each star adds one point, and hitting a rock ends the game.
- The speed increases with the score.
- It saves the best score and lets you play again.

**Controls:** on a phone, tap or drag your finger. On a PC, click and drag, or use the left and right arrow keys.

**To do:** set up the Android export and test it on a phone.

### Structure

- `scenes/`: scenes (game, ship and falling objects)
- `scripts/`: game code
- `tests/`: automated test

### Automated test

With Godot available as `godot` in the terminal:

```
godot --headless --path . --import
godot --headless --path . --script res://tests/test_game.gd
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
