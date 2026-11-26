{ pkgs, ... }:

{
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.consoleLogLevel = 3;
  boot.kernelModules = [ "ntsync" ];
  boot.extraModprobeConfig = ''
    options cfg80211 ieee80211_regdom=US
    options snd_hda_intel power_save=0
  '';
  boot.kernel.sysctl = {
    "kernel.nmi_watchdog" = 0;
    "kernel.sysrq" = 1;
    "vm.page-cluster" = 0;
    "vm.swappiness" = 150;
  };

  networking.hostName = "nixos";
  networking.networkmanager.enable = true;
  networking.nftables = {
    enable = true;
    tables.mullvad-tailscale = {
      family = "inet";
      content = ''
        chain output {
          type route hook output priority -100; policy accept;
          meta mark & 0xff0000 == 0x80000 meta mark set 0
          ip daddr 100.64.0.0/10 ct mark set 0x00000f41 meta mark set 0x6d6f6c65
          ip6 daddr fd7a:115c:a1e0::/48 ct mark set 0x00000f41 meta mark set 0x6d6f6c65
        }

        chain prerouting {
          type filter hook prerouting priority mangle; policy accept;
          iifname "tailscale0" ct mark set 0x00000f41 meta mark set 0x6d6f6c65
        }
      '';
    };
  };
  services.resolved.enable = true;
  services.mullvad-vpn = {
    enable = true;
    enableEarlyBootBlocking = true;
    gui.enable = true;
  };
  services.tailscale.enable = true;
  systemd.services.tailscaled.environment.TS_DEBUG_FIREWALL_MODE = "nftables";

  hardware.enableRedistributableFirmware = true;
  hardware.bluetooth = {
    enable = true;
    settings.General.Experimental = true;
  };

  time.timeZone = "America/Los_Angeles";
  i18n.defaultLocale = "en_US.UTF-8";
  console.keyMap = "us";

  users.users.byte = {
    isNormalUser = true;
    shell = pkgs.fish;
    extraGroups = [
      "networkmanager"
      "wheel"
    ];
    openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIGGBd5y+A2yWVQJzBHU+IyaFhA4jriG2KvOuRUffBWl8 ByteAtATime@proton.me"
    ];
  };

  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    users.byte = ../home-manager/home.nix;
  };

  services.openssh = {
    enable = true;
    settings = {
      PasswordAuthentication = false;
      KbdInteractiveAuthentication = false;
      PermitRootLogin = "no";
    };
  };

  nixpkgs.config.allowUnfree = true;

  nix.settings = {
    experimental-features = [
      "nix-command"
      "flakes"
    ];
    trusted-users = [ "@wheel" ];
    auto-optimise-store = true;
  };

  programs.nh = {
    enable = true;
    flake = "/home/byte/.dotfiles";
  };

  services.btrfs.autoScrub.enable = true;
  services.gvfs.enable = true;
  zramSwap.enable = true;

  systemd.settings.Manager.DefaultTimeoutStopSec = "10s";
  systemd.user.settings.Manager.DefaultTimeoutStopSec = "10s";
  systemd.oomd = {
    enableSystemSlice = true;
    enableUserSlices = true;
  };
  systemd.user.slices.session.sliceConfig.ManagedOOMPreference = "omit";

  services.udev.extraRules = ''
    ACTION=="add|change", SUBSYSTEM=="block", ENV{DEVTYPE}=="disk", ENV{ID_BUS}=="usb", ATTR{bdi/strict_limit}="1", ATTR{bdi/max_bytes}="16777216"
  '';

  programs.fish.enable = true;
  programs.niri.enable = true;
  programs.dux-shell.enable = true;
  programs.starship = {
    enable = true;
    presets = [ "pure-preset" ];
  };
  programs.nix-ld.enable = true;
  programs.appimage = {
    enable = true;
    binfmt = true;
  };
  programs.nautilus-open-any-terminal = {
    enable = true;
    terminal = "ghostty";
  };

  services.displayManager.dux-greeter = {
    enable = true;
    compositor.name = "niri";
    configHome = "/home/byte";
  };

  security.rtkit.enable = true;

  environment.systemPackages = with pkgs; [
    adwaita-icon-theme
    bat
    btop
    duf
    eza
    fastfetch
    fd
    findutils
    fishPlugins.done
    fzf
    ghostty
    git
    hwinfo
    inxi
    jq
    lsof
    nautilus
    pciutils
    playerctl
    pv
    ripgrep
    rsync
    tealdeer
    unzip
    usbutils
    vim
    wget
    wl-clipboard
  ];

  fonts.packages = with pkgs; [
    inter
    jetbrains-mono
    nerd-fonts.jetbrains-mono
    noto-fonts
    noto-fonts-cjk-sans
    noto-fonts-cjk-serif
    noto-fonts-color-emoji
  ];

  system.stateVersion = "26.05";
}
