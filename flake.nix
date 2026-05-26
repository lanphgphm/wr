{
  description = "RISC-V GNU Toolchain build environment";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-25.05";

  outputs = { self, nixpkgs }:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs { inherit system; };
    in {
      devShells.${system}.default = pkgs.mkShell {
        hardeningDisable = [ "format" ];
        buildInputs = with pkgs; [
          # Build essentials
          gcc
          gnumake
          autoconf
          automake
          libtool
          pkg-config

          # Required by binutils/gcc
          bison
          flex
          texinfo
          m4
          gawk

          # Libraries
          zlib
          zlib.dev
          gmp
          gmp.dev
          mpfr
          mpfr.dev
          libmpc

          # Other deps
          curl
          wget
          git
          python3
          perl
          which
          file
          bc 
          expat 
          expat.dev
          systemd.dev
          readline
          readline.dev

        ];

      shellHook = ''
          export PATH="$HOME/tools/riscv/bin:$PATH"
          export WRPCSW_ROOT="../timebeat-wrpc-sw"
          export MAINSW_ROOT="/home/lfong/src/wr/timebeat_ppsi"
          export CROSS_COMPILE="$HOME/tools/riscv/bin/riscv32-unknown-elf-"
          export LIBRARY_PATH="${pkgs.zlib}/lib''${LIBRARY_PATH:+:$LIBRARY_PATH}"
          export C_INCLUDE_PATH="${pkgs.zlib.dev}/include:${pkgs.readline.dev}/include:${pkgs.systemd.dev}/include''${C_INCLUDE_PATH:+:$C_INCLUDE_PATH}"
          export CPLUS_INCLUDE_PATH="${pkgs.zlib.dev}/include''${CPLUS_INCLUDE_PATH:+:$CPLUS_INCLUDE_PATH}"
        '';          
      };
    };
}
