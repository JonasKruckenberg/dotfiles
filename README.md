# dotfiles

One flake, every machine. Layout follows the [dendritic pattern](https://github.com/mightyiam/dendritic):
each file in `modules/` is a flake-parts module that publishes one feature into
`flake.modules.{nixos,darwin,homeManager}.<name>`; hosts in `modules/hosts/` compose features.

| Host      | Kind                    | Apply                                                                        |
| --------- | ----------------------- | ---------------------------------------------------------------------------- |
| ardmore   | NixOS, Asahi Mac mini   | pulls `main` hourly by itself (`system.autoUpgrade`)                         |
| goldwater | nix-darwin, MacBook     | switches to `main` hourly by itself (launchd, `modules/darwin/auto-upgrade.nix`) |
| kilbride  | nix-darwin, MacBook Pro | switches to `main` hourly by itself (launchd, `modules/darwin/auto-upgrade.nix`) |
| work      | home-manager, MacBook   | `nix run home-manager -- switch --flake github:JonasKruckenberg/dotfiles#work`    |

CI runs `nix flake check` on every PR: the darwin configurations are built, ardmore is evaluated (its Asahi kernel is
not in any binary cache and builds on the device). Format with `nix fmt`. Every Monday a
workflow opens a PR updating `flake.lock`; once merged, every self-deploying host picks it up within the hour.

The MacBooks share one profile, `darwin.workstation` (`modules/workstation.nix`); their host files hold only the name,
apps and quirks. They run Determinate Nix (`modules/determinate.nix`), so `nix.*` options don't apply there. Homebrew
and its third-party taps are pinned by nix-homebrew and run with `cleanup = "check"` (`modules/darwin/homebrew.nix`):
activation, and with it every automatic deploy, fails while Homebrew has anything installed that the host or
`workstation` doesn't list.
