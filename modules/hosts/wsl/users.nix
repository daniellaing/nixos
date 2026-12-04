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

      # sops.secrets = {
      #   # Accord
      #   "accord-ssh/id_ed25519.pub" = {
      #     owner = config.users.users.daniel.name;
      #     group = config.users.users.daniel.group;
      #     path = "/home/daniel/.ssh/id_ed25519.pub";
      #   };
      #   "accord-ssh/id_ed25519" = {
      #     owner = config.users.users.daniel.name;
      #     group = config.users.users.daniel.group;
      #     path = "/home/daniel/.ssh/id_ed25519";
      #   };
      #
      #   "accord-ssh/id_mldsa44_ed25519.pub" = {
      #     owner = config.users.users.daniel.name;
      #     group = config.users.users.daniel.group;
      #     path = "/home/daniel/.ssh/id_mldsa44_ed25519.pub";
      #   };
      #   "accord-ssh/id_mldsa44_ed25519" = {
      #     owner = config.users.users.daniel.name;
      #     group = config.users.users.daniel.group;
      #     path = "/home/daniel/.ssh/id_mldsa44_ed25519";
      #   };
      #
      #   # Personal
      #   "personal-ssh/id_ed25519.pub" = {
      #     owner = config.users.users.daniel.name;
      #     group = config.users.users.daniel.group;
      #     path = "/home/daniel/.ssh/id_ed25519_personal.pub";
      #   };
      #   "personal-ssh/id_ed25519" = {
      #     owner = config.users.users.daniel.name;
      #     group = config.users.users.daniel.group;
      #     path = "/home/daniel/.ssh/id_ed25519_personal";
      #   };
      # };
    };
  };
}
