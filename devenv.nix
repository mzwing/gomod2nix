{
  inputs,
  pkgs,
  ...
}: {
  languages.go = {
    enable = true;
    enableHardeningWorkaround = true;
    delve.enable = true;
  };

  languages.nix.enable = true;

  languages.shell.enable = true;

  packages =
    (with pkgs; [
      actionlint
      alejandra
      golangci-lint
      just
    ])
    ++ (with inputs.nur-packages.packages.${pkgs.stdenv.hostPlatform.system}; [
      typenix
    ]);

  files = let
    mcpServers.devenv = {
      command = "devenv";
      args = ["mcp"];
    };
  in {
    ".mcp.json".json = {inherit mcpServers;};
    ".agents/plugins/devenv/plugin.json".json.name = "devenv";
    ".agents/plugins/devenv/mcp_config.json".json = {inherit mcpServers;};
  };

  enterTest = ''
    go version
    dlv version
    gopls version
    actionlint -version
    alejandra --version
    bash-language-server --version
    golangci-lint version
    just --version
    nixd --version
    shellcheck --version
    shfmt --version
    typenix --version
  '';
}
