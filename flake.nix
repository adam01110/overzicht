{
  description = "Quickshell overview.";

  outputs = {self, ...} @ args: let
    inputs =
      (import ./.tack {
        overrides = args.tackOverrides or {};
        flakeInputs = args;
      })
      // {
        self = self // {inherit inputs;};
      };
  in
    inputs.flake-parts.lib.mkFlake {inherit inputs;} {
      systems = inputs.nixpkgs.lib.systems.flakeExposed;
      imports = with inputs; [(import-tree ./nix/modules)];
    };
}
