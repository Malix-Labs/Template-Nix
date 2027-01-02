{ lib, ... }:
{
  perSystem =
    { pkgs, ... }:
    {
      templateNix.devShell.packages = with pkgs; [
        nushell
      ];

      pre-commit.settings.hooks = {
        nufmt.enable = lib.mkDefault true;
        nu-check.enable = lib.mkDefault true;
        nu-lint.enable = lib.mkDefault true;
        editorconfig-checker.excludes = [
          "\\.nu$"
        ];
      };
    };
}
