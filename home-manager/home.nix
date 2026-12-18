{ pkgs, ... }:
{
  home.packages = with pkgs; [
    ripgrep
    fd
    jq
    unstablePkgs.neovim
  ];

  programs.git = {
    enable = true;
    settings.user = {
      name = "khoi";
      email = "6994441+khoi@users.noreply.github.com";
    };
  };

  programs.fish.enable = true;

  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
  };

  home.stateVersion = "26.05";
}
