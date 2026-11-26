{
  inputs = {
    # TODO: Remove when https://github.com/NixOS/nixpkgs/pull/590854 and
    # https://github.com/NixOS/nixpkgs/pull/586339 arrive to unstable
    nixpkgs.url = "https://channels.nixos.org/nixos-unstable-small/nixexprs.tar.zst";
    # nixpkgs.url = "https://channels.nixos.org/nixos-unstable/nixexprs.tar.zst";
    mnw.url = "github:Gerg-L/mnw";
  };

  outputs =
    {
      self,
      nixpkgs,
      mnw,
    }:
    let
      inherit (nixpkgs) lib;
      supportedSystems = [ "x86_64-linux" ];
      forAllSystems =
        function:
        lib.genAttrs supportedSystems (
          system:
          function (
            import nixpkgs {
              localSystem = system;
              config.allowUnfree = true;
            }
          )
        );
    in
    {
      packages = forAllSystems (pkgs: {
        default = import ./default.nix { inherit pkgs mnw; };
      });

      devShells = forAllSystems (pkgs: {
        default = pkgs.mkShellNoCC {
          packages = lib.singleton self.packages.${pkgs.stdenv.hostPlatform.system}.default.devMode;
        };
      });
    };
}
