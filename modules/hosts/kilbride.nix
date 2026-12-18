{ inputs, config, ... }:
{
  # Personal MacBook Pro. Deploys itself: every hour it switches to main (darwin/auto-upgrade.nix).
  # First install, after Determinate Nix:
  #   sudo nix run nix-darwin/nix-darwin-26.11#darwin-rebuild -- switch --flake github:JonasKruckenberg/dotfiles#kilbride
  flake.darwinConfigurations.kilbride = inputs.nix-darwin.lib.darwinSystem {
    modules = [ config.flake.modules.darwin.kilbride ];
  };

  flake.modules.darwin.kilbride = {
    imports = [ config.flake.modules.darwin.workstation ];

    networking.hostName = "kilbride";
    system.stateVersion = 7;

    homebrew = {
      brews = [
        "ampcode/tap/ampcode" # updates daily; nixpkgs' amp-cli lags behind
        "llvm" # nixpkgs' clang wrappers fight Apple's toolchain; Homebrew's LLVM doesn't
        "llvm@21"
      ];
      casks = [
        "firefox"
        "slack"
        "tinyhand"
        "zoom"
      ];
    };

    # Homebrew's LLVM is keg-only; its clang and tools go ahead of Apple's, as before.
    home-manager.users.jonaskruckenberg.home.sessionPath = [ "/opt/homebrew/opt/llvm@21/bin" ];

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
