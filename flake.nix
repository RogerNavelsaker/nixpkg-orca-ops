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
              rev = "433ab42086c7e573756aa915155abf0f11c59099";
              hash = "sha256-t5/iA+NIP+5LbFfni7eAe2RDutc7WLRM2l2C/c7ZMYc=";
            };
            cargoHash = "sha256-HUyDC3bYHSVWDI7GRQSUFO3ubJ0TmgpzZ9I1dBk/C4U=";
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
