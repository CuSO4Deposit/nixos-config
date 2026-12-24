{ pkgs, ... }:
{
  home.packages = [
    pkgs.lark-cli
    (import ./skills/feishu-publish { inherit pkgs; }).default
  ];

  home.file = {
    ".agents/skills/feishu-docs".source = ./skills/feishu-docs;
    ".agents/skills/feishu-publish".source = ./skills/feishu-publish;
    ".agents/skills/lark-doc".source = "${pkgs.lark-cli.src}/skills/lark-doc";
    ".agents/skills/lark-shared".source = "${pkgs.lark-cli.src}/skills/lark-shared";
  };
}
