{ lib, stdenvNoCC, fetchurl, makeWrapper, git }:

let
  release = builtins.fromJSON (builtins.readFile ./release.json);
  system = stdenvNoCC.hostPlatform.system;
  asset = release.assets.${system} or (throw "git-kura: unsupported system ${system}");
in
stdenvNoCC.mkDerivation {
  pname = "git-kura";
  inherit (release) version;

  src = fetchurl { inherit (asset) url sha256; };
  sourceRoot = ".";

  nativeBuildInputs = [ makeWrapper ];

  dontBuild = true;
  # Preserve the official executable; it is built with CGO_ENABLED=0.
  dontFixup = true;

  installPhase = ''
    runHook preInstall
    install -Dm755 git-kura "$out/bin/git-kura"
    install -Dm644 LICENSE "$out/share/licenses/git-kura/LICENSE"
    if [ -d third_party_licenses ]; then
      cp -r third_party_licenses "$out/share/licenses/git-kura/"
    fi
    wrapProgram "$out/bin/git-kura" --suffix PATH : ${lib.makeBinPath [ git ]}
    runHook postInstall
  '';

  meta = {
    description = "Conflict-aware keyed worktree coordinator for Git";
    homepage = "https://github.com/tooppoo/git-kura";
    license = lib.licenses.asl20;
    platforms = builtins.attrNames release.assets;
    mainProgram = "git-kura";
  };
}
