{
  config,
  lib,
  moduleWithSystem,
  ...
}: {
  flake-file.inputs.my_neovim = {
    url = "github:daniellaing/neovim";
  };

  users.daniel.core = {
    imports = with config.modules; [
      home-manager
    ];

    home-manager.users.daniel = let
      homeDirectory = "/home/daniel";
    in {
      home = {
        inherit homeDirectory;
        username = "daniel";
        stateVersion = "23.05";
      };

      xdg = {
        enable = true;

        userDirs.setSessionVariables = false;
        cacheHome = homeDirectory + "/.cache";
        configHome = homeDirectory + "/.config";
        dataHome = homeDirectory + "/.local/share";
        stateHome = homeDirectory + "/.local/state";
        userDirs = {
          enable = true;
          createDirectories = true;
          desktop = homeDirectory + "";
          documents = homeDirectory + "/archive";
          download = homeDirectory + "/downloads";
          music = homeDirectory + "/archive/media/music";
          pictures = homeDirectory + "/archive/media/pictures";
          publicShare = homeDirectory + "/archive/public";
          templates = homeDirectory + "/archive/templates";
          videos = homeDirectory + "/archive/media/video";
        };
      };
    };
  };

  users.daniel.base =
    moduleWithSystem
    ({
      inputs',
      pkgs,
      ...
    }: {
      imports =
        (with config.modules; [
          sops
          xf86
        ])
        ++ (with config.users.daniel; [
          syncthing
          zsh
        ]);

      home-manager.users.daniel = lib.mkMerge [
        # Bat pager
        {
          home.sessionVariables.PAGER = lib.getExe pkgs.bat;
          home.sessionVariables.MANPAGER = "${lib.getExe pkgs.bat} -l man -p --strip-ansi=auto";
        }

        (
          # ---   Neovim   ---
          let
            nvim = inputs'.my_neovim.packages.default;
            nvimBin = lib.getExe nvim;
          in {
            home = {
              packages = [nvim];
              sessionVariables = {
                EDITOR = nvimBin;
                SUDO_EDITOR = nvimBin;
              };
            };
            xdg = {
              desktopEntries = {
                neovim = {
                  name = "Neovim";
                  genericName = "Text Editor";
                  comment = "Hyperextensible Vim-based text editor";
                  exec = nvimBin + " %U";
                  terminal = true;
                  categories = ["Utility" "TextEditor" "ConsoleOnly"];
                  mimeType = ["text/*"];
                };
              };
              mimeApps.defaultApplications = {
                "text/*" = "neovim.desktop";
              };
            };
          }
        )

        # ---   tmux   ---
        ({config, ...}: {
          programs.tmux = {
            enable = true;
            escapeTime = 10;
            keyMode = "vi";
            clock24 = true;
            terminal = "tmux-256color";
            extraConfig = ''
              # Vim keys for pane navigation
              bind h select-pane -L
              bind j select-pane -D
              bind k select-pane -U
              bind l select-pane -R

              # Vim keys in copy mode
              bind-key -T copy-mode-vi v send-keys -X begin-selection
              bind-key -T copy-mode-vi V send-keys -X select-line
              bind-key -T copy-mode-vi y send-keys -X copy-selection-and-cancel

              # Open new panes and windows in same directory as current
              bind '"' split-window -c "#{pane_current_path}"
              bind % split-window -h -c "#{pane_current_path}"
              bind c new-window -c "#{pane_current_path}"

              # Enable passthrough
              set -g allow-passthrough on
              set -ga update-environment TERM
              set -ga update-environment TERM_PROGRAM

              # Other
              set-option -g focus-events on
              set-option -a terminal-features '${config.home.sessionVariables.TERM or "xterm-256colour"}:RGB'
            '';
          };
        })

        # ---   Yazi   ---
        {
          programs.yazi = {
            enable = true;
            enableZshIntegration = true;
            shellWrapperName = "y";
          };
          xf86.explorer.cmd = lib.getExe pkgs.yazi;
        }

        # ---   Other packages   ---
        {
          home.packages = with pkgs; [
            btop
            entr
            keepassxc
            vimv
            yt-dlp
          ];
        }
      ];
    });
}
