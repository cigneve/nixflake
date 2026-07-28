{
  cig.ai-coding.homeManager = {
    pkgs,
    config,
    ...
  }: {
    # 1. Environment variables to route both tools to OpenRouter via SOPS
    home.sessionVariables = {
      OPENROUTER_API_KEY = "$(cat ${config.sops.secrets.openrouter_api_key.path})";
      # Aider targets OpenRouter via OPENROUTER_API_KEY or OPENAI_API_KEY with openrouter base URL
      OPENAI_API_BASE = "https://openrouter.ai/api/v1";
    };

    # 2. OpenCode configuration
    programs.opencode = {
      enable = true;
      package = pkgs.opencode; # Or inputs'.opencode.packages.default depending on your flake inputs
      settings = {
        # Disable co-author messages in commits
        git = {
          includeCoAuthors = false;
        };
        # Set default provider to OpenRouter
        provider = "openrouter";
      };
    };

    # 3. Aider configuration
    programs.aider = {
      enable = true;
      package = pkgs.aider-chat;
      extraConfig = {
        # Select default model (OpenRouter syntax)
        model = "openrouter/deepseek-v4-flash";
        # Disable git co-author / attribution comments in commits
        attribute-author = false;
        attribute-committer = false;
        attribute-coauthor-author = false;
      };
    };

    # 4. SOPS secret declaration
    sops.secrets.openrouter_api_key = {
      neededForUsers = true;
    };
  };
}
