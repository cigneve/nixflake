{
  cig.ai-coding = {
    nixos = {
      # 4. SOPS secret declaration
      sops.secrets.openrouter_api_key = {
        neededForUsers = true;
      };

    };
    homeManager =
      {
        pkgs,
        config,
        osConfig,
        ...
      }:
      {
        # 1. Environment variables to route both tools to OpenRouter via SOPS
        home.sessionVariables = {
          OPENROUTER_API_KEY = "$(cat ~/.config/sops-nix/secrets/openrouter_api_key)";
          # Aider targets OpenRouter via OPENROUTER_API_KEY or OPENAI_API_KEY with openrouter base URL
          OPENAI_API_BASE = "https://openrouter.ai/api/v1";
        };

        # 2. OpenCode configuration
        programs.opencode = {
          enable = true;
          package = pkgs.opencode; # Or inputs'.opencode.packages.default depending on your flake inputs
          # settings = {
          #   "permission" = {
          #     "bash" = {
          #       "rm *" = "ask";
          #       "git push *" = "ask";
          #       "git commit *" = "ask";
          #     };
          #   };
          #   "lsp" = {
          #     "gopls" = {
          #       "command" = [ "gopls" ];
          #       "extensions" = [ ".go" ];
          #     };
          #   };
          # };
        };

      };
  };
}
