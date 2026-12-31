{inputs, ...}: {
  imports = [inputs.treefmt-nix.flakeModule];

  perSystem = _: {
    treefmt = {
      projectRootFile = "flake.nix";

      programs = {
        # keep-sorted start block=yes
        alejandra.enable = true;
        deadnix.enable = true;
        keep-sorted.enable = true;
        nixf-diagnose.enable = true;
        qmlformat.enable = true;
        rumdl-format.enable = true;
        statix.enable = true;
        yamlfmt = {
          enable = true;
          settings.formatter.include_document_start = true;
        };
        yamllint.enable = true;
        # keep-sorted end
      };

      settings = {
        global.excludes = [
          # keep-sorted start
          ".tack/*"
          # keep-sorted end
        ];
      };
    };
  };
}
