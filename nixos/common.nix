{ inputs, pkgs, ... }:
{
  imports = [ inputs.home-manager.nixosModules.home-manager ];

  nixpkgs.overlays = [
    (final: _prev: {
      unstable = inputs.nixpkgs-unstable.legacyPackages.${final.stdenv.hostPlatform.system};
    })
  ];

  programs.nix-ld.enable = true;
  programs.fish.enable = true;

  users.users.khoi = {
    isNormalUser = true;
    extraGroups = [ "wheel" ];
    shell = pkgs.fish;
    openssh.authorizedKeys.keyFiles = [ inputs.github-keys ];
  };

  services.openssh.settings.PermitRootLogin = "no";

  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    users.khoi = import ../home-manager/home.nix;
  };
}
