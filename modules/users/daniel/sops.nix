{config, ...} @ outer: {
  users.daniel.sops = {
    imports = with outer.config.modules; [sops];
  };
}
