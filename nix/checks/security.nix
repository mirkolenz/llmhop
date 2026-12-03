# The `systemd-analyze security` report of every claimed unit of the VM
# test's nodes, at `$out/<node>/<unit>.txt`.
{ lib, vm }:
vm.extend {
  modules = [
    {
      name = lib.mkForce "llmhop-security";
      testScript = lib.mkForce (
        { nodes, ... }:
        ''
          units = ${lib.toJSON (lib.mapAttrs (_: node: lib.attrNames node.services.llmhop.claims.unit) nodes)}

          start_all()

          for node in machines:
              (node.out_dir / node.name).mkdir()

              for unit in units[node.name]:
                  report = node.succeed(f"systemd-analyze security --no-pager {unit}.service")
                  (node.out_dir / node.name / f"{unit}.txt").write_text(report)
                  node.log(report.splitlines()[-1])
        ''
      );
    }
  ];
}
