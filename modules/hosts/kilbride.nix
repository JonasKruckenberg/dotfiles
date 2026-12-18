{ inputs, config, ... }:
{
  # Personal MacBook Pro. Deploys itself: every hour it switches to main (darwin/auto-upgrade.nix).
  # First install, after Determinate Nix:
  #   sudo nix run nix-darwin/nix-darwin-26.11#darwin-rebuild -- switch --flake github:JonasKruckenberg/dotfiles#kilbride
  flake.darwinConfigurations.kilbride = inputs.nix-darwin.lib.darwinSystem {
    modules = [ config.flake.modules.darwin.kilbride ];
  };

  flake.modules.darwin.kilbride =
    { lib, ... }:
    {
      imports = with config.flake.modules.darwin; [
        base
        determinate
        jonas
        workstation
        apps
        autoUpgrade
      ];

      networking.hostName = "kilbride";
      nixpkgs.hostPlatform = "aarch64-darwin";
      system.stateVersion = 7;

      # This account predates nix-darwin, and macOS gives the first account uid 501. The shared
      # module's 1001 is goldwater's.
      users.users.jonaskruckenberg.uid = lib.mkForce 501;

      home-manager = {
        # Dotfiles written by hand before home-manager are kept as *.hm-bak, not a failed switch.
        backupFileExtension = "hm-bak";
        users.jonaskruckenberg.imports = [ config.flake.modules.homeManager.devtools ];
      };

      system.defaults = {
        menuExtraClock = {
          ShowDayOfWeek = true;
          ShowDate = 0;
          ShowAMPM = true;
        };
        CustomUserPreferences.NSGlobalDomain = {
          AppleLanguages = [
            "en-US"
            "de-DE"
          ];
          AppleLocale = "en_US@rg=dezzzz"; # English, German region formats
        };
      };
    };
}
