# nixos-config

This flake defines my NixOS machines. `bisko` is an x86_64-linux NixOS VM on Proxmox. The flake sets up each system, the `khoi` home configuration through home-manager, and the disk layout through disko. Per-project toolchains live in each project's own `devShell`, loaded by nix-direnv.

| Path | Contents |
|---|---|
| `flake.nix` | Inputs, the machine list, and the `nixfmt-tree` formatter |
| `nixos/common.nix` | System settings every machine shares |
| `hosts/<name>/default.nix` | Settings for one machine |
| `hosts/<name>/hardware-configuration.nix` | Hardware settings, generated at install time |
| `hosts/<name>/disko.nix` | Partition layout |
| `home-manager/home.nix` | Home configuration for `khoi`, shared by every machine |

Each machine's hostname is its name in the `flake.nix` machine list.

## Install bisko

The install erases the whole disk. The VM disk must sit on a SCSI controller so the guest sees it as `/dev/sda`.

1. Boot the VM from the NixOS minimal ISO.
2. Turn off Secure Boot in the VM firmware. This applies to OVMF (UEFI) VMs only.
3. In the VM console, set a root password with `sudo passwd root`, then read the VM address with `ip -brief addr`.
4. From this repository, run the install and enter the root password when prompted:

   ```sh
   nix run github:nix-community/nixos-anywhere -- \
     --generate-hardware-config nixos-generate-config ./hosts/bisko/hardware-configuration.nix \
     --flake .#bisko \
     --target-host root@<ip>
   ```

5. Commit the regenerated `hosts/bisko/hardware-configuration.nix`.
6. After the VM reboots, sign in as `khoi`. Root cannot log in.

## Update a machine

```sh
nixos-rebuild switch --flake .#<name> --target-host khoi@<ip> --sudo
```

On macOS, run `nixos-rebuild` through `nix run` and build on the VM:

```sh
nix run nixpkgs#nixos-rebuild-ng -- switch --flake .#<name> --target-host khoi@<ip> --build-host khoi@<ip> --sudo
```

## Add a machine

1. Create `hosts/<name>/default.nix` that imports `../../nixos/common.nix`, plus its own `disko.nix` and a placeholder `hardware-configuration.nix`. Copy `hosts/bisko` as a starting point.
2. Add `<name>` to the list in `nixosConfigurations` in `flake.nix`.
3. Install it with the steps above, using `.#<name>` and its own `hosts/<name>/hardware-configuration.nix` path.

## SSH keys

`khoi` accepts every key listed at `https://github.com/khoi.keys`. `flake.lock` pins the GitHub list. After adding or removing a key on GitHub, refresh the pin and update each machine:

```sh
nix flake update github-keys
```
