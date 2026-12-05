# dotfiles

複数のマシンで同じシェル環境を使うための設定一式。

名前に remote と付いているが、リモートの dev VPS 専用ではない。
dev VPS（Amazon Linux 2023 / arm64、sudo 無し）で育てたものを元にしていて、
手元の Mac（zsh）にも同じものが入る。両方に入れる前提で書いてある。

2020年の yuk0ga/dotfiles は Mac の zsh + zplug 設定で、別物。あちらは止まっている。

## 入れる

```
sh install.sh        # 下のディレクトリ全部
sh tmux/install.sh   # tmux だけ
```

各ディレクトリの `install.sh` は何度実行してもよい。既存の rc ファイルは
`# >>> ... >>>` から `# <<< ... <<<` までのブロックだけを書き換え、
触る前に `.bak-<日時>` を取る。

## 中身

| ディレクトリ | 中身 |
|---|---|
| `tmux/` | tmux の alias（`t` `tl` `ta` `to` `tch`）、tmux の設定、チートシート、Claude の `/tmux-cheatsheet` |

## 足すときの約束

1つのディレクトリに1つの道具。その中に `install.sh` と `README.md` を置く。

- 設定の実体は `~/.config/<名前>/` に置き、rc からは1行 source するだけにする。
  alias を直したいときに各マシンの rc を触らずに済む。
- 既存の設定を消さない。ブロックで囲って、その中だけ書き換える。
- 1つの OS に固有のものは、バージョンやコマンドの有無で分岐させるか、
  コメントにして README で理由を書く。
