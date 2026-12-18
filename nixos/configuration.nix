{ inputs, pkgs, ... }:
{
  imports = [
    inputs.disko.nixosModules.disko
    inputs.srvos.nixosModules.server
    inputs.home-manager.nixosModules.home-manager
    ./hardware-configuration.nix
    ./disko.nix
  ];

  nixpkgs.overlays = [
    (final: _prev: {
      unstable = inputs.nixpkgs-unstable.legacyPackages.${final.stdenv.hostPlatform.system};
    })
  ];

  boot.loader.grub = {
    efiSupport = true;
    efiInstallAsRemovable = true;
  };

  networking.hostName = "devvm";

  services.qemuGuest.enable = true;
  programs.nix-ld.enable = true;
  programs.fish.enable = true;

  users.users.khoi = {
    isNormalUser = true;
    extraGroups = [ "wheel" ];
    shell = pkgs.fish;
    openssh.authorizedKeys.keyFiles = [ inputs.github-keys ];
    openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIIclTKSJwDZcHbd4T9JnYok6DoavCrCRsCa1xQ1mVIPs Cubicle minim5"
    ];
  };

  services.openssh.settings.PermitRootLogin = "no";

  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    users.khoi = import ../home-manager/home.nix;
  };

  system.stateVersion = "26.05";
}
