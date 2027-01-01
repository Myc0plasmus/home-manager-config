
{ config, pkgs, protoHost, ... }:

{
  home.packages = [
    #shells
    pkgs.nethogs
    pkgs.man-db
    pkgs.man-pages
    pkgs.porsmo
  ];

  stylix.targets = {
    nushell.enable = false;
  };

  programs.carapace = {
    enable = true;
    enableNushellIntegration = true;
  };

  programs.nushell = {
    enable = true;

    loadSessionVariables = true;

    settings = {
      show_banner = false;
      use_kitty_protocol = true;
      edit_mode = "vi";
      buffer_editor = "nvim";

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

      $env.THEME = {
        prompt_text_color: "white"
        prompt_username_color: "white"
        prompt_path_color: "#B00404"
        git_branch_color: "#FFA500"
        git_marker_color: "#B00404"
        filepath_color: "#FFA500"
        string_color: "green"
        resolved_command_color: "#B00404"
        unresolved_command_color: "white"
        flag_color: "white"
        literal_color: "cyan"
        argument_color: "cyan"
      }
      $env.CARAPACE_BRIDGES = "zsh"

      $env.PROMPT_COMMAND = {||
          let theme = $env.THEME

          let username = ($env.USER? | default "user")
          let current_path = $env.PWD

          let short_path = if ($current_path | str starts-with $nu.home-dir) {
              $current_path | str replace $nu.home-dir "~"
          } else {
              $current_path
          }

          let reset = (ansi reset)
          let prompt_text_fmt = (ansi $theme.prompt_text_color)
          let prompt_username_fmt = (ansi -e {fg: $theme.prompt_username_color, attr: bold})
          let prompt_path_fmt = (ansi -e {fg: $theme.prompt_path_color})

          $"($reset)($prompt_text_fmt)[($prompt_username_fmt)($username)($reset)($prompt_text_fmt):($prompt_path_fmt)($short_path)($reset)($prompt_text_fmt)]($reset)"
      }
      # -----------------------------------------
      # Custom right-prompt
      # -----------------------------------------
      $env.PROMPT_COMMAND_RIGHT = {||
        let theme = $env.THEME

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

          let git_branch_fmt = (ansi -e {fg: $theme.git_branch_color, attr: bold})
          let git_marker_fmt = (ansi -e {fg: $theme.git_marker_color, attr: bold})
          let reset = (ansi reset)

          let marker = if $dirty { $"($git_marker_fmt)*" } else { "" }

          $"($git_branch_fmt)($branch)($marker)($reset)   "
        }
      }

      $env.PROMPT_INDICATOR = $"(ansi $env.THEME.prompt_text_color)$ (ansi reset)"
      $env.PROMPT_INDICATOR_VI_INSERT = $"(ansi $env.THEME.prompt_text_color)$ (ansi reset)"
      $env.PROMPT_INDICATOR_VI_NORMAL = $"(ansi $env.THEME.prompt_text_color)$ (ansi reset)"
      $env.PROMPT_MULTILINE_INDICATOR = $"(ansi $env.THEME.prompt_text_color)::: (ansi reset)"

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
      $env.config.color_config.shape_external = $env.THEME.unresolved_command_color
      $env.config.color_config.shape_external_resolved = $env.THEME.resolved_command_color


      # Nushell commands and built-ins
      $env.config.color_config.shape_internalcall = $env.THEME.resolved_command_color

      # Paths
      $env.config.color_config.shape_filepath = {
          fg: $env.THEME.filepath_color
      }
      $env.config.color_config.shape_directory = {
          fg: $env.THEME.filepath_color
      }

      # Arguments and strings
      $env.config.color_config.shape_literal = $env.THEME.literal_color
      $env.config.color_config.shape_string = $env.THEME.string_color

      # Arguments to external commands
      $env.config.color_config.shape_externalarg = $env.THEME.argument_color 

      # Flags
      $env.config.color_config.shape_flag = $env.THEME.flag_color
    '';
  };
}

