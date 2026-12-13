# Template-Nix

Reusable [flake-parts](https://flake.parts) modules providing the formatting, linting, and pre-commit defaults for [Malix-Labs/Template](https://github.com/Malix-Labs/Template).

## Exported `flakeModules`

- `default`: `systems`, `git-hooks.nix`, `nixfmt`, `deadnix`, `statix`, `gitleaks`, `editorconfig-checker`, and `rumdl`.
- `github-actions`: `actionlint` and `zizmor` (with configurable `templateNix.zizmor.policies`).
- `nushell`: `nufmt`, `nu-check`, `nu-lint`, and `\.nu$` exclude for `editorconfig-checker`.

## Usage

```nix
{
	inputs = {
		nixpkgs.url = "https://channels.nixos.org/nixos-unstable/nixexprs.tar.zst";
		flake-parts = {
			url = "github:hercules-ci/flake-parts";
			inputs.nixpkgs-lib.follows = "nixpkgs";
		};
		template-nix = {
			url = "github:Malix-Labs/Template-Nix";
			inputs = {
				nixpkgs.follows = "nixpkgs";
				flake-parts.follows = "flake-parts";
			};
		};
	};

	outputs = inputs@{ flake-parts, ... }:
		flake-parts.lib.mkFlake { inherit inputs; } {
			imports = [
				inputs.template-nix.flakeModules.default
				inputs.template-nix.flakeModules.github-actions
				# inputs.template-nix.flakeModules.nushell
			];

			perSystem = { config, pkgs, ... }: {
				templateNix.zizmor.policies."Malix-Labs/*" = "ref-pin";

				devShells.default = pkgs.mkShell {
					inputsFrom = [ config.pre-commit.devShell ];
					packages = with pkgs; [ gh ];
				};
			};
		};
}
```
