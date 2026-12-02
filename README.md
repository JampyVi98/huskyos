# ❄️ HuskyOS

_NixOS + Home Manager flake for a [Ryoku](https://github.com/aethctl/Ryoku-on-NixOS) desktop and a Raspberry Pi homelab._

[![check](https://github.com/JampyVi98/huskyos/actions/workflows/check.yml/badge.svg)](https://github.com/JampyVi98/huskyos/actions/workflows/check.yml)

[English](#english) | [Español](#español)

---

## English

### 🖥️ Hosts

| Host | Role | Architecture | Channel | Guide |
| :--- | :--- | :--- | :--- | :--- |
| **huskynix** | Desktop workstation (Ryoku on niri) | `x86_64-linux` | `nixos-unstable` | [hosts/huskynix](hosts/huskynix/README.md) |
| **pugnix** | Headless Raspberry Pi (Pi-hole, Hermes agent) | `aarch64-linux` | `nixos-26.05` | [hosts/pugnix](hosts/pugnix/README.md) |

### 🌟 Highlights

- **Desktop:** [Ryoku](https://github.com/aethctl/Ryoku-on-NixOS) owns the session (shell, theming, palette, niri config). The repo only adds what Ryoku leaves open: the SDDM greeter fixes, Home Manager overrides through the `user.*` include files Ryoku never rewrites, and the apps.
- **Secure Boot:** [Lanzaboote](https://github.com/nix-community/lanzaboote) with keys managed by `sbctl`.
- **One builder for every host:** `hosts/default.nix` names each `nixosConfiguration` after its hostname, so `nh os switch` and Ryoku's updater always find the right host.
- **Checked on every push:** alejandra, deadnix and statix run as pre-commit hooks and in CI, and every host is evaluated on its own architecture.

### 📁 Layout

```text
.
├── flake.nix              # inputs only; outputs come from flake/ and hosts/ (flake-parts)
├── flake/
│   ├── pkgs/              # own packages: .#<name> and pkgs.husky.<name>
│   ├── git-hooks.nix      # pre-commit: alejandra, deadnix, statix
│   └── shell.nix          # dev shell (direnv) and `nix fmt`
├── hosts/
│   ├── default.nix        # mkHost: host + core + Home Manager profile
│   ├── huskynix/          # desktop: hardware, toggles, README
│   └── pugnix/            # Raspberry Pi: toggles, README
├── modules/nixos/
│   ├── core/              # every host: nix + nh, locale, user, networking, zram
│   ├── desktop/           # husky.desktop.*: baseline, boot, Ryoku, greeter, gaming, packages
│   ├── hardware/          # imported per host: amd, nvidia, fingerprint, mounts
│   ├── server/            # husky.server.*: headless baseline
│   └── services/          # husky.services.*: ssh, virtualization, pihole
└── home/
    ├── profiles/          # desktop.nix, server.nix: what each host's user imports
    ├── desktop/           # session, xdg, qt, gtk, cursor
    ├── editors/ programs/ services/ shell/
```

**Adding things:** a setting every machine needs goes in `modules/nixos/core`. Anything else goes in a module behind a `husky.*` option, and the host turns it on. Hardware modules have no option; a host imports the ones it has.

### ⚡ Commands

| Alias / command | What it does |
| :--- | :--- |
| `nos` | `nh os switch`: rebuild and switch this machine |
| `npu` | `nh os switch --update`: update `flake.lock`, then rebuild |
| `nrp` | Rebuild and deploy `pugnix` over SSH |
| `cleanup` | `nh clean all --keep-since 3d` (a weekly `nh clean` timer runs anyway) |
| `nix build .#pugnix-image` | Build the Pi's SD card image (binfmt emulation on huskynix) |
| `nix develop` / `direnv allow` | Dev shell; installs the pre-commit hooks |
| `nix fmt` | Format the tree with alejandra |

### 🙏 Acknowledgements

- [raexera/yuki](https://github.com/raexera/yuki): flake-parts layout, `flake/`, `hosts/`, dev tooling
- [nuclear-gumbo/nixos](https://github.com/nuclear-gumbo/nixos): opt-in modules toggled per host
- [epic9491/nixos](https://github.com/epic9491/nixos)
- [aethctl/Ryoku-on-NixOS](https://github.com/aethctl/Ryoku-on-NixOS)

---

## Español

### 🖥️ Equipos

| Host | Rol | Arquitectura | Canal | Guía |
| :--- | :--- | :--- | :--- | :--- |
| **huskynix** | PC de escritorio (Ryoku sobre niri) | `x86_64-linux` | `nixos-unstable` | [hosts/huskynix](hosts/huskynix/README.md) |
| **pugnix** | Raspberry Pi sin pantalla (Pi-hole, agente Hermes) | `aarch64-linux` | `nixos-26.05` | [hosts/pugnix](hosts/pugnix/README.md) |

### 🌟 Lo destacado

- **Escritorio:** [Ryoku](https://github.com/aethctl/Ryoku-on-NixOS) maneja la sesión (shell, temas, paleta, config de niri). El repo solo añade lo que Ryoku deja abierto: los arreglos del greeter SDDM, los overrides de Home Manager a través de los archivos `user.*` que Ryoku nunca reescribe, y las aplicaciones.
- **Secure Boot:** [Lanzaboote](https://github.com/nix-community/lanzaboote) con llaves gestionadas por `sbctl`.
- **Un solo constructor para todos los hosts:** `hosts/default.nix` nombra cada `nixosConfiguration` igual que su hostname, así `nh os switch` y el actualizador de Ryoku siempre encuentran el host correcto.
- **Revisado en cada push:** alejandra, deadnix y statix corren como hooks de pre-commit y en CI, y cada host se evalúa en su propia arquitectura.

### 📁 Estructura

```text
.
├── flake.nix              # solo inputs; los outputs vienen de flake/ y hosts/ (flake-parts)
├── flake/
│   ├── pkgs/              # paquetes propios: .#<nombre> y pkgs.husky.<nombre>
│   ├── git-hooks.nix      # pre-commit: alejandra, deadnix, statix
│   └── shell.nix          # dev shell (direnv) y `nix fmt`
├── hosts/
│   ├── default.nix        # mkHost: host + core + perfil de Home Manager
│   ├── huskynix/          # escritorio: hardware, opciones, README
│   └── pugnix/            # Raspberry Pi: opciones, README
├── modules/nixos/
│   ├── core/              # todos los hosts: nix + nh, idioma, usuario, red, zram
│   ├── desktop/           # husky.desktop.*: base, arranque, Ryoku, greeter, juegos, paquetes
│   ├── hardware/          # se importan por host: amd, nvidia, huella, montajes
│   ├── server/            # husky.server.*: base para servidor
│   └── services/          # husky.services.*: ssh, virtualización, pihole
└── home/
    ├── profiles/          # desktop.nix, server.nix: lo que importa el usuario de cada host
    ├── desktop/           # sesión, xdg, qt, gtk, cursor
    ├── editors/ programs/ services/ shell/
```

**Cómo añadir cosas:** lo que todas las máquinas necesitan va en `modules/nixos/core`. Todo lo demás va en un módulo detrás de una opción `husky.*`, y el host la activa. Los módulos de hardware no tienen opción: cada host importa los que tiene.

### ⚡ Comandos

| Alias / comando | Qué hace |
| :--- | :--- |
| `nos` | `nh os switch`: reconstruye y aplica en esta máquina |
| `npu` | `nh os switch --update`: actualiza `flake.lock` y reconstruye |
| `nrp` | Reconstruye y despliega `pugnix` por SSH |
| `cleanup` | `nh clean all --keep-since 3d` (igual corre un timer semanal de `nh clean`) |
| `nix build .#pugnix-image` | Genera la imagen SD de la Pi (emulación binfmt en huskynix) |
| `nix develop` / `direnv allow` | Dev shell; instala los hooks de pre-commit |
| `nix fmt` | Formatea el árbol con alejandra |

### 🙏 Agradecimientos

- [raexera/yuki](https://github.com/raexera/yuki): estructura con flake-parts, `flake/`, `hosts/`, herramientas de desarrollo
- [nuclear-gumbo/nixos](https://github.com/nuclear-gumbo/nixos): módulos opcionales activados por host
- [epic9491/nixos](https://github.com/epic9491/nixos)
- [aethctl/Ryoku-on-NixOS](https://github.com/aethctl/Ryoku-on-NixOS)
