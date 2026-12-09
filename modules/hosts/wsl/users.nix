{config, ...} @ outer: {
  hosts.wsl.users = {
    daniel = {config, ...}: {
      imports = with outer.config.users.daniel; [
        core
        base

        development
        syncthing
        zsh
      ];

      users.users.daniel = {
        isNormalUser = true;
        description = "Daniel Laing";
        extraGroups = [
          "wheel"
          "sops"
        ];
      };

      home-manager.users.daniel = {config, ...}: {
        sops.secrets = {
          "accord-ssh/id_ed25519.pub" = {
            path = "${config.home.homeDirectory}/.ssh/id_ed25519.pub";
          };
          "accord-ssh/id_ed25519" = {
            path = "${config.home.homeDirectory}/.ssh/id_ed25519";
          };
          "personal-ssh/id_ed25519.pub" = {
            path = "${config.home.homeDirectory}/.ssh/id_ed25519_personal.pub";
          };
          "personal-ssh/id_ed25519" = {
            path = "${config.home.homeDirectory}/.ssh/id_ed25519_personal";
          };
        };
      };
    };
  };
}
