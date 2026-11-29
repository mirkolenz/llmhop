{
  self,
  lib,
  ...
}:
{
  perSystem =
    { pkgs, ... }:
    let
      inherit (pkgs.nixos self.nixosModules.default) options;
      # Links a declaration in the store copy of the flake to its file on GitHub.
      toDeclaration = path: rec {
        name = lib.removePrefix "${self}/" path;
        url = "https://github.com/mirkolenz/llmhop/blob/${self.rev or "main"}/${name}";
      };
      optionsDoc = pkgs.nixosOptionsDoc {
        options = options.services.llmhop;
        transformOptions = opt: opt // { declarations = map toDeclaration opt.declarations; };
      };
    in
    {
      packages.docs = pkgs.runCommand "docs" { nativeBuildInputs = [ pkgs.ndg ]; } ''
        ndg --config-file ${self}/docs/ndg.toml html \
          --input-dir ${self}/docs \
          --module-options ${optionsDoc.optionsJSON}/share/doc/nixos/options.json \
          --output-dir $out
      '';
    };
}
