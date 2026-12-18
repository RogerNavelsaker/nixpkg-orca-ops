{
  description = "orca-ops: Batch fan-out and cleanup companion for orca-ide";

  nixConfig = {
    extra-substituters = [ "https://cache.nixos.org" "https://rogernavelsaker.cachix.org" ];
    extra-trusted-public-keys = [ "rogernavelsaker.cachix.org-1:n1DtzMNhA9Rz4Kg3xlXOi/KceULu8VrMbs9WXyMFQNQ=" ];
  };

  outputs = { self, nixpkgs }:
    let
      systems = [ "x86_64-linux" ];
      forAllSystems = nixpkgs.lib.genAttrs systems;
      packagesFor = system:
        let
          pkgs = import nixpkgs { inherit system; };
          orca-ops = pkgs.rustPlatform.buildRustPackage {
            pname = "orca-ops";
            version = "0.1.0";
            src = pkgs.fetchFromGitHub {
              owner = "RogerNavelsaker";
              repo = "orca-ops";
              rev = "18c0f94";
              hash = "sha256-eTZduNfVx9GqApOvJQO4GTgterOszsFkXmNhzmaK9T8=";
            };
            cargoHash = "sha256-p2DuZIl3CKhVGdXLNyVtHX7Y0BMAvKxmKf2/Vdwjjv4=";
            meta = {
              description = "Batch fan-out and cleanup companion for orca-ide";
              license = with pkgs.lib.licenses; [ mit asl20 ];
              mainProgram = "orca-ops";
            };
          };
        in { inherit orca-ops; };
    in {
      packages = forAllSystems (system: packagesFor system // { default = (packagesFor system).orca-ops; });
      apps = forAllSystems (system: {
        default = { type = "app"; program = "${(packagesFor system).orca-ops}/bin/orca-ops"; };
        orca-ops = { type = "app"; program = "${(packagesFor system).orca-ops}/bin/orca-ops"; };
      });
      checks = forAllSystems (system: packagesFor system);
    };
}
