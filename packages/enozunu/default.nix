{ lib, stdenvNoCC, fetchurl, autoPatchelfHook, stdenv }:

let
  release = builtins.fromJSON (builtins.readFile ./release.json);
  system = stdenvNoCC.hostPlatform.system;
  asset = release.assets.${system} or (throw "enozunu: unsupported system ${system}");
in
stdenvNoCC.mkDerivation {
  pname = "enozunu";
  inherit (release) version;
  src = fetchurl { inherit (asset) url sha256; };
  sourceRoot = ".";
  dontBuild = true;

  # The upstream Linux binaries use GNU targets rather than musl.
  nativeBuildInputs = lib.optionals stdenvNoCC.hostPlatform.isLinux [ autoPatchelfHook ];
  buildInputs = lib.optionals stdenvNoCC.hostPlatform.isLinux [ stdenv.cc.cc.lib ];
  dontStrip = true;

  installPhase = ''
    runHook preInstall
    install -Dm755 enozunu "$out/bin/enozunu"
    install -Dm644 LICENSE "$out/share/licenses/enozunu/LICENSE"
    install -Dm644 README.md "$out/share/doc/enozunu/README.md"
    runHook postInstall
  '';

  meta = {
    description = "Cross-provider configuration materializer for AI agent tooling";
    homepage = "https://github.com/tooppoo/enozunu";
    license = lib.licenses.asl20;
    platforms = builtins.attrNames release.assets;
    mainProgram = "enozunu";
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
}
