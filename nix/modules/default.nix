# The modules of NixOS and system-manager, typing `[Container]` keys with
# quadlet-nix's `sectionType`.
sectionType:
{ lib, ... }:
{
  imports = [
    (lib.modules.importApply ./core.nix sectionType)
    ./gateway
  ]
  ++ map (lib.modules.importApply ./backends/engine.nix) (lib.attrValues (import ./engines.nix lib));
}
