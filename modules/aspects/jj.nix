{
  cig,
  ...
}:
{
  cig.jj.homeManager =
    {
      pkgs,
      inputs',
      ...
    }:
    let
      jj-conventional-hx = pkgs.writeShellApplication {
        name = "jj-conventional-hx";

        # Dependencies automatically added to the script's PATH
        runtimeInputs = [
          pkgs.gum
          pkgs.helix
          pkgs.gnugrep
          pkgs.gawk
          pkgs.coreutils
        ];

        text = ''
          # $1 is the path to the commit message file provided by jj
          FILE="$1"

          # Check if the file is empty or only contains JJ comments
          if ! grep -v -e "^JJ:" -e "^$" "$FILE" > /dev/null; then

              OPTIONS=(
                  "feat     - Add, adjust or remove a feature to/of/from the API or UI"
                  "fix      - Fix an API or UI bug of a preceded feat commit"
                  "refactor - Rewrite or restructure code without altering API or UI behavior"
                  "perf     - Improve performance (special type of refactor)"
                  "style    - Address code style (e.g., formatting) and do not affect behavior"
                  "test     - Add missing tests or correct existing ones"
                  "docs     - Exclusively affect documentation"
                  "build    - Affect build-related components (tools, dependencies, version)"
                  "ops      - Affect infrastructure, deployment, CI/CD, backups, monitoring"
                  "chore    - Represent tasks like initial commit, modifying .gitignore"
              )

              SELECTION=$(gum choose "''${OPTIONS[@]}")

              # Extract only the type (the first word) from the selection
              TYPE=$(echo "$SELECTION" | awk '{print $1}')

              if [[ -n "$TYPE" ]]; then
                  # Fetch last 50 commits and extract unique conventional scopes (e.g., feat(scope): -> scope)
                  N="''${JJ_SCOPE_LIMIT:-50}"
                  PREV_SCOPES=$(jj log -r :: -n "$N" --no-graph -T 'description' 2>/dev/null \
                      | grep -E '^[a-z]+(\([^)]+\))!?:' \
                      | sed -E 's/^[a-z]+\(([^)]+)\)!?:.*/\1/' \
                      | sort -u \
                      || true)

                  SCOPE=""
                  if [[ -n "$PREV_SCOPES" ]]; then
                      # Use gum filter for fuzzy search with arbitrary value support (--no-strict)
                      SCOPE=$(echo "$PREV_SCOPES" | gum filter --no-strict --placeholder "scope (fuzzy search or type new one, press Enter to skip)")
                  else
                      # Fallback to standard input if no previous scopes exist
                      SCOPE=$(gum input --placeholder "scope (optional, press Enter to skip)")
                  fi

                  if [[ -n "$SCOPE" ]]; then
                      PREFIX="''${TYPE}(''${SCOPE}): "
                  else
                      PREFIX="''${TYPE}: "
                  fi

                  # Prepend the prefix to the top of the jj draft file
                  echo "$PREFIX" | cat - "$FILE" > "$FILE.tmp" && mv "$FILE.tmp" "$FILE"

                  # Calculate cursor position (Line 1, Column = length of prefix + 1)
                  COL=$((''${#PREFIX} + 1))

                  # Open Helix with the cursor placed exactly after the prefix
                  exec hx "$FILE:1:$COL"
              else
                  exit 1
              fi
          else
              exec hx "$FILE"
          fi
        '';
      };
    in
    {
      programs.jujutsu = {
        enable = true;
        settings = {
          aliases = {
            tug = [
              "bookmark"
              "move"
              "--from"
              "heads(::@- & bookmarks())"
              "--to"
              "@-"
            ];
          };
          ui = {
            color = "always";
            pager = "delta";
            merge-editor = "${pkgs.meld}/bin/meld";
            editor = "${jj-conventional-hx}/bin/jj-conventional-hx";
          };
          diff = {
            format = "git";
          };
        };
      };
    };
}
