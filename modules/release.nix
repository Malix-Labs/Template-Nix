{ lib, ... }:
{
  perSystem =
    { pkgs, ... }:
    {
      templateNix.devShell.packages = with pkgs; [
        cocogitto
        git-cliff
      ];

      pre-commit.settings.hooks.cog = {
        enable = lib.mkDefault true;
        name = "cog";
        entry = "${lib.getExe pkgs.cocogitto} verify --ignore-merge-commits --ignore-fixup-commits --file";
        stages = [ "commit-msg" ];
      };
    };
}
