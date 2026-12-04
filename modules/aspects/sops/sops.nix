{
  inputs,
  rootPath,
  ...
}: let
  sopsDir = "/var/lib/sops";
  scriptName = "write-sops";
  defaultSopsFormat = "json";
  # ------------
  sopsFilename = "secrets.${defaultSopsFormat}";
  defaultSopsFile = "${sopsDir}/${sopsFilename}";
  keyFile = "${sopsDir}/key.txt";
in {
  flake-file.inputs.sops-nix = {
    url = "github:Mic92/sops-nix";
  };

  modules.sops = {lib, ...}: {
    imports = [inputs.sops-nix.nixosModules.default];

    sops = {
      inherit defaultSopsFile defaultSopsFormat;
      validateSopsFiles = false;
      age = {inherit keyFile;};
    };

    users.groups.sops = {};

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

    # environment.systemPackages = (with self'.packages; [write-sops]) ++ (with pkgs; [sops]);

    # _module.args.mkUserSecret = user: cfg: (lib.recursiveUpdate {
    #     owner = config.users.users."${user}".name;
    #     group = config.users.users."${user}".group;
    #   }
    #   cfg);
  };

  # perSystem = {
  #   lib,
  #   pkgs,
  #   ...
  # }: {
  #   packages."${scriptName}" = pkgs.writeShellApplication {
  #     name = scriptName;
  #     runtimeInputs = with pkgs; [
  #       coreutils # chown chmod cat cp
  #       # sops
  #       (
  #         sops.overrideAttrs (finalAttrs: prevAttrs: {
  #           pname = prevAttrs.pname + "-patched";
  #           patches =
  #             (prevAttrs.patches or [])
  #             ++ [(lib.path.append rootPath "modules/aspects/sops/2262.patch")];
  #         })
  #       )
  #     ];
  #     text = ''
  #       usage() { printf "Usage:\n\t%s [secrets-directory] [public-key-path] [private-key-path]\n" "$0" 1>&2; exit 1; }
  #
  #       set-perms() {
  #         chown -R root:sops ${sopsDir}
  #         chmod -R 660 ${sopsDir}
  #         chmod 770 ${sopsDir}
  #       }
  #
  #       [ "$(id -u)" -ne 0 ] && ( printf "Please rerun as sudo\n"; usage; )
  #
  #       # Test valid arguments were given
  #       if [ -z "$1" ] || ! { [ -d "$1" ] ; }; then
  #         usage
  #       fi
  #       if [ -z "$2" ] || ! { [ -f "$2" ] ; }; then
  #         usage
  #       fi
  #       if [ -z "$3" ] || ! { [ -f "$3" ] ; }; then
  #         usage
  #       fi
  #
  #       if ! { [ -d ${sopsDir} ] ; }; then
  #         printf "Initialising secrerts directory at ${sopsDir}\n"
  #         mkdir -p ${sopsDir}
  #       fi
  #
  #
  #       printf "Writing new sops file at %s\n" "${defaultSopsFile}"
  #       nix eval --raw --file ${(lib.path.append rootPath "modules/aspects/sops/_mk-sops.nix")} --apply "f: f {
  #         lib = import <nixpkgs/lib>;
  #         root = $1;
  #       }" | sops encrypt --age "$(cat "$2")" --filename-override "${sopsFilename}" --output "${defaultSopsFile}"
  #       cp -v "$3" ${keyFile}
  #
  #       set-perms
  #     '';
  #   };
  # };
}
