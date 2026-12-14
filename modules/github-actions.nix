{
  lib,
  flake-parts-lib,
  ...
}:
{
  options.perSystem = flake-parts-lib.mkPerSystemOption (
    {
      config,
      pkgs,
      ...
    }:
    let
      cfg = config.templateNix.zizmor;
    in
    {
      options.templateNix.zizmor.policies = lib.mkOption {
        type = lib.types.attrsOf lib.types.str;
        default = { };
        description = "Extra unpinned-uses policies merged with the default '\"*\" = \"hash-pin\"' policy.";
      };

      config = {
        templateNix.devShell.packages = with pkgs; [
          gh
        ];

        pre-commit.settings.hooks = {
          actionlint.enable = lib.mkDefault true;
          zizmor = {
            enable = lib.mkDefault true;
            args = [
              "--config"
              "${(pkgs.formats.yaml { }).generate "zizmor.yml" {
                rules.unpinned-uses.config.policies = {
                  "Malix-Labs/*" = "ref-pin";
                  "*" = "hash-pin";
                }
                // cfg.policies;
              }}"
            ];
          };
        };
      };
    }
  );
}
