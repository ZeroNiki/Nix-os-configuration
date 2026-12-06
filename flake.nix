{
  description = "Minimal suckless-style NixOS configuration for Gigabyte laptop (Intel iGPU + NVIDIA RTX 4060) with the DWL Wayland compositor";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    # The same branch, locked separately: packages that must be newer than
    # the main nixpkgs while it is held back (linux-zen 7.3, see the overlay
    # below). Moves on its own: `nix flake update nixpkgs-latest`.
    nixpkgs-latest.url = "github:NixOS/nixpkgs/nixos-unstable";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Prebuilt nix-index database, refreshed weekly upstream: `,` (comma)
    # and command-not-found work without running `nix-index` locally.
    nix-index-database = {
      url = "github:nix-community/nix-index-database";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # One base16 palette and font set for the programs it supports,
    # see modules/desktop/stylix.nix and home/stylix.nix
    stylix = {
      url = "github:nix-community/stylix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    { nixpkgs, nixpkgs-latest, home-manager, nix-index-database, stylix, ... }:
    let
      system = "x86_64-linux";
      username = "nellaror";
      # Passed to every NixOS and Home Manager module as arguments, see
      # theme/README.md
      theme = import ./theme/everforest.nix;
      font = import ./theme/font.nix;
      args = { inherit username theme font; };
    in
    {
      nixosConfigurations.gigabyte-nixos = nixpkgs.lib.nixosSystem {
        inherit system;
        specialArgs = args;
        modules = [
          ./hosts/system/configuration.nix
          ./hosts/system/hardware-configuration.nix
          ./modules/hardware/nvidia.nix
          ./modules/desktop/dwl.nix
          {
            # Vesktop's Vencord refuses old Vesktop builds and Discord's
            # client breaks under them; take it from nixpkgs-latest
            nixpkgs.overlays = [
              (_: _: { inherit (nixpkgs-latest.legacyPackages.${system}) vesktop; })
            ];
          }
          stylix.nixosModules.stylix
          ./modules/desktop/stylix.nix

          home-manager.nixosModules.home-manager
          {
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            home-manager.backupFileExtension = "hm-bak";
            home-manager.extraSpecialArgs = args;
            home-manager.users.${username} = import ./home/home.nix;
            home-manager.sharedModules = [ nix-index-database.homeModules.nix-index ];
          }
        ];
      };
    };
}
