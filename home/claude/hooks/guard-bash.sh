#!/usr/bin/env bash
# PreToolUse hook for Bash: hard-blocks commands that are destructive enough
# that no permission mode (auto, acceptEdits, bypass) should run them.
# Ordinary "ask first" commands live in permissions.ask, not here.
# Exit 2 = block; stderr is shown to Claude as the reason.
set -euo pipefail

cmd=$(jq -r '.tool_input.command // empty')
[ -z "$cmd" ] && exit 0

block() {
  echo "Заблокировано хуком guard-bash: $1. Если это действительно нужно, пусть пользователь выполнит команду сам." >&2
  exit 2
}

case "$cmd" in
  *"rm -rf /"* | *"rm -rf ~"* | *'rm -rf $HOME'* | *"rm -rf /*"*) block "rm -rf по корню или домашнему каталогу" ;;
  *"mkfs"* | *"dd if="*"of=/dev/"* | *"wipefs"*) block "запись на блочное устройство" ;;
  *"git push"*"--force"* | *"git push"*" -f"*) block "force push" ;;
  *"terraform destroy"* | *"tofu destroy"*) block "terraform destroy" ;;
  *"kubectl delete"*"namespace"* | *"kubectl delete ns"* | *"kubectl delete"*"--all"*) block "массовое удаление в Kubernetes" ;;
  *"nix-collect-garbage -d"* | *"nix store gc"*) block "сборка мусора Nix удаляет старые поколения" ;;
esac

exit 0
