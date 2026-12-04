{inputs, ...} @ outer: {
  flake-file.inputs.sops-nix = {
    url = "github:Mic92/sops-nix";
  };

  modules.sops-hm = {pkgs, ...}: {
    imports = with outer.config.modules; [home-manager];

    home-manager.sharedModules = [
      inputs.sops-nix.homeManagerModules.sops
      ({
        config,
        lib,
        ...
      }: let
        sopsDir = "${config.xdg.stateHome}/sops";
        keyFile = "${sopsDir}/key.txt";
        defaultSopsFormat = "json";
        sopsFilename = "secrets.${defaultSopsFormat}";
        defaultSopsFile = "${sopsDir}/${sopsFilename}";
      in {
        home.activation.prepareSopsDirectory = lib.hm.dag.entryAfter ["writeBoundary"] ''
          run ${lib.getExe' pkgs.coreutils "mkdir"} -p -m 700 -- ${lib.escapeShellArg sopsDir}
        '';

        sops = {
          inherit defaultSopsFile defaultSopsFormat;
          age = {inherit keyFile;};
        };
      })
    ];
  };
}
