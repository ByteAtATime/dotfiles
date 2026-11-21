{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { nixpkgs, disko, ... }: {
    nixosConfigurations.nixos = nixpkgs.lib.nixosSystem {
      modules = [
        disko.nixosModules.disko
        ./nixos/disko.nix
        ./nixos/hardware-configuration.nix
        ./nixos/configuration.nix
      ];
    };
  };
}
