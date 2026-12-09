{
  description = "Philomagi's Nix package catalog";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
  # Nixpkgs 26.11 no longer supports Intel macOS.
  inputs.nixpkgs-intel-darwin.url = "github:NixOS/nixpkgs/nixos-26.05";

  outputs = { self, nixpkgs, nixpkgs-intel-darwin }:
    let
      systems = [ "x86_64-linux" "aarch64-linux" "x86_64-darwin" "aarch64-darwin" ];
      forAllSystems = nixpkgs.lib.genAttrs systems;
      pkgsFor = system:
        if system == "x86_64-darwin"
        then nixpkgs-intel-darwin.legacyPackages.${system}
        else nixpkgs.legacyPackages.${system};
    in {
      overlays.default = final: prev: {
        git-kura = final.callPackage ./packages/git-kura { };
        enozunu = final.callPackage ./packages/enozunu { };
      };

      packages = forAllSystems (system: {
        git-kura = (pkgsFor system).callPackage ./packages/git-kura { };
        enozunu = (pkgsFor system).callPackage ./packages/enozunu { };
      } // nixpkgs.lib.optionalAttrs (system != "x86_64-darwin") {
        # Re-export the existing Cloudflare CLI; do not override nixpkgs.cf.
        cf = (pkgsFor system).cf;
      });
    };
}
