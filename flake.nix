{
  description = "Reusable flake-parts dev, formatting, and linting defaults for Malix-Labs/Template";

  inputs = {
    nixpkgs.url = "https://channels.nixos.org/nixos-unstable/nixexprs.tar.zst";

    flake-parts = {
      url = "github:hercules-ci/flake-parts";
      inputs.nixpkgs-lib.follows = "nixpkgs";
    };

    systems.url = "github:nix-systems/default";

    git-hooks = {
      url = "github:cachix/git-hooks.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  nixConfig = {
    extra-experimental-features = [
      "nix-command"
      "flakes"
      "pipe-operators"
    ];
    lint-url-literals = "warn";
    log-lines = 50;
  };

  outputs =
    inputs@{ flake-parts, ... }:
    let
      flakeModules = {
        default = import ./modules/default.nix {
          inherit (inputs) git-hooks systems;
        };
        github-actions = ./modules/github-actions.nix;
        nushell = ./modules/nushell.nix;
      };
    in
    flake-parts.lib.mkFlake { inherit inputs; } {
      imports = [
        flakeModules.default
        flakeModules.github-actions
      ];

      flake = {
        inherit flakeModules;
      };

      perSystem =
        {
          config,
          pkgs,
          ...
        }:
        {
          templateNix.zizmor.policies."Malix-Labs/*" = "ref-pin";

          devShells.default = pkgs.mkShell {
            inputsFrom = [ config.pre-commit.devShell ];
            packages = with pkgs; [
              gh
            ];
          };
        };
    };
}
