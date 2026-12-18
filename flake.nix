{
  description = " Nix flake that ports UGreen LED controller & kernel module";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
  };

  outputs =
    { self, nixpkgs, ... }@inputs:
    let
      forEachSystem = nixpkgs.lib.genAttrs [
        "x86_64-linux"
      ] (system: nixpkgs.legacyPackages.${system});
    in
    {
      nixosModules = {
        default = self.nixosModules.ugreen-led;
        ugreen-led = ./modules;
      };

      overlays.default =
        final: prev:
        let
          system = final.stdenv.hostPlatform.system;
        in
        {
          ugreen-leds = self.packages.${system}.ugreen-leds;
        };

      # 'nix build .#package' - inputs.ugreen-led.packages.${system}.<package>
      packages = builtins.mapAttrs (system: pkgs: {
        default = self.packages.${system}.ugreen-leds;
        ugreen-leds = pkgs.callPackage ./pkgs/ugreen-leds { };
      }) forEachSystem;
    };
}
