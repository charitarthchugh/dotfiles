# The dev tools every machine gets from Nix: what packages/Brew/Brewfile.common
# and Brewfile.tools installed with brew on Linux, plus herdr, minus the
# slow-moving ones that Ubuntu 24.04 packages. apt installs those: bat (as
# `batcat`), btop, eza, tealdeer. The rule for a tool that Ubuntu has too: it
# stays here if upstream releases about every two months or more often (fd,
# fish, pipx, poetry), or if 24.04's version is too old (neovim 0.9, LazyVim
# needs 0.11; nodejs 18, end of life), so that it tracks nixpkgs unstable.
#
# Two consumers import this file, so edit the list here only:
#   - flake.nix in this directory (Home Manager, on the non-NixOS machines)
#   - nixos-config (modules/core/dev-tools.nix), through its `dotfiles` input.
#     A change reaches the NixOS hosts after a push here, then
#     `nix flake update dotfiles` there (the auto-update does that too).
#
# macOS is not covered: it keeps installing these with brew, so the Brewfiles
# stay as they are.
#
# `inputs` must have `skillshare` and `llm-agents`; both flakes name them so.
{ pkgs, inputs }:

let
  # Agent tools from llm-agents.nix move with `nix flake update` and are
  # cached at cache.numtide.com.
  llmAgents = inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system};

  # merman-cli: headless Mermaid renderer (Rust), like mermaid-cli below. Not
  # in nixpkgs or llm-agents; pinned upstream flake (Latias94/merman v0.11.0),
  # which builds against its own nixpkgs. Resolved with getFlake, not a flake
  # input, so the NixOS consumer of this file needs no new input of its own.
  # getFlake needs the locked ref (rev + narHash), not a tag: pure evaluation
  # (the nixos-config flake) refuses an unlocked flake reference.
  merman-cli =
    (builtins.getFlake "github:Latias94/merman/2ce0fa4589f13c6c80c4e0be9d3292eedfbc4471?narHash=sha256-sF0JRMT%2B7nBs/Irr3MUlfRCDsExhibK5LcGU78U3JK0%3D")
    .packages.${pkgs.stdenv.hostPlatform.system}.merman-cli;
in
{
  # NixOS installs these through programs.fish, programs.starship and
  # programs.neovim, which also hook them into the system (/etc/shells, the
  # default editor). So nixos-config skips this list; Home Manager installs it
  # as plain packages.
  programs = with pkgs; [
    fish
    starship
    neovim
  ];

  packages = with pkgs; [
    # Brewfile.tools
    dust
    fd
    topgrade
    dysk
    # poetry-plugin-shell restores `poetry shell`, which poetry 2 dropped.
    (poetry.withPlugins (ps: [ ps.poetry-plugin-shell ]))
    pipx
    pyenv

    # Brewfile.common
    nodejs # includes npm
    prettier
    mermaid-cli
    devcontainer
    inputs.skillshare.packages.${pkgs.stdenv.hostPlatform.system}.skillshare
    llmAgents.opencode
    llmAgents.claude-code
    llmAgents.codex
    llmAgents.omp # oh-my-pi

    # Previously installed via cargo (~/.cargo/bin); all four are in nixpkgs.
    asciinema-agg # asciinema gif generator (`agg`)
    cfspeedtest # Cloudflare speed test CLI
    taplo # TOML formatter/linter
    tex-fmt # LaTeX formatter
    csvlens # terminal csv viewer
    # Removed from brew (ad-hoc installs, not in any Brewfile).
    awscli2 # brew's `awscli` formula is this same v2 package
    merman-cli # headless Mermaid renderer; getFlake build (see let above)
    llmAgents.antigravity-cli

    # Not from brew.
    llmAgents.herdr
    # herdr-core (`hc`) is what the Herdr desktop and mobile apps connect to
    # (`hc connect`); the herdr TUI alone isn't enough.
    llmAgents.herdr-core
  ];

  # GUI apps, only for the machines with a desktop: nixos-config installs
  # them with my.desktop.enable, Home Manager in desktop.nix.
  desktopPackages = [
    # The Herdr desktop app, a window over herdr-core.
    llmAgents.herdr-app
  ];
}
