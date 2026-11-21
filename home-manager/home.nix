{ config, ... }:

let
  dotfiles = path: config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/.dotfiles/${path}";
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

  home.stateVersion = "26.11";
}
