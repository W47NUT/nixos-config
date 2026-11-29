{ inputs, self }:
let
  mkHost =
    path:
    inputs.nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      specialArgs = { inherit inputs self; };
      modules = [ path ];
    };
in
{
  xana-dell = mkHost ./x86_64-linux/xana-dell;
  aorus = mkHost ./x86_64-linux/aorus;
}
