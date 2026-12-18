#!/usr/bin/env bash
# Funktioniert aus jedem Ordner (wechselt ins Skript-Verzeichnis)
CDPATH= cd -- "$(dirname -- "$0")" || exit 1

# Erweiterbar: "Titel|./skript.sh", "Titel|yay -S --needed pkg" oder "Kategorie|"
ITEMS=(
  "Packages|"
  "Umbriel|umbriel/install.sh"
  "Hyprland|hyprland/install.sh"
  "Apps|"
  "Zed editor|yay -S --needed zed"
  "Config|"
  "Fonts|config/fonts.sh"
  "Brother MFC-L2700DW|config/brother.sh"
  "Synology Media SMB mount|config/syno.sh"
  "Dotfiles|"
  "Clone dotfiles folder|cd .. && git clone https://github.com/ungip/dotfiles && cd dotfiles"
)
run_item() { case "$1" in *" "*) eval "$1" ;; *.sh) . "$1" ;; *) [ -f "$1" ] && . "$1" || eval "$1" ;; esac; }
SEL=(); for i in "${!ITEMS[@]}"; do [ -n "${ITEMS[$i]#*|}" ] && SEL[i]=1 || SEL[i]=0; done
CUR=0
move() {
  c=$((CUR + $1))
  while [ "$c" -ge 0 ] && [ "$c" -lt "${#ITEMS[@]}" ] && [ -z "${ITEMS[$c]#*|}" ]; do c=$((c + $1)); done
  if [ "$c" -ge 0 ] && [ "$c" -lt "${#ITEMS[@]}" ]; then CUR=$c; fi
}
[ -z "${ITEMS[0]#*|}" ] && move 1
trap 'printf "\033[?25h"; clear' EXIT
printf "\033[?25l"

while true; do
  clear
  printf "=== Arch Setup Checkliste ===\n"
  for i in "${!ITEMS[@]}"; do
    IFS='|' read -r label cmd <<< "${ITEMS[$i]}"
    if [ -z "$cmd" ]; then printf "\n  \033[1m%s\033[0m\n" "$label"; continue; fi
    [ "${SEL[$i]}" -eq 1 ] && mark="x" || mark=" "
    if [ "$i" -eq "$CUR" ]; then
      printf "  \033[1;36m> [%s] %s\033[0m\n" "$mark" "$label"
    else
      printf "    [%s] %s\n" "$mark" "$label"
    fi
  done
  printf "\n  [Leertaste] Markieren   [a] Alles an/aus   [Enter] Starten   [q] Ende\n"
  IFS= read -rsn1 key
  [[ "$key" == $'\x1b' ]] && read -rsn2 -t 0.1 rest && key+="$rest"
  case "$key" in
    $'\x1b[A'|k) move -1 ;;
    $'\x1b[B'|j) move 1 ;;
    " ") [ -n "${ITEMS[$CUR]#*|}" ] && SEL[$CUR]=$((1 - SEL[$CUR])) ;;
    a)
      next=0; for i in "${!ITEMS[@]}"; do [[ "${ITEMS[$i]}" == *\|?* && "${SEL[$i]}" -eq 0 ]] && next=1; done
      for i in "${!ITEMS[@]}"; do [[ "${ITEMS[$i]}" == *\|?* ]] && SEL[i]=$next; done ;;
    "")
      printf "\033[?25h"; clear
      for i in "${!ITEMS[@]}"; do
        if [ "${SEL[$i]}" -eq 1 ] && [ -n "${ITEMS[$i]#*|}" ]; then run_item "${ITEMS[$i]#*|}"; fi
      done
      read -rp $'\nFertig. [Enter]...' _
      printf "\033[?25l" ;;
    q) exit 0 ;;
  esac
done
