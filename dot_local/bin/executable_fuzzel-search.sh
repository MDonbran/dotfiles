#!/usr/bin/env zsh

setopt pipefail

browserChoice=$(print -rl -- "LibreWolf" "Helium Browser" | fuzzel --dmenu --prompt="Browser:" --lines=2)

[[ -z $browserChoice ]] && exit 0

case "$browserChoice" in
    "LibreWolf")       browser="librewolf" ;;
    "Helium Browser")  browser="helium-browser" ;;
    *) exit 1 ;;
esac

query=$(fuzzel --dmenu --prompt="Search: " --lines=0 --width=40)
[[ -z $query ]] && exit 0

encoded_query=${query// /+}

"$browser" --new-tab "https://duckduckgo.com/?q=$encoded_query" >/dev/null 2>&1 &
