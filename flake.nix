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

    # Temporary until https://github.com/NixOS/nixpkgs/pull/604031 lands in nixos-unstable
    nixpkgs-arbitre.url = "github:NixOS/nixpkgs/pull/604031/head";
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
        base = flake-parts.lib.importApply ./modules/base.nix {
          inherit (inputs) git-hooks systems;
        };
        github-actions = flake-parts.lib.importApply ./modules/github-actions.nix {
          inherit (inputs) nixpkgs-arbitre;
        };
        nushell = ./modules/nushell.nix;
        release = ./modules/release.nix;
        default.imports = with flakeModules; [
          base
          github-actions
          release
        ];
      };
    in
    flake-parts.lib.mkFlake { inherit inputs; } {
      imports = with flakeModules; [ default ];

      flake = {
        inherit flakeModules;
      };
    };
}
