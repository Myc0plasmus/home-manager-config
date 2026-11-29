
{ pkgs, ... }:

{
  home.packages = [
    #shells
    pkgs.nethogs
    pkgs.man-db
    pkgs.man-pages
    pkgs.porsmo
  ];

  programs.nushell = {
    enable = true;

    settings = {
      show_banner = false;

      # History
      history = {
        file_format = "sqlite";
        max_size = 100000;
        sync_on_enter = true;
      };

      # Tab completion
      completions = {
        case_sensitive = false;
        quick = true;
        partial = true;
        algorithm = "fuzzy";
        sort = "smart";
      };

      # External command completion
      completions.external = {
        enable = true;
        max_results = 100;
      };
    };

    extraConfig = ''
      # -----------------------------------------
      # Custom prompt
      # -----------------------------------------

      $env.PROMPT_COMMAND = {||
        let username = ($env.USER? | default "user")
        let current_path = $env.PWD

        let short_path = if ($current_path | str starts-with $nu.home-dir) {
          $current_path | str replace $nu.home-dir "~"
        } else {
          $current_path
        }

        let red = (ansi -e '38;2;176;4;4m')
        let white = (ansi white)
        let reset = (ansi reset)

        $"($white)[($username):($red)($short_path)($white)]($reset)"
      }

      $env.PROMPT_INDICATOR = "$ "
      $env.PROMPT_INDICATOR_VI_INSERT = "$ "
      $env.PROMPT_INDICATOR_VI_NORMAL = "$ "
      $env.PROMPT_MULTILINE_INDICATOR = "::: "

      # -----------------------------------------
      # History-based autosuggestions
      # -----------------------------------------

      $env.config = ($env.config | upsert
        color_config
        (($env.config.color_config | upsert
          hints "dark_gray"
        ))
      )
    '';
  };
}

