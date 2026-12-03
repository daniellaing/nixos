{config, ...} @ outer: {
  users.daniel.sops = {osConfig, ...}: {
    imports = with outer.config.modules; [sops];
  };
}
