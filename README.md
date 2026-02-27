# QtSnake

A classic Snake game built with Qt 6 and QML.

## Features

- Single-player Snake mode
- Optional two-player mode
- Persistent high score (stored via `QSettings`)
- Pause and restart controls

## Controls

### General

- `P`: Pause / resume
- `R` or `Space`: Restart after game over
- `1`: Switch to single-player mode and restart
- `2`: Switch to two-player mode and restart

### Single Player

- Move: Arrow keys

### Two Players

- Player 1: Arrow keys
- Player 2: `W`, `A`, `S`, `D`

## Build

```bash
cmake -S . -B build
cmake --build build
```

## Run

```bash
./build/appQtSnake
```
