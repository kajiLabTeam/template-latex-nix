{
  description = "IPSJ paper LaTeX environment (Nix)";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
  inputs.flake-utils.url = "github:numtide/flake-utils";

  outputs = { self, nixpkgs, flake-utils }:
    flake-utils.lib.eachDefaultSystem (system:
      let
        pkgs = import nixpkgs { inherit system; };

        tex = pkgs.texlive.combine {
          inherit (pkgs.texlive)
            scheme-small
            collection-langjapanese # platex, uplatex, ptex2pdf, pbibtex, dvipdfmx
            collection-latexextra
            collection-fontsextra
            collection-bibtexextra
            latexmk
            latexindent
            ;
        };

        # リポジトリ直下の .latexmkrc を常に読み込む latexmk（各ディレクトリで latexmk main.tex が使える）
        latexmk-wrapper = pkgs.writeShellScriptBin "latexmk" ''
          # そのディレクトリに .latexmkrc があればそれを優先する（thesis/ など）
          if [ -f .latexmkrc ]; then exec ${tex}/bin/latexmk "$@"; fi
          exec ${tex}/bin/latexmk -r "$LATEXMK_ROOTRC" "$@"
        '';

        textlint = pkgs.writeShellScriptBin "textlint-setup" ''
          # textlint と各ルールをプロジェクト直下の node_modules にインストールする
          npm i --no-save \
            textlint \
            textlint-rule-preset-ja-technical-writing \
            textlint-rule-preset-jtf-style \
            textlint-rule-prh \
            textlint-plugin-latex2e \
            textlint-rule-preset-ja-engineering-paper \
            textlint-filter-rule-comments
        '';
        # dir（ipsj / winf / thesis / thesis-abstract）配下をビルドして PDF を出力する
        mkPaper = dir: pkgs.stdenvNoCC.mkDerivation {
          name = "${dir}-paper";
          src = ./${dir};
          nativeBuildInputs = [ tex ];
          buildPhase = ''
            export HOME=$TMPDIR
            export TEXINPUTS="$PWD/style//:"
            export BSTINPUTS="$PWD/style//:"
            if [ -f .latexmkrc ]; then rc=.latexmkrc; else rc=${./.latexmkrc}; fi
            latexmk -r "$rc" main.tex
          '';
          installPhase = "install -Dm644 main.pdf $out/main.pdf";
        };
      in
      {
        devShells.default = pkgs.mkShell {
          packages = [ latexmk-wrapper tex pkgs.nodejs pkgs.git pkgs.gh textlint ];
          shellHook = ''
            export TZ=Asia/Tokyo
            export LATEXMK_ROOTRC="$PWD/.latexmkrc"
            # クラス・スタイルファイルは各テンプレート（ipsj/, winf/, thesis/, thesis-abstract/）の style/ に置いている
            # （ビルドはそのディレクトリで実行する．末尾の : で既定パスも探索）
            export TEXINPUTS="./style//:"
            export BSTINPUTS="./style//:"
            export PATH="$PWD/node_modules/.bin:$PATH"
          '';
        };

        packages = rec {
          ipsj = mkPaper "ipsj";
          winf = mkPaper "winf";
          thesis = mkPaper "thesis";
          thesis-abstract = mkPaper "thesis-abstract";
          default = ipsj;
        };
      });
}
