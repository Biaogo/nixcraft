{
  description = "nixcraft — Nix flake packaging the *Craft desktop apps from official Linux release binaries";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs =
    {
      self,
      nixpkgs,
    }:
    let
      inherit (nixpkgs) lib;
      systems = [
        "x86_64-linux"
        "aarch64-linux"
      ];
      sources = builtins.fromJSON (builtins.readFile ./pkgs/sources.json);

      mkAll =
        pkgs:
        let
          system = pkgs.stdenv.hostPlatform.system;
          mkCraftBin = pkgs.callPackage ./pkgs/mk-craft-bin.nix { };
          mkArtcraftBin = pkgs.callPackage ./pkgs/mk-artcraft-bin.nix { };
          mkDebBin = pkgs.callPackage ./pkgs/mk-deb-bin.nix { };
          mkAppImageBin = pkgs.callPackage ./pkgs/mk-appimage-bin.nix { };

          available = lib.filterAttrs (_: spec: (spec.platforms or { }) ? ${system}) sources;

          mkPkg =
            name: spec:
            let
              plat = spec.platforms.${system};
              builder =
                if (spec.format or "tarball") == "artcraft" then
                  mkArtcraftBin
                else if (spec.format or "tarball") == "deb" then
                  mkDebBin
                else if (spec.format or "tarball") == "appimage" then
                  mkAppImageBin
                else
                  mkCraftBin;
              args = {
                pname = name;
                inherit (spec) repo version description;
                inherit (plat) url hash;
                platforms = builtins.attrNames spec.platforms;
              }
              // lib.optionalAttrs (spec ? homepage) { inherit (spec) homepage; }
              // lib.optionalAttrs (spec ? license) { inherit (spec) license; }
              // lib.optionalAttrs (spec ? mainProgram) { inherit (spec) mainProgram; };
            in
            builder args;

          named = lib.mapAttrs mkPkg available;
        in
        named
        // {
          all = pkgs.symlinkJoin {
            name = "nixcraft-all";
            paths = builtins.attrValues named;
          };
        };

      forAllSystems = f: lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});
    in
    {
      overlays.default =
        _final: prev:
        let
          # Built from `prev`: `mkAll final` reads final.stdenv.hostPlatform.system,
          # which recurses into this overlay's own evaluation (infinite recursion).
          p = mkAll prev;
        in
        removeAttrs p [ "all" ] // { nixcraft-all = p.all; };

      packages = forAllSystems (
        pkgs:
        let
          p = mkAll pkgs;
        in
        p // { default = p.all; }
      );

      apps = forAllSystems (
        pkgs:
        let
          system = pkgs.stdenv.hostPlatform.system;
        in
        lib.mapAttrs
          (_: drv: {
            type = "app";
            program = lib.getExe drv;
            meta = {
              inherit (drv.meta) description;
            };
          })
          (
            removeAttrs self.packages.${system} [
              "all"
              "default"
            ]
          )
      );

      nixosModules.clash-verge-rev = import ./module.nix self;

      formatter = forAllSystems (pkgs: pkgs.nixfmt-tree);
    };
}
