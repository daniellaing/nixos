{
  inputs,
  rootPath,
  ...
} @ outer: {
  flake-file.inputs.sops-nix = {
    url = "github:Mic92/sops-nix";
  };

  modules.sops = {
    lib,
    pkgs,
    ...
  }: {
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
          validateSopsFiles = false;
        };

        home.packages = [
          (
            pkgs.writeShellApplication {
              name = "write-sops";
              runtimeInputs = with pkgs; [
                coreutils # chown chmod cat cp
                sops
              ];
              text = ''
                usage() { printf "Usage:\n\t%s [secrets-directory] [public-key-path] [private-key-path]\n" "$0" 1>&2; exit 1; }

                # [ "$(id -u)" -ne 0 ] && ( printf "Please rerun as sudo\n"; usage; )

                # Test valid arguments were given
                if [ -z "$1" ] || ! { [ -d "$1" ] ; }; then
                  usage
                fi
                if [ -z "$2" ] || ! { [ -f "$2" ] ; }; then
                  usage
                fi
                if [ -z "$3" ] || ! { [ -f "$3" ] ; }; then
                  usage
                fi

                if ! { [ -d ${sopsDir} ] ; }; then
                  printf "Error: Sops directory (${sopsDir}) does not yet exist."
                  usage
                fi


                printf "Writing new sops file at %s\n" "${defaultSopsFile}"
                nix eval --raw --file ${(lib.path.append rootPath "modules/aspects/sops/_mk-sops.nix")} --apply "f: f {
                  lib = import <nixpkgs/lib>;
                  root = $1;
                }" | sops encrypt --age "$(cat "$2")" --filename-override "${sopsFilename}" --output "${defaultSopsFile}"
                chmod 600 "${defaultSopsFile}"

                cp -v "$3" ${keyFile}
                chmod 600 "${keyFile}"

              '';
            }
          )
        ];
      })
    ];

    # Patch sops to fix the bugs smh
    nixpkgs.overlays = [
      (
        final: prev: {
          sops = prev.sops.overrideAttrs (finalAttrs: prevAttrs: {
            pname = prevAttrs.pname + "-patched";
            patches =
              (prevAttrs.patches or [])
              ++ [(lib.path.append rootPath "modules/aspects/sops/2262.patch")];
          });
        }
      )
    ];
  };
}
