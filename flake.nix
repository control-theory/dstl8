{
  description = "dstl8 — CLI and TUI for the dstl8 observability platform";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs = { self, nixpkgs, flake-utils }:
    flake-utils.lib.eachSystem [ "x86_64-linux" "aarch64-linux" "x86_64-darwin" "aarch64-darwin" ] (system:
      let
        version = "0.2.15";

        pkgs = nixpkgs.legacyPackages.${system};

        # Map Nix system strings to GoReleaser archive naming.
        platformMap = {
          "x86_64-linux"   = { os = "linux";  arch = "amd64"; sha256 = "5764b3dbf2ab341186185eb9253d0865df9c1835a05a0e9d1eeed68441a46f42"; };
          "aarch64-linux"  = { os = "linux";  arch = "arm64"; sha256 = "a42d0c624ffc155209abc958f8b705e3d529a42d890b17e5905fe08e213bc950"; };
          "x86_64-darwin"  = { os = "darwin"; arch = "amd64"; sha256 = "0019589cefec20810edf6cca4e5c906ada690b4f1a6648b1034dd669c447bb0e"; };
          "aarch64-darwin" = { os = "darwin"; arch = "arm64"; sha256 = "7c7da0a76853ebcca89671e2e4e318244c26cbd4b528c3e6f77d1d8ff30f72ef"; };
        };

        platform = platformMap.${system};

        src = pkgs.fetchurl {
          url = "https://github.com/control-theory/dstl8/releases/download/v${version}/dstl8_${version}_${platform.os}_${platform.arch}.tar.gz";
          sha256 = platform.sha256;
        };
      in {
        packages.default = pkgs.stdenv.mkDerivation {
          pname = "dstl8";
          inherit version src;

          sourceRoot = ".";

          dontBuild = true;
          dontConfigure = true;

          installPhase = ''
            install -Dm755 dstl8 $out/bin/dstl8
          '';

          meta = with pkgs.lib; {
            description = "CLI and TUI for the dstl8 observability platform";
            homepage = "https://dstl8.ai";
            platforms = [ system ];
            mainProgram = "dstl8";
          };
        };
      }
    );
}
