{ inputs, config, ... }:
{
  # Private MacBook. Deploys itself: every hour it switches to main (darwin/auto-upgrade.nix).
  # First install, after Determinate Nix:
  #   sudo nix run nix-darwin/nix-darwin-26.11#darwin-rebuild -- switch --flake github:JonasKruckenberg/dotfiles#goldwater
  flake.darwinConfigurations.goldwater = inputs.nix-darwin.lib.darwinSystem {
    modules = [ config.flake.modules.darwin.goldwater ];
  };

  flake.modules.darwin.goldwater = {
    imports = [ config.flake.modules.darwin.workstation ];

    networking.hostName = "goldwater";
    system.stateVersion = 6;

    homebrew.casks = [ "steam" ];

    home-manager.users.jonaskruckenberg =
      { pkgs, ... }:
      {
        home.packages = with pkgs; [
          discord
          jdk21_headless
          rust-rover
        ];

        programs.ssh = {
          enable = true;
          enableDefaultConfig = false;
          settings."tangled.org" = {
            hostname = "tangled.org";
            user = "git";
            identityFile = "~/.ssh/id_ed25519";
            addressFamily = "inet";
          };
        };
      };
  };
}
