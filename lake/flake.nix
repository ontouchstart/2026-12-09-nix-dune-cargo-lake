{
  description = "Simple Lean 4 Project";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
  };

  outputs = { self, nixpkgs }:
    let
      systems = [ "x86_64-linux" "aarch64-linux" "x86_64-darwin" "aarch64-darwin" ];
    in
    {
      devShells = nixpkgs.lib.genAttrs systems (system:
        let
          pkgs = import nixpkgs { inherit system; };
        in
        {
          # This 'default' key is what nix develop looks for
          default = pkgs.mkShell {
            buildInputs = [ pkgs.lean4 ];
          };
        });
    };
}

