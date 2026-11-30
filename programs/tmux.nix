{...}:

{
  programs.tmux = {
    enable = true;

    extraConfig = ''
      set -g allow-passthrough on
    '';

    tmuxinator = {
      enable = true;
      projects = {
        GATTACA = {
          name = "GATTACA"; 
          windows = [
            {
              GATTACA = {
                root = "~/Documents/python/GATTACA-Omnium";
                panes = [ "nix develop" ];
              };
            }
            {
              athena = {};
            }
            {
              athena-sftp = {};
            }
          ];
        };
        nixos = {
          name = "nixos"; 
          root = "~/Documents/nix/home-manager-config";
          windows = [
            {
              nixos = {
                root = "/etc/nixos";
                panes = [ "nvim" ];
              };
            }
            {
              home-manager-config = {
                root = "~/Documents/nix/home-manager-config";
                panes = [ "nvim" ];
              };
            }
            {
              i3-hm-module = {
                root = "~/Documents/nix/i3-hm-module";
                panes = [ "nvim" ];
              };
            }
            {
              nixvim-hm-module = {
                root = "~/Documents/nix/nixvim-hm-module";
                panes = [ "nvim" ];
              };
            }
            {
              flake-mycelium = {
                root = "~/Documents/nix/flake-mycelium";
                panes = [ "nvim" ];
              };
            }

          ];
        };
        uni = {
          name = "uni"; 
          windows = [
            {
              immune_nets = {
                root = "~/Documents/python/immune_nets";
                panes = [ "nix develop" ];
              };
            }
            {
              genetic_data_slayer = {
                root = "~/Documents/rust/geneticDataSlayer";
                panes = [ "nix develop" ];
              };
            }
            {
              biology_of_systems = {
                root = "~/Documents/python/studia/biology_of_systems/random_graph_generation";
                panes = [ "nix develop" ];
              };
            }
            {
              AI = {
                root = "~/Documents/python/studia/AI_in_bioinformatics/breast_cancer_classifier";
                panes = [ "nix develop" ];
              };
            }
            {
              web = {
                root = "~/Documents/JS/todosApp";
              };
            }
            {
              NGS = {};
            }
          ];
        };
      };
    };
  };
}
