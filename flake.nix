{
  description = "Jonas' multi-host Nix configuration";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";

    nix-darwin = {
      url = "github:nix-darwin/nix-darwin/nix-darwin-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Determinate Nix, for the nix-darwin hosts that use it (modules/determinate.nix). No
    # `follows`: its module is meant to be used with the nixpkgs it was tested against.
    determinate.url = "https://flakehub.com/f/DeterminateSystems/determinate/3";

    # Pins Homebrew itself and its third-party taps; see modules/darwin/homebrew.nix.
    nix-homebrew.url = "github:zhaofengli/nix-homebrew";
    homebrew-ampcode = {
      url = "github:ampcode/homebrew-tap";
      flake = false;
    };

    flake-parts.url = "github:hercules-ci/flake-parts";
    import-tree.url = "github:denful/import-tree";

    treefmt-nix = {
      url = "github:numtide/treefmt-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Secrets, age-encrypted in ./secrets to the hosts that read them; see secrets/secrets.nix.
    agenix = {
      url = "github:ryantm/agenix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # cv, the code-vitals ingester; see modules/server/codevitals.nix.
    codevitals = {
      url = "github:mainmatter/codevitals-app";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    apple-silicon-support = {
      url = "github:nix-community/nixos-apple-silicon/main";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  # Dendritic layout: every file under ./modules is a flake-parts module. Features publish
  # NixOS / nix-darwin / home-manager modules into `flake.modules.<class>.<name>`; hosts under
  # modules/hosts compose them. Paths containing `/_` are not imported.
  outputs = inputs: inputs.flake-parts.lib.mkFlake { inherit inputs; } (inputs.import-tree ./modules);
}
