# tmux alias 一式

dev VPS で使っている tmux の alias・設定・チートシートを、別のマシンにも同じ形で入れる。

## 入れる

```
sh install.sh              # alias + tmux 設定 + チートシート + Claude の /tmux-cheatsheet
sh install.sh --no-skill   # Claude の skill は入れない
```

何度実行してもよい。既存の `~/.bashrc` / `~/.zshrc` / `~/.tmux.conf` は
`# >>> ... >>>` から `# <<< ... <<<` までのブロックだけを書き換える。
触る前に `.bak-<日時>` を取る。

## 入るもの

| ファイル | 役目 |
|---|---|
| `~/.config/tmux/aliases.sh` | alias の実体。`~/.bashrc` と `~/.zshrc` から source する |
| `~/.config/tmux/shared.conf` | tmux の設定。`~/.tmux.conf` から `source-file` する |
| `~/bin/tmux-cheatsheet`, `~/bin/tmux-cheatsheet.md` | `tch` が表示する中身 |
| `~/.claude/skills/tmux-cheatsheet/SKILL.md` | Claude の `/tmux-cheatsheet` |

## alias

```
t    カレントディレクトリ名でセッションを作る or 戻る
tl   セッション一覧
ta   直前のセッションに戻る
to   名前を指定して戻る（to <name>）
tch  チートシート（tch panes でペイン操作）
```

セッション名は「ディレクトリ名 + パスの SHA-256 先頭4桁」。同名ディレクトリが
別のパスにあっても衝突しない。ハッシュはステータス行とセッション一覧では隠れる
（`shared.conf` の `status-right` と `aliases.sh` の `tl` が対になっている）。

## 直した移植性の点

- ハッシュの計算は `shasum` → `sha256sum` → `openssl` の順に使えるものを探す。
  macOS には `sha256sum` が無く、最小構成の Linux には `shasum`（perl-Digest-SHA）が無い。
- `t` は alias ではなく関数。上の分岐を書けるようにしたため。
  旧 alias が残っていると関数定義で構文エラーになるので、先に `unalias` する。
- zsh でも動く。`~/.zshrc` があればそちらにも同じ1行を入れる。
- macOS の Terminal はログインシェルで起動して `.bashrc` を読まないので、
  bash を使う場合に限り `.bash_profile` から読ませる（既に `.bash_profile` か
  `.profile` があれば触らない）。
- `window-size`（tmux 3.1 以降）と `allow-passthrough`（3.3 以降）は
  バージョンで分岐する。古い tmux で設定エラーのプロンプトが出ない。
- `default-shell /bin/bash` と `default-command "bash --login"` は
  `shared.conf` でコメントにしてある。zsh が既定の環境に入れると
  tmux の中だけ bash になるため。dev VPS と揃えたいときだけ外す。
