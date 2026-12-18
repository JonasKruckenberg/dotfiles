_: {
  # The wider toolbox of a full development machine, on top of `dev`: build tools, runtimes, and
  # the cargo subcommands that were `cargo install`ed by hand before. Rust toolchains themselves
  # stay with rustup (from `dev`).
  flake.modules.homeManager.devtools =
    { pkgs, ... }:
    {
      home.packages = with pkgs; [
        # Build tooling; coreutils, gnused and gnumake shadow the BSD versions on PATH.
        automake
        cmake
        coreutils
        gnumake
        gnused
        libtool
        openssl
        pkg-config
        sccache
        lcov

        # Runtimes and services
        deno
        nodejs
        uv
        wasmtime
        wasm-tools
        fermyon-spin
        redis
        duckdb

        # Network and misc
        cloudflared
        http-server
        memtier-benchmark
        wget
        dprint

        # Rust
        ast-grep
        buck2
        reindeer
        cargo-binstall
        cargo-deny
        cargo-edit
        cargo-expand
        cargo-hakari
        cargo-llvm-cov
        cargo-mutants
        cargo-nextest
        release-plz
        rust-bindgen
        rust-cbindgen
        samply
        tokei
        wasm-pack
      ];

      home.sessionVariables = {
        NIX_BUILD_SHELL = "zsh";
        PKG_CONFIG_PATH = "${pkgs.openssl.dev}/lib/pkgconfig";
      };
    };
}
