{
  lib,
  buildGoModule,
  fetchFromGitHub,
  makeWrapper,
  sqlite,
  zstd,
}:
buildGoModule rec {
  pname = "deja-vu";
  version = "0.26.2";

  src = fetchFromGitHub {
    owner = "vshulcz";
    repo = "deja-vu";
    tag = "v${version}";
    hash = "sha256-U9y0z96dSmFWXO0TD6kMWHfwWyGrlnGvNpuNOk404Jg=";
  };

  subPackages = [ "cmd/deja" ];
  ldflags = [
    "-s"
    "-w"
    "-X main.version=${version}"
  ];
  vendorHash = null;
  doCheck = false;

  nativeBuildInputs = [ makeWrapper ];

  # deja shells out to these to read SQLite stores (OpenCode) and zstd-compressed
  # Codex rollouts.
  postInstall = ''
    wrapProgram $out/bin/deja --prefix PATH : ${
      lib.makeBinPath [
        sqlite
        zstd
      ]
    }
  '';

  meta = with lib; {
    description = "Local memory and search for coding-agent session history";
    homepage = "https://github.com/vshulcz/deja-vu";
    license = licenses.mit;
    mainProgram = "deja";
  };
}
