_: {
  # Baseline development tooling for every human account.
  flake.modules.homeManager.dev =
    { pkgs, ... }:
    {
      programs.git.enable = true;
      programs.gh.enable = true;
      programs.direnv.enable = true;
      home.packages = with pkgs; [
        nil
        nixfmt
        rustup
        rustPlatform.bindgenHook
      ];
    };
}
