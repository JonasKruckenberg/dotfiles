{ config, ... }:
{
  # Interactive machines: macOS defaults, GUI apps, editors. Servers never import this.
  flake.modules = {
    # Everything the MacBooks have in common; a host adds only its name, apps and quirks.
    darwin.workstation = {
      imports = with config.flake.modules.darwin; [
        base
        determinate
        jonas
        homebrew
        autoUpgrade
      ];

      nixpkgs.hostPlatform = "aarch64-darwin";

      home-manager.sharedModules = with config.flake.modules.homeManager; [
        workstation
        devtools
      ];

      # Touch ID for sudo, in /etc/pam.d/sudo_local, which survives macOS updates.
      security.pam.services.sudo_local.touchIdAuth = true;

      homebrew.casks = [
        "docker-desktop"
        "github"
        "tailscale-app"
        "ungoogled-chromium"
        "utm"
        "zed"
      ];

      system.defaults = {
        iCal = {
          "TimeZone support enabled" = true;
          "first day of week" = "Monday";
        };

        finder = {
          AppleShowAllFiles = true;
          AppleShowAllExtensions = true;
          FXEnableExtensionChangeWarning = false;
          ShowStatusBar = false;
          ShowPathbar = true;
        };

        controlcenter.BatteryShowPercentage = true;

        NSGlobalDomain = {
          AppleShowAllFiles = true;
          AppleShowAllExtensions = true;
          AppleInterfaceStyleSwitchesAutomatically = true;
          NSAutomaticCapitalizationEnabled = false;
          NSAutomaticPeriodSubstitutionEnabled = false;
          AppleMetricUnits = 1;
        };
      };
    };

    homeManager.workstation =
      { pkgs, lib, ... }:
      {
        home.packages = lib.optionals pkgs.stdenv.hostPlatform.isDarwin [ ];
      };
  };
}
