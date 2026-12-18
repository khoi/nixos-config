# nixos-config

This flake defines `devvm`, an x86_64-linux NixOS VM on Proxmox. It sets up the system, the `khoi` home configuration through home-manager, and the disk layout through disko. Per-project toolchains live in each project's own `devShell`, loaded by nix-direnv.

| Path | Contents |
|---|---|
| `flake.nix` | Inputs, the `devvm` system, and the `nixfmt-tree` formatter |
| `nixos/configuration.nix` | System configuration |
| `nixos/hardware-configuration.nix` | Hardware settings, generated at install time |
| `nixos/disko.nix` | Partition layout for `/dev/sda` |
| `home-manager/home.nix` | Home configuration for `khoi` |

## Install devvm

The install erases the whole disk. The VM disk must sit on a SCSI controller so the guest sees it as `/dev/sda`.

1. Boot the VM from the NixOS minimal ISO.
2. Turn off Secure Boot in the VM firmware. This applies to OVMF (UEFI) VMs only.
3. In the VM console, set a root password with `sudo passwd root`, then read the VM address with `ip -brief addr`.
4. From this repository, run the install and enter the root password when prompted:

   ```sh
   nix run github:nix-community/nixos-anywhere -- \
     --generate-hardware-config nixos-generate-config ./nixos/hardware-configuration.nix \
     --flake .#devvm \
     --target-host root@<ip>
   ```

5. Commit the regenerated `nixos/hardware-configuration.nix`.
6. After the VM reboots, sign in as `khoi`. Root cannot log in.

## Update devvm

```sh
nixos-rebuild switch --flake .#devvm --target-host khoi@<ip> --sudo
```

On macOS, run `nixos-rebuild` through `nix run` and build on the VM:

```sh
nix run nixpkgs#nixos-rebuild-ng -- switch --flake .#devvm --target-host khoi@<ip> --build-host khoi@<ip> --sudo
```

## SSH keys

`khoi` accepts every key listed at `https://github.com/khoi.keys`, plus the minim5 key in `nixos/configuration.nix`. `flake.lock` pins the GitHub list. After adding or removing a key on GitHub, refresh the pin and update the VM:

```sh
nix flake update github-keys
```
