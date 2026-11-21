{ pkgs, ... }:

{
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  networking.hostName = "nixos";

  time.timeZone = "America/Los_Angeles";
  i18n.defaultLocale = "en_US.UTF-8";
  console.keyMap = "us";

  users.users.byte = {
    isNormalUser = true;
    shell = pkgs.fish;
    extraGroups = [ "wheel" ];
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

  nix.settings = {
    experimental-features = [ "nix-command" "flakes" ];
    trusted-users = [ "@wheel" ];
    auto-optimise-store = true;
  };

  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 14d";
  };

  services.btrfs.autoScrub.enable = true;
  zramSwap.enable = true;

  programs.fish.enable = true;
  programs.niri.enable = true;
  programs.dux-shell.enable = true;
  programs.starship = {
    enable = true;
    presets = [ "pure-preset" ];
  };

  environment.systemPackages = with pkgs; [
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
    pciutils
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

  system.stateVersion = "26.05";
}
