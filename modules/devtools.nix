_: {
  # The wider toolbox of a full development machine, on top of `dev`: build tools, runtimes, and
  # the cargo subcommands that were `cargo install`ed by hand before. Rust toolchains themselves
  # stay with rustup (from `dev`).
  flake.modules.homeManager.devtools =
    { pkgs, ... }:
    let
      # Every cargo build on the machine shares one compiler cache. sccache's server outlives the
      # shell that starts it and keeps that shell's TMPDIR; terminals with per-session TMPDIRs
      # that get deleted break every later compile, so server and compiles get one that lasts.
      # SCCACHE_BASEDIRS strips checkout and target paths from cache keys, so clones share hits.
      sccacheRustc = pkgs.writeShellScript "sccache-rustc" ''
        export TMPDIR="$HOME/Library/Caches/sccache-tmp"
        mkdir -p "$TMPDIR"
        export SCCACHE_BASEDIRS="$HOME"
        exec ${pkgs.sccache}/bin/sccache "$@"
      '';
    in
    {
      # An existing hand-written ~/.cargo/config.toml is kept as config.toml.hm-bak.
      home.file.".cargo/config.toml".text = ''
        [build]
        rustc-wrapper = "${sccacheRustc}"
      '';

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
