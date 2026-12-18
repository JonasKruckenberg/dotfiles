_: {
  # nix-darwin has no `system.autoUpgrade`; this is its equivalent of ardmore's. Every hour, switch
  # to this host's configuration on main. Branch protection makes main CI-checked, so a commit
  # deploys once it has merged. Log: /var/log/darwin-upgrade.log.
  flake.modules.darwin.autoUpgrade =
    { config, ... }:
    let
      log = "/var/log/darwin-upgrade.log";
    in
    {
      launchd.daemons.darwin-upgrade = {
        # --refresh: without it Nix reuses a fetched github: ref for up to an hour (tarball-ttl).
        script = ''
          echo "== $(date -u +%FT%TZ)"
          exec darwin-rebuild switch --refresh \
            --flake github:JonasKruckenberg/dotfiles#${config.networking.hostName}
        '';
        serviceConfig = {
          StartInterval = 3600;
          RunAtLoad = false;
          ProcessType = "Background";
          LowPriorityIO = true;
          StandardOutPath = log;
          StandardErrorPath = log;
          EnvironmentVariables = {
            HOME = "/var/root";
            PATH = "/run/current-system/sw/bin:/nix/var/nix/profiles/default/bin:/usr/bin:/bin:/usr/sbin:/sbin";
          };
        };
      };

      # Keep the log from growing without bound: rotate at 1 MiB, keep 5.
      environment.etc."newsyslog.d/darwin-upgrade.conf".text = ''
        ${log}  644  5  1024  *  NJ
      '';
    };
}
