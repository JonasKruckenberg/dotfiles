{ config, ... }:
let
  name = "jonaskruckenberg";
  identity = {
    name = "JonasKruckenberg";
    email = "iterpre@protonmail.com";
  };
in
{
  flake.modules = {
    nixos.jonas =
      { pkgs, ... }:
      {
        users.users.${name} = {
          isNormalUser = true;
          extraGroups = [
            "wheel"
            "trusted"
          ];
          shell = pkgs.zsh;
        };
        home-manager.users.${name} = config.flake.modules.homeManager.jonas;
      };

    darwin.jonas =
      { pkgs, ... }:
      {
        users.knownUsers = [ name ];
        users.users.${name} = {
          shell = pkgs.zsh;
          uid = 501; # the first account macOS creates, on both MacBooks
          home = "/Users/${name}";
        };
        system.primaryUser = name;
        home-manager.users.${name} = config.flake.modules.homeManager.jonas;
      };

    homeManager.jonas =
      { pkgs, lib, ... }:
      {
        imports = with config.flake.modules.homeManager; [
          shell
          dev
        ];

        home = {
          username = name;
          homeDirectory = if pkgs.stdenv.hostPlatform.isDarwin then "/Users/${name}" else "/home/${name}";
          stateVersion = "25.11";
          packages = with pkgs; [
            croc
            claude-code
            fastfetch
          ];
        };

        programs.git = {
          lfs.enable = true;
          ignores = [
            "**/.claude/settings.local.json"
            "**/.claude/.cc-writes/"
          ];
          settings = {
            user = identity;
            safe.directory = "*";
          };
        };

        programs.gh = {
          gitCredentialHelper.enable = true;
          settings = {
            git_protocol = "https";
            aliases.co = "pr checkout";
          };
        };

        home.sessionPath = [
          "$HOME/.cargo/bin" # rustup's proxies (rustc, cargo, …) and `cargo install`s
          "$HOME/.local/bin"
        ];

        # Unlock the SSH key (git and jj signing, remotes) from the login keychain.
        programs.zsh.initContent = lib.mkIf pkgs.stdenv.hostPlatform.isDarwin ''
          ssh-add --apple-load-keychain -q 2>/dev/null
        '';

        programs.jujutsu = {
          enable = true;
          settings = {
            user = identity;
            git.write-change-id-header = true;
            signing = {
              behavior = "own";
              backend = "ssh";
              key = "~/.ssh/id_ed25519.pub";
            };
          };
        };
      };
  };
}
