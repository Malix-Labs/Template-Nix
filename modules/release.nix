{ lib, ... }:
{
  perSystem =
    { pkgs, ... }:
    {
      templateNix.devShell.packages = with pkgs; [
        cocogitto
        git-cliff
      ];

      pre-commit.settings.hooks.cocogitto.enable = lib.mkDefault true;
    };
}
