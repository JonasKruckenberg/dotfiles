{ inputs, ... }:
{
  # Homebrew for the GUI apps and the few CLI tools nixpkgs lacks. nix-homebrew pins Homebrew
  # itself and the third-party taps to flake.lock (formulae and casks from the official taps come
  # from Homebrew's API, as usual). Hosts list their own brews and casks.
  #
  # With cleanup = "check", activation, and with it every automatic deploy, fails while Homebrew
  # has anything installed that no module lists: add it to the host, or `brew uninstall` it.
  flake.modules.darwin.homebrew =
    { config, lib, ... }:
    {
      imports = [ inputs.nix-homebrew.darwinModules.nix-homebrew ];

      nix-homebrew = {
        enable = true;
        user = config.system.primaryUser;
        autoMigrate = true; # take over a Homebrew installed by the official script
        mutableTaps = false; # no `brew tap`: taps are the ones below
        taps."ampcode/homebrew-tap" = inputs.homebrew-ampcode;
        trust.taps = [ "ampcode/tap" ];
      };

      homebrew = {
        enable = true;
        onActivation = {
          autoUpdate = false;
          upgrade = false;
          cleanup = "check";
        };
        taps = [ "ampcode/tap" ]; # Homebrew's name for nix-homebrew's ampcode/homebrew-tap
      };

      # macOS puts Homebrew on PATH via /etc/paths.d and path_helper, which nix-darwin's shells
      # don't run. Appended after the Nix paths, where path_helper put it.
      environment.systemPath = lib.mkAfter [ "/opt/homebrew/bin" ];
    };
}
