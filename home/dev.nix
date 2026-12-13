{ config, pkgs, ... }:

{
  home.sessionPath = [ "$HOME/.local/bin" ]; # pipx

  # no VirtualBox here: `vagrant up` goes to libvirt (the vagrant-libvirt
  # plugin comes with nixpkgs' vagrant, see `vagrant plugin list`)
  home.sessionVariables.VAGRANT_DEFAULT_PROVIDER = "libvirt";

  # --- Neovim config from ~/.dotfiles ---
  # nvim itself is the system's programs.neovim (hosts/system/configuration.nix,
  # also vi/vim and EDITOR). Out-of-store symlink so the config stays
  # writable: lazy.nvim rewrites lazy-lock.json, which a read-only
  # /nix/store copy would not allow.
  xdg.configFile."nvim".source =
    config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/.dotfiles/.config/nvim";

  home.packages = with pkgs; [
    git-lfs
    glab
    sops
    age

    # --- nvim: LSP servers and formatters ---
    # Installed here instead of through mason (its ensure_installed lists
    # are empty in the nvim config): binaries mason downloads are
    # dynamically linked for FHS distros and often fail to start on NixOS.
    lua-language-server
    pyright
    typescript-language-server
    clang-tools # clangd + clang-format
    bash-language-server
    shellcheck # bashls runs it on its own when it is in PATH
    hadolint # Dockerfile linter, CLI only: nvim has no nvim-lint/none-ls for it
    yaml-language-server
    vscode-langservers-extracted # jsonls
    nixd # Nix LSP: options and packages of this flake
    nixfmt
    ruff # Python: formatter, import sorting and linter (LSP: `ruff server`)
    stylua
    prettier
    shfmt
    codespell
    # building plugins: telescope-fzf-native (make + cc), treesitter parsers
    gcc
    gnumake
    tree-sitter
    fd # telescope find_files
    imagemagick # snacks.nvim image: converts everything but PNG for the terminal

    # --- C ---
    # gcc, gnumake и clangd/clang-format уже есть выше
    gdb # 14+ умеет DAP сам (`gdb -i dap`), nvim-dap обходится без отдельного адаптера
    valgrind
    cppcheck
    bear # compile_commands.json для clangd: `bear -- make`
    man-pages # `man 3 printf`, `man 2 open`; в nvim `:Man 3 printf`
    man-pages-posix # `man 3p printf`: что гарантирует POSIX, а не только glibc

    nodejs
    python3
    python3Packages.pip
    pipx

    kubectl
    kubernetes-helm
    terraform
    terraform-ls
    vagrant
  ];
}
