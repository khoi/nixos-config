# nixos-config

This flake defines `devvm`, an x86_64-linux NixOS VM on Proxmox. The flake owns the system, the `khoi` home configuration through home-manager, and the disk layout through disko. Per-project toolchains live in each project's own `devShell`, loaded by nix-direnv.

The layout follows the `#standard` template of [Misterio77/nix-starter-configs](https://github.com/Misterio77/nix-starter-configs). The one structural difference is home-manager: it runs as a NixOS module inside `nixos/configuration.nix`, so `flake.nix` has no `homeConfigurations` output.

| Path | Contents |
|---|---|
| `flake.nix` | Inputs and outputs: the `devvm` system, overlays, packages, modules, and the `nixfmt-tree` formatter |
| `nixos/configuration.nix` | System configuration for `devvm` |
| `nixos/hardware-configuration.nix` | Machine-specific settings, regenerated at install time |
| `nixos/disko.nix` | Partition layout for `/dev/sda` |
| `home-manager/home.nix` | Home-manager configuration for `khoi` |
| `overlays/default.nix` | `additions`, `modifications`, and `unstable-packages`, which exposes `pkgs.unstablePkgs` |
| `pkgs/default.nix` | Custom packages, built with `nix build .#<name>` |
| `modules/nixos/default.nix` | Reusable NixOS modules, exported as `nixosModules` |
| `modules/home-manager/default.nix` | Reusable home-manager modules, exported as `homeManagerModules` |

## Install devvm

nixos-anywhere boots the installer over SSH, partitions `/dev/sda` with `nixos/disko.nix`, and installs the system. It erases the whole disk.

Prerequisites:

- Nix with flakes on the machine that runs the install.
- A Proxmox VM whose disk sits on a SCSI controller, so the guest sees it as `/dev/sda`. A VirtIO Block disk appears as `/dev/vda` and does not match `nixos/disko.nix`.
- `flake.lock` committed. Run `nix flake lock` once if the file is missing.

Steps:

1. Boot the VM from the NixOS minimal ISO.
2. Turn off Secure Boot in the VM firmware. This applies to OVMF (UEFI) VMs only; SeaBIOS VMs have no Secure Boot.
3. In the VM console, set a root password with `sudo passwd root`, then read the VM address with `ip -brief addr`.
4. From this repository, run the install and enter the root password when prompted:

   ```sh
   nix run github:nix-community/nixos-anywhere -- \
     --generate-hardware-config nixos-generate-config ./nixos/hardware-configuration.nix \
     --flake .#devvm \
     --target-host root@<ip>
   ```

   `--generate-hardware-config` runs `nixos-generate-config --show-hardware-config --no-filesystems` on the VM and overwrites `nixos/hardware-configuration.nix` with the result. disko owns the filesystems, so the generated file has none. On a machine that cannot build x86_64-linux, such as an Apple Silicon Mac, nixos-anywhere builds the system on the target.

5. Commit the regenerated `nixos/hardware-configuration.nix`.
6. After the VM reboots, sign in as `khoi` with the SSH key in `nixos/configuration.nix`. Root has no password and no key on the installed system, and SSH refuses root logins.

## Update devvm

Apply changes from this repository:

```sh
nixos-rebuild switch --flake .#devvm --target-host khoi@<ip> --sudo
```

On macOS, `nixos-rebuild` is not installed by default, and the Mac cannot build the system. Run it through `nix run` and build on the VM:

```sh
nix run nixpkgs#nixos-rebuild-ng -- switch --flake .#devvm --target-host khoi@<ip> --build-host khoi@<ip> --sudo
```

`--sudo` works without a password because srvos sets `security.sudo.wheelNeedsPassword = false` and `khoi` is in `wheel`.

## Maintenance

- Update all inputs with `nix flake update`, then commit `flake.lock`.
- Format every Nix file with `nix fmt`.
