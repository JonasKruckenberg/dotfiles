_: {
  # GUI apps and the few CLI tools nixpkgs lacks, from Homebrew. With cleanup = "check",
  # activation fails while anything not listed here (or in `workstation`) is installed by
  # Homebrew: add it here, or `brew uninstall` it.
  flake.modules.darwin.apps = {
    homebrew = {
      onActivation.cleanup = "check";
      taps = [ "ampcode/tap" ];
      brews = [
        "ampcode/tap/ampcode" # updates daily; nixpkgs' amp-cli lags behind
        "llvm" # nixpkgs' clang wrappers fight Apple's toolchain; Homebrew's LLVM doesn't
        "llvm@21"
      ];
      casks = [
        "docker-desktop"
        "firefox"
        "google-chrome"
        "slack"
        "tailscale-app"
        "tinyhand"
        "utm"
        "zed"
        "zoom"
      ];
    };
  };
}
