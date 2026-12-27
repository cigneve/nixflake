{
  inputs,
  cig,
  ...
}:
let
  name = "Yusuf Said Aktan";
  email = "contact@aktan.org";
  username = "baba";
in
{
  den.aspects.baba.includes = with cig; [
    shells._.fish
    editors._.helix
    terminal._.ghostty
    mpv
    git
    yazi
    jj
    fzf
    ai-coding
    tmux
    activitywatch
  ];
  den.aspects.baba.homeManager =
    {
      pkgs,
      lib,
      inputs',
      ...
    }:
    {
      imports = [
        inputs.sops-nix.homeManagerModule
      ];

      # Configure custom keybinding for calculator
      dconf.settings = {
        "org/gnome/settings-daemon/plugins/media-keys" = {
          # Empty the default bindings if present
          calculator = [ "''" ];
          calculator-static = [ "''" ];

          # Set up custom keybinding
          custom-keybindings = [
            "/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/custom0/"
          ];
        };

        # Configure the custom keybinding
        "org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/custom0" = {
          name = "Calculator";
          binding = "XF86Calculator";
          command = "sh -c 'if pidof qalculate-qt > /dev/null; then kill $(pidof qalculate-qt); else qalculate-qt; fi'";
        };
      };

      sops = {
        defaultSopsFile = ../../secrets/user-secrets.yaml;
        defaultSopsFormat = "yaml";

        # Path to the user's private key for decryption
        age.sshKeyPaths = [ "/home/baba/.ssh/id_ed25519" ];
        secrets.openrouter_api_key = {
          sopsFile = ../../secrets/user-secrets.yaml; # optionally define per-secret files

          # %r gets replaced with a runtime directory, use %% to specify a '%'
          # sign. Runtime dir is $XDG_RUNTIME_DIR on linux and $(getconf
          # DARWIN_USER_TEMP_DIR) on darwin.
          path = "%r/openrouter.txt";
        };
      };
      # programs.gnupg.agent.pinentryPackage = pkgs.pinentry-curses;
      #
      programs.direnv.enable = true;

      home.sessionVariables = {
        TERM = "foot";
        # GDK_SCALE = "2";
      };

      programs.aerc = {
        enable = true;
        extraConfig.general.unsafe-accounts-conf = true;
      };
      programs.mbsync.enable = true;
      programs.nix-index = {
        # enable = true;
        # enableFishIntegration = true;
      };

      programs.rbw = {
        settings = {
          email = "chaos435@hotmail.com";
          pinentry = if pkgs.stdenv.isLinux then pkgs.pinentry-qt else pkgs.pinentry_mac;
        };
        enable = true;
      };

      home.packages =
        with pkgs;
        [
          home-manager
          # pinentry_mac
          # Notetaking and document
          typst
          typstyle
          tinymist
          pandoc
          ## PDF utils
          poppler-utils

          tealdeer
          navi
          clang-tools
          python3
          # (python3.withPackages (ps: with ps; [regex]))
          # poetry
          # python312Packages.pipx
          gcc
          # Go
          go
          gopls
          gotools
          yt-dlp
          gallery-dl

          #Nix stuff
          nil
          alejandra

          rquickshare

          # Dictionary
          sdcv
          hunspell
          hunspellDicts.tr_TR
          hunspellDicts.en_US

          beancount
        ]
        ++
          # Bilkent stuff
          [
            # Java
            jdt-language-server
            openjdk
            gradle
          ]
        # Linux only
        ++ lib.optionals pkgs.stdenv.isLinux [
          # Broken on darwin
          # calibre
          unrar
          distrobox
        ];

      # services.gpg-agent = {
      #   enable = true;
      #   enableSshSupport = true;
      #   pinentryPackage = pkgs.pinentry-curses;
      # };

      home.stateVersion = "26.05";

      programs.git = {
        settings.user = { inherit name email; };
        # signing = {
        #   # TODO: not me
        #   key = "F604E0EBDF3A34F2B9B472621238B9C4AD889640";
        #   signByDefault = true;
        # };
        # TODO: sendemail config
      };

      programs.jujutsu = {
        settings.user = { inherit name email; };
      };

      programs.ssh = {
        enable = true;
        enableDefaultConfig = false;

        matchBlocks = {
          "*" = {
            extraOptions = {
              # Performance & Speed
              ControlMaster = "auto";
              ControlPath = "~/.ssh/master-%r@%n:%p";
              ControlPersist = "10m";
              Compression = "yes";

              # Stability (Anti-Timeout)
              ServerAliveInterval = "60";
              ServerAliveCountMax = "3";

              # Security & Identity
              ForwardAgent = "no";
              AddKeysToAgent = "yes";
              HashKnownHosts = "yes";

              # Cleanup
              ExitOnForwardFailure = "yes";
            };
          };
        };
      };

      programs.watson = {
        enable = true;
      };
      programs.vscode.enable = true;
    };
  den.aspects.baba.nixos =
    {
      pkgs,
      lib,
      inputs',
      ...
    }:
    {
      environment.systemPackages = with pkgs; [ cachix ];

      home-manager.useGlobalPkgs = true; # is this equivalent to stateVersion 20.09?
      home-manager.useUserPackages = true;
      home-manager.extraSpecialArgs = { inherit inputs; };
      home-manager.backupFileExtension = "backup";


      users.users.baba =
        if pkgs.stdenv.isLinux then
          {
            uid = 1000;
            description = name;
            isNormalUser = true;
            shell = pkgs.fish;
            # mkpasswd -m sha-512 <password>
            hashedPassword = "$6$TcpkJpYJiFiP.7ZF$.dg/CXEqaC646ad6m3oMIZHwCDZVjzydFebiA/K8HN4MFo0NGk7NmmnUqfS/4jSJLpKjO7ZL7g9iiIC3.AJI0.";
            openssh.authorizedKeys.keys = [
              "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAINhYkvu/rVDYYlcM8Rq8HP3KPY2AX3mCvmyZ+/L1/yuh speed@hyrule.local"
            ];
            # video is needed to control the backlight
            extraGroups = [
              "wheel"
              "input"
              "docker"
              "video"
              "audio"
              "network"
              "networkmanager"
            ];
          }
        else
          {
            name = "ysaktan";
            home = "/Users/ysaktan";
          };

      # # TODO: is this idiomatic?
      # services = lib.optionalAttrs pkgs.stdenv.isLinux {
      #   # Avoid typing the username on TTY and only prompt for the password
      #   # https://wiki.archlinux.org/title/Getty#Prompt_only_the_password_for_a_default_user_in_virtual_console_login
      #   getty.loginOptions = lib.mkIf pkgs.stdenv.isLinux "-p -- ${username}";
      #   getty.extraArgs =
      #     if pkgs.stdenv.isLinux
      #     then [
      #       "--noclear"
      #       "--skip-login"
      #     ]
      #     else [];
      # };
    };
}
