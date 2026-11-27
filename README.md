# 論文テンプレート（Nix 版）
IPSJ（情報処理学会研究報告）・WiNF（情報学ワークショップ）・卒論の LaTeX 環境を Nix flake で構築する．

## このテンプレートの使い方

GitHub のこのリポジトリのページ右上にある緑色の **Use this template** ボタンを押し，**Create a new repository** を選ぶ．
自分のアカウントにコピーされた新しいリポジトリを `git clone` し，次の「環境構築」に進む．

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

テンプレートごとにディレクトリが分かれており，使う方だけ編集し，不要な方のディレクトリは削除してよい．

| ディレクトリ | テンプレート |
| --- | --- |
| `ipsj/` | IPSJ（情報処理学会研究報告，ipsj.cls + ipsjtech.sty）．[情報処理学会 論文執筆キット](https://www.ipsj.or.jp/journal/submit/style.html)の `tech-jsample.tex` を元にしている |
| `winf/` | WiNF（情報学ワークショップ）．[WiNF 2026 投稿案内](https://sites.google.com/view/winf2026/submission)の LaTeX 版を元にしている |
| `thesis/` | 卒論 本論 |
| `thesis-abstract/` | 卒論 概要 |

各ディレクトリの中身は共通．

- `main.tex`: 論文本体
- `references.bib`: 参考文献
- `chapters/`: 本論の各章（`thesis/` のみ．章を追加したら `main.tex` に `\include{chapters/xxx}` を追記する）

## VS Code でビルド

LaTeX Workshop を使う．direnv 拡張が Nix の環境を読み込むので，VS Code は普通に起動してよい．

1. VS Code でこのリポジトリを開き，使うテンプレートの `main.tex`（例: `ipsj/main.tex`）を開く．
2. ビルドする．次のいずれか．
   - 保存（`⌘ + S`）で自動ビルド
   - `⌘ + Option + B`
3. PDF は同じ画面のタブに表示される（`View LaTeX PDF` / `⌘ + Option + V`）．PDF 上を `⌘ + クリック` すると該当のソース行へジャンプできる（SyncTeX）．

## 手動ビルド

手動で PDF に書き出す場合は，以下のコマンドを使用する．

```sh
cd ipsj                   # または winf / thesis / thesis-abstract
latexmk main.tex          # platex -> pbibtex -> dvipdfmx（main.pdf が同じディレクトリに出力）

nix build .#ipsj          # result/main.pdf に出力（.#winf，.#thesis，.#thesis-abstract も同様）
```

## 文章校正（textlint）

`textlint-setup` 実行後，入力中にチェックされ，保存時に自動修正される．
ルールは [.textlintrc](./.textlintrc)，表記ゆれの辞書は [prh.yml](./prh.yml) で設定する．

## 参考文献（references.bib）

文献は BibTeX 形式で `references.bib` に追記する．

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
