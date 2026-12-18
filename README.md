# dotfiles

One flake, every machine. Layout follows the [dendritic pattern](https://github.com/mightyiam/dendritic):
each file in `modules/` is a flake-parts module that publishes one feature into
`flake.modules.{nixos,darwin,homeManager}.<name>`; hosts in `modules/hosts/` compose features.

| Host      | Kind                    | Apply                                                                        |
| --------- | ----------------------- | ---------------------------------------------------------------------------- |
| ardmore   | NixOS, Asahi Mac mini   | pulls `main` hourly by itself (`system.autoUpgrade`)                         |
| goldwater | nix-darwin, MacBook     | `sudo darwin-rebuild switch --flake github:JonasKruckenberg/dotfiles#goldwater`   |
| kilbride  | nix-darwin, MacBook Pro | switches to `main` hourly by itself (launchd, `modules/darwin/auto-upgrade.nix`) |
| work      | home-manager, MacBook   | `nix run home-manager -- switch --flake github:JonasKruckenberg/dotfiles#work`    |

CI runs `nix flake check` on every PR: the darwin configurations are built, ardmore is evaluated (its Asahi kernel is
not in any binary cache and builds on the device). Format with `nix fmt`. Every Monday a
workflow opens a PR updating `flake.lock`; once merged, ardmore and kilbride pick it up within the hour.

kilbride runs Determinate Nix (`modules/determinate.nix`), so `nix.*` options don't apply there. Its Homebrew runs
with `cleanup = "check"`: activation, and with it every automatic deploy, fails while Homebrew has anything installed
that `modules/darwin/apps.nix` or `workstation` doesn't list.
