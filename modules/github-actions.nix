{
  nixpkgs-arbitre,
}:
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
      system,
      ...
    }:
    let
      cfg = config.templateNix.arbitre;
      inherit (nixpkgs-arbitre.legacyPackages.${system}) arbitre;
    in
    {
      options.templateNix.arbitre.configuration = lib.mkOption {
        type = lib.types.attrs;
        default = { };
        description = "Extra arbitre.yaml configuration merged with the default unpinned-uses policies via lib.recursiveUpdate.";
      };

      config = {
        templateNix.devShell.packages = with pkgs; [
          gh
        ];

        pre-commit.settings.hooks.arbitre = {
          enable = lib.mkDefault true;
          package = arbitre;
          settings.configuration = lib.recursiveUpdate {
            rules = {
              dependabot-cooldown.days = 3;
              unpinned-uses.policies = {
                "Malix-Labs/*" = "ref-pin";
                "*" = "hash-pin";
              };
            };
          } cfg.configuration;
          extraPackages = with pkgs; [
            shellcheck
          ];
        };
      };
    }
  );
}
