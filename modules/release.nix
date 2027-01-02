{ lib, flake-parts-lib, ... }:
{
  options.perSystem = flake-parts-lib.mkPerSystemOption (
    {
      config,
      pkgs,
      ...
    }:
    let
      cfg = config.templateNix.release;
    in
    {
      options.templateNix.release.enable = lib.mkEnableOption "automated SemVer releases with cocogitto and git-cliff";

      config = {
        templateNix.devShell.packages = lib.optionals cfg.enable (
          with pkgs;
          [
            cocogitto
            git-cliff
          ]
        );

        packages = lib.mkIf cfg.enable {
          cog-config = (pkgs.formats.toml { }).generate "cog.toml" {
            tag_prefix = "v";
            disable_changelog = true;
            ignore_merge_commits = true;
            pre_bump_hooks = [
              "if [ -f CHANGELOG.md ]; then git-cliff --tag v{{version}} --unreleased --prepend CHANGELOG.md; else git-cliff --tag v{{version}} --output CHANGELOG.md; fi"
              "${lib.getExe pkgs.rumdl} fmt --silent CHANGELOG.md"
            ];
          };
        };

        pre-commit.settings.hooks.cog = {
          enable = lib.mkDefault true;
          name = "cog";
          entry = "${lib.getExe pkgs.cocogitto} verify --ignore-merge-commits --ignore-fixup-commits --file";
          stages = [ "commit-msg" ];
        };
      };
    }
  );
}
