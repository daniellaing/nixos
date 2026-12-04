{config, ...} @ outer: {
  users.daniel.sops = {
    imports = with outer.config.modules; [sops];

    home-manager.users.daniel.sops.secrets = {
      # Accord
      "accord-ssh/id_ed25519.pub" = {
        path = "/home/daniel/.ssh/id_ed25519.pub";
      };
      "accord-ssh/id_ed25519" = {
        path = "/home/daniel/.ssh/id_ed25519";
      };

      "accord-ssh/id_mldsa44_ed25519.pub" = {
        path = "/home/daniel/.ssh/id_mldsa44_ed25519.pub";
      };
      "accord-ssh/id_mldsa44_ed25519" = {
        path = "/home/daniel/.ssh/id_mldsa44_ed25519";
      };

      # Personal
      "personal-ssh/id_ed25519.pub" = {
        path = "/home/daniel/.ssh/id_ed25519_personal.pub";
      };
      "personal-ssh/id_ed25519" = {
        path = "/home/daniel/.ssh/id_ed25519_personal";
      };
    };
  };
}
