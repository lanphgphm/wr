{
  description = "RISC-V GNU Toolchain build environment";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-25.05";

  outputs = { self, nixpkgs }:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs { inherit system; };
      riscv = pkgs.pkgsCross.riscv32-embedded.buildPackages; 
    in {
      devShells.${system}.default = pkgs.mkShell {
        # Nix cc-wrapper injects `-Werror=format-security` when the
        # "format" hardening is on; upstream lib/assert.c calls
        # `pp_printf(message)` with a non-literal format string and
        # would fail the build under GCC 14. Firmware doesn't need
        # nix-side hardening at compile time.
        hardeningDisable = [ "format" ];

        packages = [
          riscv.gcc
          riscv.binutils
          riscv.gdb

          pkgs.gnumake
          pkgs.bear
        ];

      shellHook = ''
          export WRPCSW_ROOT="/home/lfong/src/wr/timebeat-wrpc-sw"
          export MAINSW_ROOT="/home/lfong/src/wr/timebeat_ppsi"
          export CROSS_COMPILE_RISCV="riscv32-none-elf-"

          # Shim `riscv32-elf-*` -> `riscv32-none-elf-*` so the shared
          # timebeat-wrpc-sw Makefile (which hardcodes the shorter prefix)
          # finds the nixpkgs cross toolchain. Personal only; do not touch
          # the shared Makefile.
          WR_SHIM_DIR="/home/lfong/src/wr/.shims"
          mkdir -p "$WR_SHIM_DIR"
          nix_gcc_bin="$(dirname "$(command -v riscv32-none-elf-gcc)")"
          for tool_path in "$nix_gcc_bin"/riscv32-none-elf-*; do
            tool_name="$(basename "$tool_path")"
            short_name="riscv32-elf-''${tool_name#riscv32-none-elf-}"
            link="$WR_SHIM_DIR/$short_name"
            if [ ! -L "$link" ] || [ "$(readlink "$link")" != "$tool_path" ]; then
              ln -sfn "$tool_path" "$link"
            fi
          done
          export PATH="$WR_SHIM_DIR:$PATH"
        '';
      };
    };
}
