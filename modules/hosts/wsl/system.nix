{config, ...} @ outer: {
  hosts.wsl.modules.system = {lib, ...}: {
    system.stateVersion = "23.05"; # Do not change, ever
    imports = with outer.config.modules; [
      core
      base

      sops
      development
      home-manager
      zsh
    ];

    networking.networkmanager.enable = lib.mkForce false;

    # Fixes that weird issue with nvim on wsl
    environment.sessionVariables.NVIM_NOTTYFAST = 1;
  };
}
