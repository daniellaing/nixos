{inputs, ...}: {
  flake-file.inputs.devshell = {
    url = "github:numtide/devshell";
  };

  imports = [
    inputs.devshell.flakeModule
  ];

  perSystem = {config, ...}: {
    devshells.default = {
      devshell.startup.pre-commit.text = config.pre-commit.installationScript;

      packages = [config.pre-commit.settings.package];

      commands = [
        {
          package = "nh";
          help = "the Nix helper";
        }
      ];
    };
  };
}
