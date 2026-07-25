{
  cig,
  pkgs,
  lib,
  ...
}:{
  cig.terminal._.ghostty = {
    nixos = {pkgs,...}:{environment.systemPackages = [pkgs.ghostty];};
    homeManager = {
      pkgs,
      inputs',
      ...
    }: {
      programs = {
        ghostty = {
          enable = true;
          enableFishIntegration = true;
          package = pkgs.ghostty;
          settings = {
            command = "${pkgs.fish}/bin/fish";
            theme = "Kanagawa Wave";
            # You can override the theme by adding a file named theme
            config-file = "?theme";
          };
        };
      };
    };
  };
}
