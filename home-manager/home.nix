{
  config,
  lib,
  pkgs,
  ...
}:

let
  dotfiles =
    path: config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/.dotfiles/${path}";
  flake = ''builtins.getFlake "${config.home.homeDirectory}/.dotfiles"'';
  gtkBookmarks = pkgs.writeText "gtk-bookmarks" (
    lib.concatMapStrings (dir: "file://${dir}\n") (
      with config.xdg.userDirs;
      [
        documents
        music
        pictures
        videos
        download
      ]
    )
  );
in
{
  xdg.configFile = {
    "fish/config.fish".source = dotfiles "home-manager/config.fish";
    "ghostty/config.ghostty".source = dotfiles "home-manager/config.ghostty";
    "dms".source = dotfiles "dms";
    "niri".source = dotfiles "niri";
    "electron-flags.conf".text = ''
      --enable-features=UseOzonePlatform
      --ozone-platform=wayland
    '';
  };

  programs.git = {
    enable = true;
    settings.user = {
      name = "ByteAtATime";
      email = "hi@byteatatime.dev";
    };
  };

  programs.zed-editor = {
    enable = true;
    extensions = [
      "html"
      "toml"
      "dockerfile"
      "sql"
      "material-icon-theme"
      "svelte"
      "nix"
      "proto"
      "graphql"
      "docker-compose"
      "fish"
      "kdl"
    ];
    extraPackages = with pkgs; [
      nixd
      nixfmt
    ];
    userSettings = {
      vim_mode = true;
      vim.toggle_relative_line_numbers = true;
      base_keymap = "JetBrains";
      autosave = "on_focus_change";
      cli_default_open_behavior = "existing_window";
      edit_predictions.provider = "copilot";
      diagnostics.inline.enabled = true;
      minimap.show = "always";
      telemetry = {
        diagnostics = true;
        metrics = false;
        anthropic_retention = false;
      };
      ui_font_size = 16;
      buffer_font_size = 15;
      buffer_font_family = "JetBrains Mono";
      terminal.font_family = "JetBrainsMono Nerd Font";
      icon_theme = "Material Icon Theme";
      theme = {
        mode = "system";
        light = "DankShell Light Transparent";
        dark = "DankShell Dark Transparent";
      };
      theme_overrides = {
        "DankShell Light Transparent".background = "#00000000";
        "DankShell Dark Transparent".background = "#00000000";
      };
      agent_servers.opencode = {
        type = "registry";
        default_config_options.mode = "plan";
      };
      languages.Nix.language_servers = [
        "nixd"
        "!nil"
      ];
      lsp = {
        nixd.settings.options = {
          nixos.expr = "(${flake}).nixosConfigurations.nixos.options";
          home-manager.expr = "(${flake}).nixosConfigurations.nixos.options.home-manager.users.type.getSubOptions [ ]";
        };
        vtsls = {
          settings = {
            typescript.updateImportsOnFileMove.enabled = "always";
            javascript.updateImportsOnFileMove.enabled = "always";
          };
          enable_lsp_tasks = true;
        };
      };
    };
  };

  home.packages = [
    (pkgs.callPackage ../pkgs/claude-desktop/package.nix {
      commandLineArgs = "--password-store=gnome-libsecret";
    })
  ];

  programs.brave-origin.enable = true;

  xdg.userDirs = {
    enable = true;
    createDirectories = true;
  };

  home.activation.seedGtkBookmarks = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    bookmarks=${lib.escapeShellArg "${config.xdg.configHome}/gtk-3.0/bookmarks"}
    [[ -e $bookmarks ]] || run install -Dm644 ${gtkBookmarks} "$bookmarks"
  '';

  xdg.mimeApps = {
    enable = true;
    defaultApplications =
      lib.genAttrs [
        "text/html"
        "application/xhtml+xml"
        "x-scheme-handler/http"
        "x-scheme-handler/https"
        "x-scheme-handler/about"
        "x-scheme-handler/unknown"
      ] (_: "brave-origin.desktop")
      // {
        "x-scheme-handler/claude" = "com.anthropic.Claude.desktop";
      };
  };

  home.stateVersion = "26.11";
}
