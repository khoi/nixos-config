# nixos-config

This flake defines `devvm`, an x86_64-linux NixOS VM on Proxmox. The flake owns the system, the `khoi` home configuration through home-manager, and the disk layout through disko. Per-project toolchains live in each project's own `devShell`, loaded by nix-direnv.

| Path | Contents |
|---|---|
| `flake.nix` | Inputs, the `devvm` system, and the `nixfmt-tree` formatter |
| `hosts/devvm/default.nix` | System configuration for `devvm` |
| `hosts/devvm/disko.nix` | Partition layout for `/dev/sda` |
| `home/khoi.nix` | Home-manager configuration for `khoi` |

## Install devvm

nixos-anywhere boots the installer over SSH, partitions `/dev/sda` with `hosts/devvm/disko.nix`, and installs the system. It erases the whole disk.

Prerequisites:

- Nix with flakes on the machine that runs the install.
- A Proxmox VM whose disk sits on a SCSI controller, so the guest sees it as `/dev/sda`. A VirtIO Block disk appears as `/dev/vda` and does not match `hosts/devvm/disko.nix`.
- `flake.lock` committed. Run `nix flake lock` once if the file is missing.

Steps:

1. Boot the VM from the NixOS minimal ISO.
2. Turn off Secure Boot in the VM firmware. This applies to OVMF (UEFI) VMs only; SeaBIOS VMs have no Secure Boot.
3. In the VM console, set a root password with `sudo passwd root`, then read the VM address with `ip -brief addr`.
4. From this repository, run the install and enter the root password when prompted:

   ```sh
   nix run github:nix-community/nixos-anywhere -- --flake .#devvm root@<ip>
   ```

   On a machine that cannot build x86_64-linux, such as an Apple Silicon Mac, nixos-anywhere builds the system on the target instead.

5. After the VM reboots, sign in as `khoi` with the SSH key in `hosts/devvm/default.nix`. Root has no password and no key on the installed system.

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
