# 🐺 huskynix: desktop workstation

[English](#english) | [Español](#español)

---

## English

### ⚙️ Stack

- **Architecture:** `x86_64-linux` on `nixos-unstable`.
- **Desktop:** [Ryoku](https://github.com/aethctl/Ryoku-on-NixOS) on the niri compositor (`ryoku-niri` session), started from SDDM with the Ryoku theme. Ryoku writes its own configs under `~/.config` on every activation; Home Manager only owns the files Ryoku leaves alone (`kitty/user.conf`, ghostty's `config`, qt5ct, ...).
- **Greeter:** SDDM on a weston kiosk with a software cursor, plus fingerprint login. See [`modules/nixos/desktop/greeter`](../../modules/nixos/desktop/greeter/default.nix) for why each fix exists. Which monitors light up at login is set by `husky.desktop.greeter.outputs` in this host.
- **GPU:** AMD iGPU + NVIDIA dGPU with PRIME offload (`PCI:22:0:0` / `PCI:1:0:0`).
- **Boot:** UEFI Secure Boot through [Lanzaboote](https://github.com/nix-community/lanzaboote) (`sbctl`), Plymouth, latest kernel.
- **Also on:** Steam/Heroic/gamemode (`husky.desktop.gaming`), libvirt + Docker, declarative Flatpaks, CS9711 fingerprint reader, binfmt for `aarch64-linux` (builds pugnix's image).

### 🚀 Installation

#### 1. Install

Boot a NixOS live USB, partition (EFI + Btrfs root) and mount on `/mnt`, then:

```bash
nixos-generate-config --root /mnt
git clone https://github.com/JampyVi98/huskyos.git /mnt/home/jampyvi/nixos
cp /mnt/etc/nixos/hardware-configuration.nix /mnt/home/jampyvi/nixos/hosts/huskynix/

nixos-install --flake /mnt/home/jampyvi/nixos#huskynix
nixos-enter --root /mnt -c 'passwd jampyvi; chown -R jampyvi:users /home/jampyvi/nixos'
reboot
```

The flake has to live at `~/nixos`: `programs.nh.flake` and Ryoku's `updateFlake` both point there.

#### 2. Secure Boot (Lanzaboote)

1. In the UEFI firmware, put Secure Boot in **Setup Mode** (clear the factory PK/KEK).
2. From NixOS:

```bash
sudo sbctl create-keys
sudo chattr -i /sys/firmware/efi/efivars/{PK,KEK,db}* 2>/dev/null || true
sudo sbctl enroll-keys --microsoft
```

3. Reboot and set Secure Boot back to **Enabled**.

#### 3. Rebuild

```bash
nos   # nh os switch
```

---

## Español

### ⚙️ Stack

- **Arquitectura:** `x86_64-linux` sobre `nixos-unstable`.
- **Escritorio:** [Ryoku](https://github.com/aethctl/Ryoku-on-NixOS) sobre el compositor niri (sesión `ryoku-niri`), lanzado desde SDDM con el tema de Ryoku. Ryoku escribe su propia config en `~/.config` en cada activación; Home Manager solo maneja los archivos que Ryoku no toca (`kitty/user.conf`, el `config` de ghostty, qt5ct, ...).
- **Greeter:** SDDM sobre un kiosk de weston con cursor por software, más login con huella. En [`modules/nixos/desktop/greeter`](../../modules/nixos/desktop/greeter/default.nix) está explicado por qué existe cada arreglo. Qué monitores se encienden en el login lo define `husky.desktop.greeter.outputs` en este host.
- **GPU:** iGPU AMD + dGPU NVIDIA con PRIME offload (`PCI:22:0:0` / `PCI:1:0:0`).
- **Arranque:** UEFI Secure Boot con [Lanzaboote](https://github.com/nix-community/lanzaboote) (`sbctl`), Plymouth, kernel más reciente.
- **Además:** Steam/Heroic/gamemode (`husky.desktop.gaming`), libvirt + Docker, Flatpaks declarativos, lector de huella CS9711, binfmt para `aarch64-linux` (genera la imagen de pugnix).

### 🚀 Instalación

#### 1. Instalar

Arranca un USB live de NixOS, particiona (EFI + raíz Btrfs) y monta en `/mnt`; luego:

```bash
nixos-generate-config --root /mnt
git clone https://github.com/JampyVi98/huskyos.git /mnt/home/jampyvi/nixos
cp /mnt/etc/nixos/hardware-configuration.nix /mnt/home/jampyvi/nixos/hosts/huskynix/

nixos-install --flake /mnt/home/jampyvi/nixos#huskynix
nixos-enter --root /mnt -c 'passwd jampyvi; chown -R jampyvi:users /home/jampyvi/nixos'
reboot
```

El flake tiene que vivir en `~/nixos`: `programs.nh.flake` y el `updateFlake` de Ryoku apuntan ahí.

#### 2. Secure Boot (Lanzaboote)

1. En el firmware UEFI, pon Secure Boot en **Setup Mode** (borra las llaves PK/KEK de fábrica).
2. Desde NixOS:

```bash
sudo sbctl create-keys
sudo chattr -i /sys/firmware/efi/efivars/{PK,KEK,db}* 2>/dev/null || true
sudo sbctl enroll-keys --microsoft
```

3. Reinicia y vuelve a poner Secure Boot en **Enabled**.

#### 3. Reconstruir

```bash
nos   # nh os switch
```
