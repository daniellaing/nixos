{config, ...}: {
  hosts.dellG5.users = {
    daniel = {pkgs, ...}: {
      imports = with config.users.daniel; [
        core
        base
        gui

        development
        music
        thunderbird
        offlineEmail
        zsh
      ];

      users.users.daniel = {
        isNormalUser = true;
        description = "Daniel Laing";
        extraGroups = [
          "wheel"
          "networkmanager"
          "sops"
        ];
      };

      home-manager.users.daniel = {config, ...}: {
        home.packages = with pkgs; [steam];

        sops.secrets = {
          "personal-ssh/id_ed25519.pub" = {
            path = "${config.home.homeDirectory}/.ssh/id_ed25519.pub";
          };
          "personal-ssh/id_ed25519" = {
            path = "${config.home.homeDirectory}/.ssh/id_ed25519";
          };
        };
      };
    };
  };
}
