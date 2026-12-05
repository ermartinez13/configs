{
  description = "configs";

  inputs = {
    # Use `github:NixOS/nixpkgs/nixpkgs-26.05-darwin` to use Nixpkgs 26.05.
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-26.05-darwin";
    # Use `github:nix-darwin/nix-darwin/nix-darwin-26.05` to use Nixpkgs 26.05.
    nix-darwin.url = "github:nix-darwin/nix-darwin/nix-darwin-26.05";
    nix-darwin.inputs.nixpkgs.follows = "nixpkgs";
    # Linux packages for the Pi come from the NixOS branch, where they're tested and cached.
    nixpkgs-linux.url = "github:NixOS/nixpkgs/nixos-26.05";

    home-manager.url = "github:nix-community/home-manager/release-26.05";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";

    nix-homebrew.url = "github:zhaofengli/nix-homebrew";

    # Superlogical's prebuilt Rex for the Pi; the Mac gets the app from Homebrew.
    rex.url = "https://pkgs.superlogical.com/rex/nix/stable.tar.gz";
  };

  outputs = inputs@{ self, nix-darwin, nix-homebrew, home-manager, nixpkgs, nixpkgs-linux, rex }:
    let
      # The one username line to change if this isn't your machine.
      # Set this to the existing account name before running either init script.
      user = "main";
      # Where each machine links this repo (relative to ~). Must match that machine's rebuild script.
      macConfigsLink = "configs";
      piConfigsLink = "nix-configs";
    in
    {
      darwinConfigurations."mac" = nix-darwin.lib.darwinSystem {
        specialArgs = { inherit user; };
        modules = [
          ./configuration.nix
          nix-homebrew.darwinModules.nix-homebrew
          home-manager.darwinModules.home-manager
          {
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            home-manager.extraSpecialArgs = { inherit user; configsLink = macConfigsLink; };
            home-manager.users.${user} = import ./home.nix;
          }
        ];
      };

      # Raspberry Pi (Ubuntu Server): user environment only, applied by rpi/rebuild.sh.
      homeConfigurations."pi" = home-manager.lib.homeManagerConfiguration {
        pkgs = nixpkgs-linux.legacyPackages.aarch64-linux;
        extraSpecialArgs = { inherit user; configsLink = piConfigsLink; };
        modules = [ rex.homeManagerModules.default ./rpi/home.nix ];
      };
    };
}
