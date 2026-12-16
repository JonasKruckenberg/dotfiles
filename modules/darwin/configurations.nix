{ lib, ... }:
{
  # flake-parts declares nixosConfigurations but not darwinConfigurations. Undeclared, the output
  # only works while one module defines it; two darwin hosts need it to merge.
  options.flake.darwinConfigurations = lib.mkOption {
    type = lib.types.lazyAttrsOf lib.types.raw;
    default = { };
  };
}
