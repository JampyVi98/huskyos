# Run a command from a Kando menu in a floating terminal (window class
# float-term). Interactive TUIs close with their terminal; anything else waits
# for Enter so its output can be read.
{writeShellScriptBin}:
writeShellScriptBin "kando-term-run" ''
  CMD="$*"

  if [ -z "$CMD" ]; then
      CMD="zsh"
  fi

  NO_PAUSE=0
  case "$CMD" in
      ntv*|*yazi*|*btop*|*nvim*|*lazygit*|*fzf*)
          NO_PAUSE=1
          ;;
  esac

  if [ "$NO_PAUSE" -eq 1 ]; then
      EXEC_CMD="$CMD"
  else
      EXEC_CMD="$CMD; echo -e '\n\033[1;32m✓ Finalizado. Presiona Enter para cerrar...\033[0m'; read -r"
  fi

  if command -v alacritty >/dev/null 2>&1; then
      exec alacritty --class float-term -e zsh -i -c "$EXEC_CMD"
  elif command -v ghostty >/dev/null 2>&1; then
      exec ghostty --class=float-term -e "zsh -i -c '$EXEC_CMD'"
  elif command -v kitty >/dev/null 2>&1; then
      exec kitty --class float-term zsh -i -c "$EXEC_CMD"
  else
      exec x-terminal-emulator -e zsh -i -c "$EXEC_CMD"
  fi
''
