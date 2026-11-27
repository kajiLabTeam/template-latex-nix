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

        textlint = pkgs.writeShellScriptBin "textlint-setup" ''
          # textlint と各ルールをプロジェクト直下の node_modules にインストールする
          npm i --no-save \
            textlint \
            textlint-rule-preset-ja-technical-writing \
            textlint-rule-preset-jtf-style \
            textlint-rule-prh \
            textlint-plugin-latex2e \
            textlint-rule-preset-ja-engineering-paper
        '';
      in
      {
        devShells.default = pkgs.mkShell {
          packages = [ tex pkgs.nodejs pkgs.git pkgs.gh textlint ];
          shellHook = ''
            export TZ=Asia/Tokyo
            # クラス・スタイルファイルは style/ に置いている（末尾の : で既定パスも探索）
            export TEXINPUTS="$PWD/style//:"
            export BSTINPUTS="$PWD/style//:"
            export PATH="$PWD/node_modules/.bin:$PATH"
          '';
        };

        packages.default = pkgs.stdenvNoCC.mkDerivation {
          name = "ipsj-paper";
          src = ./.;
          nativeBuildInputs = [ tex ];
          buildPhase = ''
            export HOME=$TMPDIR
            export TEXINPUTS="$PWD/style//:"
            export BSTINPUTS="$PWD/style//:"
            latexmk -r .latexmkrc main.tex
          '';
          installPhase = ''
            install -Dm644 main.pdf $out/main.pdf
          '';
        };
      });
}
