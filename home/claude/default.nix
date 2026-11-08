{ config, pkgs, ... }:

# Claude Code, declaratively: global CLAUDE.md, skills, slash commands,
# hooks and settings. Option reference: the programs.claude-code module in
# home-manager (modules/programs/claude-code/options.nix).
let
  configDir = config.programs.claude-code.configDir;
  notify = "${pkgs.libnotify}/bin/notify-send";
in
{
  programs.claude-code = {
    enable = true;

    # settings.json stays a writable file: /plugin, /config and /model keep
    # working and write there. On every switch the values declared below are
    # merged over it; everything else in the file (enabledPlugins,
    # extraKnownMarketplaces, modelSettings) is left as is.
    mutableSettings = true;

    context = ./CLAUDE.md; # -> ~/.claude/CLAUDE.md

    # Per-skill attrs, not `skills = ./skills`: a path would replace the whole
    # ~/.claude/skills directory, which Claude Code also writes to (synced/).
    skills = {
      obsidian-note = ./skills/obsidian-note;
      vagrant-lab = ./skills/vagrant-lab;
      realtext = ./skills/realtext;
      pinok = ./skills/pinok;
    };

    commandsDir = ./commands; # /note /explain /cka-task /vault-review /en

    hooks."guard-bash.sh" = ./hooks/guard-bash.sh; # made executable by HM

    settings = {
      theme = "dark-ansi";

      permissions = {
        allow = [
          "Bash(git status:*)"
          "Bash(git diff:*)"
          "Bash(git log:*)"
          "Bash(git show:*)"
          "Bash(git branch:*)"
          "Bash(kubectl get:*)"
          "Bash(kubectl describe:*)"
          "Bash(kubectl logs:*)"
          "Bash(kubectl explain:*)"
          "Bash(kubectl top:*)"
          "Bash(kubectl api-resources:*)"
          "Bash(helm list:*)"
          "Bash(helm template:*)"
          "Bash(terraform fmt:*)"
          "Bash(terraform validate:*)"
          "Bash(nix eval:*)"
          "Bash(nix flake check:*)"
          "Bash(nix search:*)"
          "Bash(nh search:*)"
          "Bash(vagrant status:*)"
          "Bash(shellcheck:*)"
        ];
        ask = [
          "Bash(git commit:*)"
          "Bash(git push:*)"
          "Bash(kubectl apply:*)"
          "Bash(kubectl create:*)"
          "Bash(kubectl delete:*)"
          "Bash(kubectl edit:*)"
          "Bash(kubectl patch:*)"
          "Bash(kubectl scale:*)"
          "Bash(kubectl drain:*)"
          "Bash(kubectl rollout:*)"
          "Bash(helm install:*)"
          "Bash(helm upgrade:*)"
          "Bash(helm uninstall:*)"
          "Bash(terraform apply:*)"
          "Bash(vagrant up:*)"
          "Bash(vagrant destroy:*)"
          "Bash(ssh:*)"
          "Bash(scp:*)"
          "Bash(nh os:*)"
          "Bash(nixos-rebuild:*)"
          "Bash(sudo:*)"
        ];
        deny = [
          "Read(**/.env)"
          "Read(**/secrets/**)"
          "Read(~/.ssh/**)"
          "Read(~/.config/sops/**)"
        ];
      };

      hooks = {
        PreToolUse = [
          {
            matcher = "Bash";
            hooks = [
              {
                type = "command";
                command = "${configDir}/hooks/guard-bash.sh";
              }
            ];
          }
        ];
        # Claude waits for an answer or a permission: desktop notification
        # through mako, so the terminal does not have to stay in focus.
        Notification = [
          {
            hooks = [
              {
                type = "command";
                command = ''${notify} "Claude Code" "$(${pkgs.jq}/bin/jq -r .message)"'';
              }
            ];
          }
        ];
        Stop = [
          {
            hooks = [
              {
                type = "command";
                command = ''${notify} -u low "Claude Code" "Ответ готов"'';
              }
            ];
          }
        ];
      };
    };
  };
  # guard-bash.sh needs jq in PATH: already in shell.nix
}
