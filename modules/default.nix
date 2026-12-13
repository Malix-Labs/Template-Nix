{
  git-hooks,
  systems,
}:
{ lib, ... }:
{
  imports = [
    git-hooks.flakeModule
  ];

  systems = lib.mkDefault (import systems);

  perSystem = {
    pre-commit.settings.hooks = {
      nixfmt.enable = lib.mkDefault true;
      deadnix.enable = lib.mkDefault true;
      statix.enable = lib.mkDefault true;
      gitleaks.enable = lib.mkDefault true;
      editorconfig-checker = {
        enable = lib.mkDefault true;
        excludes = [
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
            cache = lib.mkDefault false;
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
            indent = lib.mkDefault 4;
          };
          MD009 = {
            hard-break-style = lib.mkDefault "backslash";
          };
          MD024 = {
            siblings-only = lib.mkDefault true;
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
  };
}
