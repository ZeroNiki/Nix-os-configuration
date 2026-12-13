_:

{
  # Splits and windows live in tmux, not in ghostty: the same keys work over
  # ssh, and a session survives a dropped connection. Close to stock tmux on
  # purpose (prefix C-b, default split keys), so the habits carry over to
  # servers where tmux runs without this config.
  programs.tmux = {
    enable = true;
    terminal = "tmux-256color";
    keyMode = "vi"; # copy mode moves like vim
    mouse = true;
    baseIndex = 1; # windows and panes from 1: prefix 1 is the leftmost key
    escapeTime = 10; # the 500 ms default delays Esc in nvim
    focusEvents = true; # nvim's autoread notices files changed outside
    historyLimit = 10000; # the same as ghostty's scrollback-limit
    extraConfig = ''
      # ghostty's truecolor and undercurl reach nvim through tmux
      set -as terminal-features ",xterm-ghostty:RGB:usstyle"
      # kitty graphics escapes from snacks.nvim (images in Markdown) pass
      # through to ghostty instead of being swallowed by tmux
      set -g allow-passthrough on
      set -g renumber-windows on

      # New panes and windows open in the current pane's directory
      bind '"' split-window -v -c "#{pane_current_path}"
      bind % split-window -h -c "#{pane_current_path}"
      bind c new-window -c "#{pane_current_path}"

      # prefix h/j/k/l: move between panes, H/J/K/L (repeatable): resize.
      # Not bare Alt+hjkl: nvim resizes its own windows with those
      bind h select-pane -L
      bind j select-pane -D
      bind k select-pane -U
      bind l select-pane -R
      bind -r H resize-pane -L 5
      bind -r J resize-pane -D 5
      bind -r K resize-pane -U 5
      bind -r L resize-pane -R 5

      # Copy mode like visual mode: v selects, y copies. The copy reaches
      # the system clipboard via OSC 52 (ghostty), over ssh too
      bind -T copy-mode-vi v send -X begin-selection
      bind -T copy-mode-vi y send -X copy-selection-and-cancel
    '';
  };
}
