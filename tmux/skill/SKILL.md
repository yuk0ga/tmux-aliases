---
name: tmux-cheatsheet
description: Display the tmux cheatsheet with shortcuts and aliases
args:
  - name: section
    description: "Optional section to show (e.g. 'panes'). If omitted, pane shortcuts are excluded."
    required: false
---

Read and display the contents of ~/bin/tmux-cheatsheet.md to the user.

- If the user passes "panes" as the argument (e.g. `/tmux-cheatsheet panes`), show only the Panes section.
- If no argument is given, show everything except the Panes section.
