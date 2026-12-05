# tmux-aliases

ディレクトリごとに tmux のセッションを1つ持つための alias と、その設定・チートシート。

```
t    カレントディレクトリ名でセッションを作る or 戻る
t <名前>  名前を指定して作る or 戻る（t レビュー会）
tl   セッション一覧
ta   直前のセッションに戻る
to   名前を指定して戻る（to <name>）
tch  チートシート（tch panes でペイン操作）
```

alias の案は [My tmux aliases](https://www.hardscrabble.net/2023/my-tmux-aliases/) から。
複数のマシン（Linux の開発サーバーと手元の macOS）に同じものを入れたかったので、
移植できる形にして install.sh を付けた。

## 入れる

```
git clone https://github.com/yuk0ga/tmux-aliases.git
sh tmux-aliases/install.sh
```

2回目以降は `git pull && sh install.sh`。
Claude Code の `/tmux-cheatsheet` が要らなければ `sh install.sh --no-skill`。

新しいシェルを開けば使える。今のシェルで読むなら `. ~/.config/tmux/aliases.sh`、
すでに動いている tmux に設定を効かせるなら `tmux source-file ~/.tmux.conf`。

## 何がどこに入るか

| ファイル | 役目 |
|---|---|
| `~/.config/tmux/aliases.sh` | alias の実体。`~/.bashrc` と `~/.zshrc` から source する |
| `~/.config/tmux/shared.conf` | tmux の設定。`~/.tmux.conf` から `source-file` する |
| `~/bin/tmux-cheatsheet`, `~/bin/tmux-cheatsheet.md` | `tch` が表示する中身 |
| `~/.claude/skills/tmux-cheatsheet/SKILL.md` | Claude Code の `/tmux-cheatsheet` |

install.sh は何度実行してもよい。`~/.bashrc` / `~/.zshrc` / `~/.tmux.conf` は
`# >>> ... >>>` から `# <<< ... <<<` までのブロックだけを書き換え、
触る前に `.bak-<日時>` を取る。それ以外の行には手を出さない。

rc に alias を直書きせず、実体を `~/.config/tmux/aliases.sh` に置いて1行 source する形にした。
alias を直したいときに、各マシンの rc を触らずに `git pull` だけで済む。

## セッション名

`t` が作るセッション名は「ディレクトリ名 + パスの SHA-256 先頭4桁」。
同じ名前のディレクトリが別のパスにあっても衝突しない。
ハッシュはステータス行とセッション一覧では隠れる
（`tmux.conf` の `status-right` と `aliases.sh` の `tl` が対になっている）。

`t <名前>` で付けた名前にはハッシュを足さない。ただし隠す処理は名前の出どころを見ないので、
`t リリース 2024` のように「空白 + 16進4文字」で終わる名前にすると、一覧では `リリース`
と表示される（`2024` はすべて16進の文字）。末尾を数字以外にすれば避けられる。

## 要るもの

- tmux。3.3 以降を想定しているが、それより古くても動く。
  `window-size`（3.1 以降）と `allow-passthrough`（3.3 以降）はバージョンで分岐するので、
  古い tmux で設定エラーのプロンプトが出ることはない。
- bash か zsh。
- ハッシュの計算に `shasum`・`sha256sum`・`openssl` のどれか1つ。
  macOS には `sha256sum` が無く、最小構成の Linux には `shasum`（perl-Digest-SHA）が無いので、
  使えるものを順に探す。

## 移植のために入れた細工

- `t` は alias ではなく関数。上のハッシュの分岐を書くため。
  古い alias 版が残っていると関数定義が alias 展開されて構文エラーになるので、先に `unalias` する。
- macOS の Terminal はログインシェルで起動して `.bashrc` を読まない。
  bash を使う場合に限り `.bash_profile` から読ませる（`.bash_profile` か `.profile` が
  既にあれば触らない）。
- `default-shell /bin/bash` と `default-command "bash --login"` は `tmux.conf` でコメントにしてある。
  zsh が既定の環境に入れると tmux の中だけ bash になって驚くため。
  Linux サーバー側と揃えたいときだけ外す。
