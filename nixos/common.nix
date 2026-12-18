{ inputs, pkgs, ... }:
{
  imports = [ inputs.home-manager.nixosModules.home-manager ];

  nixpkgs.overlays = [
    (final: _prev: {
      unstable = inputs.nixpkgs-unstable.legacyPackages.${final.stdenv.hostPlatform.system};
    })
  ];

  nix.settings = {
    extra-substituters = [ "https://cache.numtide.com" ];
    extra-trusted-public-keys = [
      "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
    ];
  };

  services.tailscale.enable = true;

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
    extraSpecialArgs = { inherit inputs; };
    users.khoi = import ../home-manager/home.nix;
  };
}
