{
  cig.focus.nixos = { pkgs, lib, ... }: {
    specialisation.focus.configuration = {
      system.nixos.tags = [ "focus" ];

      # Remove Steam from the active environment
      programs.steam.enable = lib.mkForce false;

      # Sinkhole distracting domains via hosts
      networking.extraHosts = ''
        127.0.0.1 reddit.com www.reddit.com
        127.0.0.1 instagram.com www.instagram.com
        127.0.0.1 twitter.com www.twitter.com
        127.0.0.1 steampowered.com steamcommunity.com
      '';

      # Force-kill existing instances during profile activation
      system.activationScripts.killDistractions = ''
        pkill steam || true
      '';
    };
  };
}
