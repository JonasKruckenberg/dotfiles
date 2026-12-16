{ inputs, ... }:
{
  # Determinate Nix instead of nix-darwin managing Nix. Determinate's module forces `nix.enable`
  # off, so the `nix.*` options from base no longer apply on these hosts: settings go in
  # `determinateNix.customSettings`, and determinate-nixd collects garbage instead of nix.gc.
  # Flakes and nix-command are on by default.
  flake.modules.darwin.determinate =
    { lib, ... }:
    {
      imports = [ inputs.determinate.darwinModules.default ];

      determinateNix = {
        enable = true;
        determinateNixd.garbageCollector.strategy = "automatic";
      };

      nix.gc.automatic = lib.mkForce false;
    };
}
