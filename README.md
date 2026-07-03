# Missile Song

Source: https://github.com/leobrowning92/missile-song

Tags: #project #videogame #scifi

Uses the Godot game engine for a code-first game experience built with agentic tools.

Inspired by the *Anthem* game and the Macross missile massacre — the anime missile salvo.

The core principle was to try out code-first game writing with agentic tools, and to
get slow flight with air-to-ground missile salvos that felt good.

## Gamelet specs

- **Goal** — kill all the targets.
- **Challenge** — targets have AA guns, so you have to overwhelm them. That's it.
- **Vibe** — a Macross-style anime missile salvo while flying around like in *Anthem*.
- **Meta aim** — a code-first game built via agents.

## Controls

| Input | Action |
|-------|--------|
| **W / S** | Pitch nose down / up |
| **A / D** | Roll left / right (banking turns you) |
| **Space** | Boost thrust |
| **F5** | Brake / descend |
| **Left click** | Fire a missile salvo at the crosshair |
| **P** | Pause |
| **Tab** | Toggle the live tuning panel |
| **Escape** | Release the mouse |

## Install and run

This is a Godot project, run from source — no build step.

1. Install **Godot 4.6** (standard engine, not the .NET build) from
   <https://godotengine.org/download>. It's a single app you unzip and run; no installer.
2. Clone this repo:
   ```sh
   git clone https://github.com/leobrowning92/missile-song.git
   ```
3. Open Godot, click **Import**, and select the `project.godot` file in the cloned
   folder. Open the project, then press **F5** (or the ▶ button) to play.

## Tests

Tests use the [GUT](https://github.com/bitwes/Gut) addon (bundled under `addons/`).
Run the whole suite headless:

```sh
godot --headless -s addons/gut/gut_cmdln.gd -gexit
```

## Learnings

Tunable parameters in-game are *all the difference for vibes and difficulty* — worth the
effort every time. The next step would be reading them from a params file (re-read every
1–5s) rather than driving everything through on-screen sliders.
