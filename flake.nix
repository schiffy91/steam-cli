{
  description = "Steam: non-Steam shortcuts.vdf and Steam library helpers in BTRC";

  inputs = {
    btrc.url = "github:schiffy91/btrc";
    nixpkgs.follows = "btrc/nixpkgs";
  };

  outputs = { self, btrc, nixpkgs }:
    let
      systems = [ "x86_64-linux" "aarch64-linux" "aarch64-darwin" "x86_64-darwin" ];
      eachSystem = nixpkgs.lib.genAttrs systems;
      sourceFor = pkgs: pkgs.lib.fileset.toSource {
        root = ./.;
        fileset = pkgs.lib.fileset.fileFilter (
          file: file.hasExt "btrc" || file.name == "btrc.toml" || file.name == "btrc.lock"
        ) ./.;
      };
    in {
      checks = eachSystem (system: let
        pkgs = nixpkgs.legacyPackages.${system};
        tests = btrc.lib.buildPackage pkgs {
          name = "steam-cli-tests";
          src = sourceFor pkgs;
          programs = {
            steam-shortcuts-test = "tests/SteamShortcuts.btrc";
            steam-facade-test = "tests/SteamFacade.btrc";
          };
        };
      in {
        unit-steam-shortcuts = pkgs.runCommand "steam-cli-unit-check" { } ''
          out_shortcuts="$(${tests}/bin/steam-shortcuts-test)"
          printf '%s\n' "$out_shortcuts"
          test "$out_shortcuts" = "$(cat ${./tests/expected/SteamShortcuts.stdout})"
          out_facade="$(${tests}/bin/steam-facade-test)"
          printf '%s\n' "$out_facade"
          test "$out_facade" = "PASS: steam_facade (1 cases)"
          touch "$out"
        '';
      });

      devShells = eachSystem (system: let
        pkgs = nixpkgs.legacyPackages.${system};
      in {
        default = pkgs.mkShell {
          packages = [
            btrc.packages.${system}.btrcpy
            btrc.packages.${system}.btrc-native-plan
            pkgs.pkg-config
          ];
        };
      });
    };
}
