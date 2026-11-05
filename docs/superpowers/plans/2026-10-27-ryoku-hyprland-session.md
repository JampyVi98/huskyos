# Dual-Session Workstation (Nixtalia & Ryoku-Hyprland) Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Enable a dual-session Wayland workstation configuration allowing the user to seamlessly choose between Nixtalia (Niri + Noctalia Shell) and Ryoku (Hyprland backend) directly from the Noctalia Greeter login screen.

**Architecture:** Integrate the `aethctl/Ryoku-on-NixOS` flake input and expose it through a modular NixOS workstation module (`modules/ryoku.nix`). Make `greetd` auto-login configurable in `modules/niri.nix` so `noctalia-greeter` displays on startup, enumerating both `niri.desktop` and `ryoku-hyprland.desktop` from `sessionPackages`. Maintain strict isolation between `~/.config/niri/` and `~/.config/hypr/`.

**Tech Stack:** NixOS Flakes, Niri compositor, Hyprland compositor, Noctalia Greeter, greetd, Ryoku Desktop, Cachix.

**Spec:** docs/superpowers/specs/2026-10-27-ryoku-hyprland-session-spec.md

## Global Constraints

- Never add "Co-Authored-By" or AI attribution to git commits; use conventional commits only.
- Strict isolation: Do not touch or overwrite `~/.config/niri/` (`config.desktop.kdl`, `config.laptop.kdl`, `noctalia.kdl`).
- Keep Ryoku on Hyprland backend (`programs.ryoku.defaultCompositor = "hyprland"`) to prevent compositor configuration conflicts.
- Retain binary cache `https://ryotunes.cachix.org` to avoid compiling Qt/C++ components from source.
- Preserve host-level shell (`zsh`) and browser settings without forcing Ryoku defaults.

---

### Task 1: Flake Input Integration & Lockfile Update

**Files:**
- Modify: `flake.nix:24-26`
- Modify: `flake.lock`

**Interfaces:**
- Consumes: `github:aethctl/Ryoku-on-NixOS`
- Produces: `inputs.ryoku` accessible to downstream NixOS modules

- [ ] **Step 1: Add Ryoku input to `flake.nix`**

In `flake.nix`, declare `ryoku` input under `inputs`:

```nix
    ryoku = {
      url = "github:aethctl/Ryoku-on-NixOS";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };
```

- [ ] **Step 2: Update flake lock for Ryoku**

Run:
```bash
nix flake lock --update-input ryoku
```
Expected: `flake.lock` adds locked entry for `ryoku` and any unshared dependencies.

- [ ] **Step 3: Verify flake metadata**

Run:
```bash
nix flake metadata
```
Expected: PASS, showing `ryoku` among resolved inputs.

- [ ] **Step 4: Commit**

```bash
git add flake.nix flake.lock
git commit -m "build(flake): add Ryoku flake input"
```

---

### Task 2: Configurable Greetd Auto-Login in Niri Module

**Files:**
- Modify: `modules/niri.nix:14-16,56-62`

**Interfaces:**
- Consumes: `config.workstation.niri.autoLogin`
- Produces: Conditional `services.greetd.settings.initial_session` allowing `noctalia-greeter` to present session choices on boot

- [ ] **Step 1: Declare `autoLogin` option in `modules/niri.nix`**

In `modules/niri.nix`, update options block:

```nix
  options.workstation.niri = {
    enable = lib.mkEnableOption "Niri-based workstation environment with Noctalia Shell";
    autoLogin = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Whether to automatically log in to Niri on boot without showing the greeter";
    };
  };
```

- [ ] **Step 2: Make `initial_session` conditional on `cfg.autoLogin`**

In `modules/niri.nix`, wrap `initial_session`:

```nix
    services.greetd.settings.initial_session = lib.mkIf cfg.autoLogin {
      command = "${config.programs.niri.package}/bin/niri-session";
      user = "jampyvi";
    };
```

- [ ] **Step 3: Test evaluation on huskynix**

Run:
```bash
nix eval .#nixosConfigurations.huskynix.config.services.greetd.settings.default_session.command
```
Expected: Evaluates successfully to string starting with noctalia-greeter-session launcher.

- [ ] **Step 4: Commit**

```bash
git add modules/niri.nix
git commit -m "refactor(niri): make greetd auto-login configurable"
```

---

### Task 3: Ryoku Desktop Workstation Module

**Files:**
- Create: `modules/ryoku.nix`
- Modify: `devices/desktop/huskynix/default.nix:23,48`

**Interfaces:**
- Consumes: `inputs.ryoku.nixosModules.default`, `config.workstation.ryoku.enable`
- Produces: Declarative `workstation.ryoku.enable` option that enables Ryoku on Hyprland backend

- [ ] **Step 1: Create `modules/ryoku.nix`**

Create `modules/ryoku.nix` with the following content:

```nix
{
  config,
  lib,
  pkgs,
  inputs,
  ...
}: let
  cfg = config.workstation.ryoku;
in {
  imports = [
    inputs.ryoku.nixosModules.default
  ];

  options.workstation.ryoku = {
    enable = lib.mkEnableOption "Ryoku desktop environment on Hyprland";
  };

  config = lib.mkIf cfg.enable {
    programs.ryoku = {
      enable = true;
      upstreamPackages.enable = false;
      binaryCache.enable = true;
      defaultCompositor = "hyprland";
      browser = null;
      shell = "zsh";
    };
  };
}
```

- [ ] **Step 2: Import and enable `workstation.ryoku` in `huskynix`**

In `devices/desktop/huskynix/default.nix`:
Under `imports`, add:
```nix
    ../../../modules/ryoku.nix # <-- ryoku environment
```
Under `workstation`, add:
```nix
    ryoku.enable = true;
```

- [ ] **Step 3: Validate syntax and option evaluation**

Run:
```bash
nix eval .#nixosConfigurations.huskynix.config.programs.ryoku.enable
```
Expected: `true`

- [ ] **Step 4: Commit**

```bash
git add modules/ryoku.nix devices/desktop/huskynix/default.nix
git commit -m "feat(desktop): add Ryoku Hyprland workstation module to huskynix"
```

---

### Task 4: End-to-End System Evaluation & Session Registration Verification

**Files:**
- Verify: `nixosConfigurations.huskynix.config.services.displayManager.sessionPackages`
- Verify: `nixosConfigurations.huskynix.config.system.build.toplevel`

**Interfaces:**
- Consumes: Complete `huskynix` NixOS configuration
- Produces: Confirmed build dry-run and session desktop verification

- [ ] **Step 1: Verify Wayland session packages contain both Niri and Ryoku Hyprland**

Run:
```bash
nix eval .#nixosConfigurations.huskynix.config.services.displayManager.sessionPackages --apply 'pkgs: builtins.map (p: p.name or p.pname) pkgs'
```
Expected: Output list contains `niri` and `ryoku-hyprland-session`.

- [ ] **Step 2: Run dry-run build of toplevel derivation**

Run:
```bash
nix build .#nixosConfigurations.huskynix.config.system.build.toplevel --dry-run
```
Expected: Lists paths to be built/fetched without evaluation errors.

- [ ] **Step 3: Commit verification and docs**

```bash
git add docs/superpowers/
git commit -m "docs(superpowers): add dual-session specification and implementation plan"
```
