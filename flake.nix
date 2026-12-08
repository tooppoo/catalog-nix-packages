{
  description = "Philomagi's Nix package catalog";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";

  outputs = { self, nixpkgs }:
    let
      systems = [ "x86_64-linux" "aarch64-linux" "x86_64-darwin" "aarch64-darwin" ];
      forAllSystems = nixpkgs.lib.genAttrs systems;
    in {
      overlays.default = final: prev: {
        git-kura = final.callPackage ./packages/git-kura { };
      };

      packages = forAllSystems (system: {
        git-kura = nixpkgs.legacyPackages.${system}.callPackage ./packages/git-kura { };
      });
    };
}
