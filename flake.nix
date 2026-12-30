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
              rev = "5eb48cb193317a6ea793f4489a799b0647e3f7cf";
              hash = "sha256-Jmf7ZHDK0HAD5rrsl/WuzlMSaxpcKvsC1YAWxIEgFcU=";
            };
            cargoHash = "sha256-FS9b7vkGtdtSc0xzJV6+s8tV1jLrBLsSoF/t5hf/21w=";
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
