{inputs, ...}: {
  flake-file.inputs.git-hooks = {
    url = "github:cachix/git-hooks.nix";
  };

  imports = [
    inputs.git-hooks.flakeModule
  ];

  perSystem = {config, ...}: {
    devShells.pre-commit = config.pre-commit.devShell;
    pre-commit = {
      check.enable = false;
      settings.hooks = {
        # keep-sorted start block=yes
        actionlint.enable = true;
        keep-sorted.enable = true;
        ripsecrets.enable = true;
        typos.enable = true;
        # keep-sorted end
      };
    };
  };
}
