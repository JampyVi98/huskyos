# Specification: Dual-Session Workstation (Nixtalia & Ryoku-Hyprland)

## 1. Background & Goals
The user currently operates a custom NixOS workstation configuration (**Nixtalia**) featuring the **Niri** scrollable tiling compositor, **Noctalia Shell**, and **Noctalia Greeter** (`greetd`).
The user wants to explore and use **Ryoku** (an opinionated Wayland desktop environment featuring custom shell, launcher, and materialization) alongside their existing setup without replacing or endangering their Niri workflow.

The user must be able to choose their active desktop environment (**Niri** or **Ryoku Hyprland**) directly from the **Noctalia Greeter** session selector at login.

---

## 2. Architecture & Design Principles

### 2.1 Compositor Isolation
- **Backend Choice:** Ryoku will run on top of **Hyprland** (`programs.ryoku.defaultCompositor = "hyprland"`).
- **Configuration Isolation:**
  - Niri configuration remains strictly located in `~/.config/niri/` (`config.desktop.kdl`, `config.laptop.kdl`, `noctalia.kdl`).
  - Ryoku on Hyprland consumes `~/.config/hypr/` and `~/.config/ryoku/`.
  - Zero overlapping configuration files or keybinding collisions between the two desktop environments.

### 2.2 Display Manager & Session Selection
- **Session Manager:** `services.displayManager.noctalia-greeter` managed by `greetd`.
- **Session Enumeration:** `noctalia-greeter` dynamically queries `XDG_DATA_DIRS` populated with sessions declared in `services.displayManager.sessionPackages`.
  - `programs.niri` contributes `niri.desktop`.
  - `programs.ryoku` contributes `ryoku-hyprland.desktop` (`Hyprland (Ryoku)`).
- **Auto-login Behavior:** Currently, `modules/niri.nix` specifies `services.greetd.settings.initial_session`, which automatically logs into `niri-session` on cold boot. To enable direct session selection upon booting, `autoLogin` must be made optional or disabled, allowing `noctalia-greeter` to present the session picker immediately.

### 2.3 Modular NixOS Integration
- New module `modules/ryoku.nix` defining option `workstation.ryoku.enable`.
- Integration into `devices/desktop/huskynix/default.nix` via `workstation.ryoku.enable = true;`.
- Binary cache configured for Ryoku packages (`https://ryotunes.cachix.org`) to prevent unnecessary local compilation of components.

---

## 3. Scope & Boundaries
- In scope:
  - Adding `ryoku` flake input in `flake.nix`.
  - Adding `modules/ryoku.nix` declaring `workstation.ryoku`.
  - Making auto-login configurable in `modules/niri.nix` to expose the session manager.
  - Enabling `workstation.ryoku.enable = true;` on `huskynix`.
  - Verifying flake evaluation, session desktop generation, and build readiness.
- Out of scope:
  - Modifying Niri keybindings or Niri layout configs.
  - Altering server profiles (`pugnix`).
