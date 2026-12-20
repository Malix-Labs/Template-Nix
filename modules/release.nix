{
  perSystem =
    { pkgs, ... }:
    {
      templateNix.devShell.packages = with pkgs; [
        cocogitto
        git-cliff
      ];
    };
}
