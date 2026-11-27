# 情報処理学会 (IPSJ) 論文テンプレート（Nix 版）
ipsj.cls + ipsjtech.sty 用の LaTeX 環境を Nix flake で構築する．

## 環境構築

Nix + direnv + textlint を使う前提で，macOS で行う．

### 1. Nix 環境の準備

初回のみ（マシンごとに1回）．

```sh
# Nix のインストール（詳細は公式ドキュメントを参照）
sh <(curl -L https://nixos.org/nix/install) --daemon

# flakes を有効化（新しいターミナルを開いてから）
mkdir -p ~/.config/nix
echo 'experimental-features = nix-command flakes' >> ~/.config/nix/nix.conf

# direnv のインストールとシェルへの組み込み
brew install direnv
echo 'eval "$(direnv hook zsh)"' >> ~/.zshrc
exec zsh
```

### 2. セットアップ

```sh
./setup.sh
```
次の処理をまとめて行う．

- `direnv allow`
- textlint のインストール
- VS Code 拡張（`mkhl.direnv`，`james-yu.latex-workshop`，`3w36zj6.textlint`）の導入

初回は TeX Live の取得で時間がかかる．
その後，VS Code で `⌘ + Shift + P` → `Developer: Reload Window` を実行する．

`flake.nix` や `.envrc` を変更したときは `direnv allow` をやり直す．

## ディレクトリ構成

- `main.tex`: 論文本体（ここだけ書く）
- `references.bib`: 参考文献
- `style/`: 触らなくてよい
- `prh.yml`, `.textlintrc`: 文章校正の設定
- `flake.nix`, `.envrc`, `.latexmkrc`: ビルド環境

## VS Code でビルド

LaTeX Workshop を使う．direnv 拡張が Nix の環境を読み込むので，VS Code は普通に起動してよい．

1. VS Code でこのリポジトリを開き，[main.tex](./main.tex) を開く．
2. ビルドする．次のいずれか．
   - 保存（`⌘ + S`）で自動ビルド
   - `⌘ + Option + B`
   - 左サイドバーの TeX アイコン → `Build LaTeX project` → レシピ `platex -> pbibtex -> platex*2`
3. PDF は同じ画面のタブに表示される（`View LaTeX PDF` / `⌘ + Option + V`）．PDF 上を `⌘ + クリック` すると該当のソース行へジャンプできる（SyncTeX）．

エラーは「問題」パネル（`⌘ + Shift + M`）と LaTeX Workshop の出力ログで確認する．
`spawn ptex2pdf ENOENT` が出る場合は `Developer: Reload Window` を実行し，それでも直らなければ `View → Output` の `direnv` を確認する．

## 手動ビルド

手動で PDF に書き出す場合は，以下のコマンドを使用する．

```sh
latexmk main.tex          # platex -> pbibtex -> dvipdfmx（main.pdf が直下に出力）
nix build                 # result/main.pdf に出力
```

## 文章校正（textlint）

`textlint-setup` 実行後，入力中にチェックされ，保存時に自動修正される．
ルールは [.textlintrc](./.textlintrc)，表記ゆれの辞書は [prh.yml](./prh.yml) で設定する．

## 参考文献（references.bib）

文献は BibTeX 形式で [references.bib](./references.bib) に追記する．

## 自動保存（commit・push）

`Terminal → Run Task` から以下を選ぶと，5 分ごとに変更を自動 commit（・push）する．
cron を使用する．macOS では cron にフルディスクアクセスが必要な場合がある．

| タスク | 内容 |
| --- | --- |
| 🟢 自動保存開始 | 5 分ごとに commit と push |
| 🟡 自動保存開始（commit のみ） | push しない |
| 🛑 自動保存停止 | cron ジョブを削除 |
| ❓ 自動保存の状態確認 | 状態を表示 |
| 📝 自動保存ログ表示 | `.vscode/.auto-commit.log` の末尾 |

現在のブランチに `git add -A` で commit する．main に直接積みたくない場合は作業ブランチに切り替えてから開始する．
