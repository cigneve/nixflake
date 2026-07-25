{ lib, ... }: {
  cig.yazi.homeManager =
    {
      pkgs,
      inputs',
      ...
    }:
    {
      programs.yazi = {
        enable = true;
        enableFishIntegration = false;
        keymap = {
          mgr.prepend_keymap = [
            {
              on = [
                "g"
                "c"
              ];
              run = "plugin git-files";
              desc = "Show Git file changes";
            }

            {
              on = [
                "g"
                "r"
              ];
              run = "z $(git rev-parse --show-toplevel)";
              desc = "Go to git root";
            }
          ];
        };
        initLua = ''
          require("git"):setup()
        '';
        settings = {
          plugin.prepend_fetchers = [
            {
              run = "git";
              url = "*";
              group = "git";
            }
            {
              run = "git";
              url = "*/";
              group = "git";
            }
          ];
        };
        plugins = with pkgs.yaziPlugins; {
          # Plugins that don't call setup() can be configured in one line
          smart-enter.package = smart-enter;
          chmod.package = chmod;
          git.package = git;
        };
      };
    };
}
