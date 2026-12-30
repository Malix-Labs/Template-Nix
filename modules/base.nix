{
  git-hooks,
  systems,
}:
{
  lib,
  flake-parts-lib,
  ...
}:
{
  imports = [
    git-hooks.flakeModule
  ];

  config.systems = lib.mkDefault (import systems);

  options.perSystem = flake-parts-lib.mkPerSystemOption (
    {
      config,
      pkgs,
      ...
    }:
    {
      options.templateNix = {
        devShell.packages = lib.mkOption {
          type = lib.types.listOf lib.types.package;
          default = [ ];
          description = "Packages added to the default devShell.";
        };
        flakeChecker.nixpkgsKeys = lib.mkOption {
          type = lib.types.listOf lib.types.str;
          default = [ "nixpkgs" ];
          description = "nixpkgs input keys checked by flake-checker.";
        };
      };

      config = {
        pre-commit.settings.hooks = {
          nixfmt.enable = lib.mkDefault true;
          deadnix.enable = lib.mkDefault true;
          statix.enable = lib.mkDefault true;
          shellcheck.excludes = [
            "^\\.envrc$"
          ];
          flake-checker = {
            enable = lib.mkDefault true;
            args = [
              "--nixpkgs-keys"
              (lib.concatStringsSep "," config.templateNix.flakeChecker.nixpkgsKeys)
            ];
          };
          gitleaks.enable = lib.mkDefault true;
          gitignore-baseline = {
            enable = lib.mkDefault true;
            name = "gitignore-baseline";
            entry = lib.getExe (
              pkgs.writeShellApplication {
                name = "gitignore-baseline";
                runtimeInputs = [ pkgs.gnugrep ];
                text = ''
                  if [ ! -f .gitignore ]; then
                    echo "Missing .gitignore" >&2
                    exit 1
                  fi
                  missing=0
                  for line in result 'result-*' .direnv/ .envrc.local .pre-commit-config.yaml; do
                    if ! grep -Fxq -- "$line" .gitignore; then
                      echo ".gitignore missing required baseline entry: $line" >&2
                      missing=1
                    fi
                  done
                  exit "$missing"
                '';
              }
            );
            pass_filenames = false;
            always_run = true;
          };
          editorconfig-checker = {
            enable = lib.mkDefault true;
            excludes = [
              "\\.age$"
              "\\.lock$"
              "^LICENSE\\.md$"
              "\\.nix$"
            ];
          };
          rumdl = {
            enable = lib.mkDefault true;
            excludes = [
              "^LICENSE\\.md$"
              "^\\.github/.*"
            ];
            settings.configuration = {
              global = {
                # git-hooks.nix passes --config from read-only /nix/store
                cache = false;
                editorconfig = true;
                disable = [
                  "MD005" # rumdl counts tabs as 1 char here vs 4 cols in MD007
                  "MD010"
                  "MD013"
                  "MD041"
                  "MD077" # CommonMark expands tabs to 4 columns
                ];
              };
              MD007 = {
                # CommonMark expands tabs to 4 columns (1 tab per nesting level)
                indent = 4;
              };
              MD009 = {
                hard-break-style = "backslash";
              };
              MD024 = {
                siblings-only = true;
              };
              MD033 = {
                allowed-elements = [
                  "a"
                  "abbr"
                  "br"
                  "dd"
                  "details"
                  "div"
                  "dl"
                  "dt"
                  "img"
                  "ins"
                  "kbd"
                  "li"
                  "mark"
                  "ol"
                  "p"
                  "picture"
                  "source"
                  "sub"
                  "summary"
                  "sup"
                  "table"
                  "tbody"
                  "td"
                  "th"
                  "thead"
                  "tr"
                  "ul"
                ];
              };
            };
          };
        };

        devShells.template = pkgs.mkShell {
          inputsFrom = [ config.pre-commit.devShell ];
          inherit (config.templateNix.devShell) packages;
        };

        devShells.default = lib.mkDefault config.devShells.template;
      };
    }
  );
}
