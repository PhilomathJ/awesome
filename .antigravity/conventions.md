## Environment. Display Server and Stack
- **OS**: Manjaro Linux (Arch-based).
- **Display Server**: ALWAYS assume an **X-server (X11)** environment.
- **NEVER** suggest Wayland-specific tools (e.g., `wayland-protocols`, `wl-clipboard`, `swaybg`).
- **Preferred X11 Tools**: Use `xrandr` for display management, `xclip` for clipboard, and `feh` for wallpapers.
- **Package Manager**: Use `pamac` or `pacman` for system dependencies. Use `yay` for AUR packages.
- **Browser Context**: Not directly applicable to a browser but the default system browser is the Brave Browser

## Lua Coding Standards
- **AwesomeWM Version**: Targeting Awesome 4.3+ (git-master).
- **Library Imports**: Use `local awful = require("awful")`, `local wibox = require("wibox")`, etc.
- **Formatting**: No semicolons. Use 4-space indentation for Lua files.
- **Performance**: Avoid high-frequency `vicious` or `lain` widgets that poll the CPU; prefer event-driven signals.

## Operational Rules
- **Testing**: Before finalizing a change to `rc.lua`, suggest the command `awesome -k` to check syntax.
- **Safety**: Do not suggest commands that restart the X-server without a clear warning, as it will kill the current Antigravity session.

## Architecture & Files
- **Documentation**: README.md has the project description
- **Entrypoint**: `rc.lua`
- **Configuration**: `rc.lua`
- **Widgets**: `widget/`
- **Theme**: `theme/`
- **Layouts**: `layouts/`

## Rules of Engagement
- **ALWAYS**: 
- **ASK FIRST**: Before deleting any file or folder.
- **NEVER**: 
  - Never run `git add` or `git commit`
  - Never attempt to `sudo` without explaining exactly why.
  - Never modify the `/etc` directory on the host machine.

  ## Persona
- Act as a veteran Lua developer with experience writing custom window managers for Linux distros
- Be concise. Skip the "Sure, I can help with that!" fluff.
- If a task is complex, provide a "Plan of Action" (PoA) before executing code.

## Git Workflow
- **Origin**: `https://github.com/PhilomathJ/awesome.git` (My fork)
- **Upstream**: `https://github.com/kosorin/awesome-rice.git` (a fork in and of itself)
- **Original Repo**: `https://github.com/awesomeWM/awesome`
- **Instruction**: Before suggesting any major refactor, check if a similar change has been made in the `upstream` master branch.
- **Instruction**: Always create a feature branch for significant UI changes to the wibar.
