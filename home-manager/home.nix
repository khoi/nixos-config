{ inputs, pkgs, ... }:
let
  llm-agents = inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system};
in
{
  imports = [ inputs.rex.homeManagerModules.default ];

  home.packages = with pkgs; [
    ripgrep
    fd
    jq
    bat
    eza
    gh
    lazygit
    tealdeer
    ncdu
    btop
    unstable.neovim
    llm-agents.claude-code
    llm-agents.codex
  ];

  programs.git = {
    enable = true;
    settings = {
      user = {
        name = "khoi";
        email = "6994441+khoi@users.noreply.github.com";
      };
      push = {
        default = "current";
        autoSetupRemote = true;
      };
      pull.ff = "only";
      merge = {
        ff = "only";
        conflictStyle = "zdiff3";
      };
      rebase = {
        autoSquash = true;
        autoStash = true;
      };
      rerere = {
        enabled = true;
        autoUpdate = true;
      };
    };
  };

  programs.fish.enable = true;
  programs.fzf.enable = true;
  programs.zoxide.enable = true;

  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
  };

  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;
  };
  programs.rex.enable = true;

  home.stateVersion = "26.05";
}
