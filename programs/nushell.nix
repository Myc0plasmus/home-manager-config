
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

          let reset = (ansi reset)
          let white = (ansi white)
          let white_bold = (ansi -e {fg: white, attr: bold})
          let red = (ansi -e {fg: "#B00404"})

          $"($reset)($white)[($white_bold)($username)($reset)($white):($red)($short_path)($reset)($white)]($reset)"
      }
      # -----------------------------------------
      # Custom right-prompt
      # -----------------------------------------
      $env.PROMPT_COMMAND_RIGHT = {||
        let branch_result = (^git rev-parse --abbrev-ref HEAD | complete)

        if $branch_result.exit_code != 0 {
          ""
        } else {
          let branch = ($branch_result.stdout | str trim)
          let status_result = (^git status --porcelain | complete)

          let dirty = (
            $status_result.exit_code == 0 and
            not ($status_result.stdout | str trim | is-empty)
          )

          let orange = (ansi -e {fg: "#FFA500", attr: bold})
          let red = (ansi -e {fg: "#B00404", attr: bold})
          let reset = (ansi reset)

          let marker = if $dirty { $"($red)*" } else { "" }

          $"($orange)($branch)($marker)($reset)   "
        }
      }

      $env.PROMPT_INDICATOR = $"(ansi white)$ (ansi reset)"
      $env.PROMPT_INDICATOR_VI_INSERT = $"(ansi white)$ (ansi reset)"
      $env.PROMPT_INDICATOR_VI_NORMAL = $"(ansi white)$ (ansi reset)"
      $env.PROMPT_MULTILINE_INDICATOR = $"(ansi white)::: (ansi reset)"

      # -----------------------------------------
      # History-based autosuggestions
      # -----------------------------------------

      $env.config = ($env.config | upsert
        color_config
        (($env.config.color_config | upsert
          hints "dark_gray"
        ))
      )

      # Command highlighting
      $env.config.highlight_resolved_externals = true
      $env.config.color_config.shape_external = "white"
      $env.config.color_config.shape_external_resolved = "#B00404"

      # Nushell commands and built-ins
      $env.config.color_config.shape_internalcall = "#B00404"

      # Paths
      $env.config.color_config.shape_filepath = {
          fg: "#FFA500"
      }
      $env.config.color_config.shape_directory = {
          fg: "#FFA500"
      }

      # Arguments and strings
      $env.config.color_config.shape_literal = "cyan"
      $env.config.color_config.shape_string = "green"

      # Arguments to external commands
      $env.config.color_config.shape_externalarg = "cyan"

      # Flags
      $env.config.color_config.shape_flag = "white"
    '';
  };
}

