<img src="assets/logo.png" alt="Snake logo" width="96">

# Snake, written in Blood

A console Snake game for Windows 10/11 (x86-64), written in
[Blood](https://github.com/anomalyco/blood) 0.0.26. Blood is pre-alpha, so later versions may
need changes to the syntax.

## Play

Run `snake.exe` and press Enter. The window must be at least 62x22 characters.

| Key | Action |
|---|---|
| Enter or Space | Start |
| Arrows or W A S D | Steer |
| P or Space | Pause / resume |
| R | Restart |
| Q, Esc or Ctrl+C | Quit |

Each bite is worth 10 points, makes the snake longer and makes it faster.
Hitting a wall or yourself ends the game.

## Push to GitHub

With [Git](https://git-scm.com) and the [GitHub CLI](https://cli.github.com) installed and
signed in (`gh auth login`), double-click `push.bat`, or run:

```bat
push.bat [repo-name] [private|public]
```

It commits your changes, creates the repository if it does not exist (`snake-game`, private,
by default) and pushes. It never force-pushes.

## Source

| File | Contents |
|---|---|
| `game.blood` | Game rules, with no screen or clock |
| `view.blood` | Draws a frame and the title screen |
| `console.blood` | Windows console API calls (`kernel32`) |
| `main.blood` | Keys and the game loop |
| `game_tests.blood` | Tests |
| `assets/` | Logo and `.exe` icon |
| `windows/winstart.c` | Startup code, only for cross-building from Linux |

## Build

Run the tests with `blood test`.

On Linux (how the released `.exe` is built):

```sh
./build-windows.sh
```

On Windows: set up Blood with the
[Windows guide](https://github.com/anomalyco/blood/blob/HEAD/docs/windows-bootstrap.md)
(Clang, `lld-link`, MSVC Build Tools and the Windows SDK), then run `blood build -o snake.exe`.
This route has not been tried, and it does not add the icon.
