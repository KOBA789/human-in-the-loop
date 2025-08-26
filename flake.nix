{
  description = "Human-in-the-loop MCP server";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    crane = {
      url = "github:ipetkov/crane";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs = { self, nixpkgs, crane, flake-utils, ... }:
    flake-utils.lib.eachDefaultSystem (system:
    let
      pkgs = import nixpkgs { inherit system; };
      craneLib = crane.mkLib pkgs;
      
      src = craneLib.cleanCargoSource (craneLib.path ./.);
      
      # Build just the dependencies first (cached separately)
      cargoArtifacts = craneLib.buildDepsOnly {
        inherit src;
        buildInputs = with pkgs; [ openssl ];
        nativeBuildInputs = with pkgs; [ pkg-config ];
      };
      
      # Build the actual binary (reuses dependency cache)
      humanInTheLoop = craneLib.buildPackage {
        inherit cargoArtifacts src;
        buildInputs = with pkgs; [ openssl ];
        nativeBuildInputs = with pkgs; [ pkg-config ];
      };
    in {
      apps.default = {
        type = "app";
        program = "${humanInTheLoop}/bin/human-in-the-loop";
      };
      
      packages.default = humanInTheLoop;
    });
}

