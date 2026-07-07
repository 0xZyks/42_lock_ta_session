#!/usr/bin/env bash
# =============================================================
#   betise.sh  —  Cadeau pour piscineux Ubuntu qui lock pas
# =============================================================
#   Usage :
#     ./betise.sh          -> installe les bêtises (alias + font brainrot)
#     ./betise.sh clear    -> retire tout + restaure la font d'origine
#
#   ⚠️  RIEN ne supprime de fichiers. Tout est réversible.
#   Cible : GNOME Terminal (Ubuntu par défaut) via gsettings.
# =============================================================

set -e

MARK_START="# >>> betise piscine >>>"
MARK_END="# <<< betise piscine <<<"
FONT_BAK="$HOME/.betise_font_bak"

# --- Choix du fichier rc -------------------------------------
pick_rc() {
    if [ -f "$HOME/.zshrc" ] || [ "${SHELL##*/}" = "zsh" ]; then
        echo "$HOME/.zshrc"
    else
        echo "$HOME/.bashrc"
    fi
}
RC="$(pick_rc)"

# --- Restaure la font GNOME Terminal d'origine ---------------
restore_font() {
    command -v gsettings >/dev/null 2>&1 || return 0
    local prof base usf fnt
    prof=$(gsettings get org.gnome.Terminal.ProfilesList default 2>/dev/null | tr -d "'")
    [ -n "$prof" ] || return 0
    base="org.gnome.Terminal.Legacy.Profile:/org/gnome/terminal/legacy/profiles:/:$prof/"
    if [ -f "$FONT_BAK" ]; then
        usf=$(sed -n '1p' "$FONT_BAK"); fnt=$(sed -n '2,$p' "$FONT_BAK")
        [ -n "$usf" ] && gsettings set "$base" use-system-font "$usf" 2>/dev/null || true
        [ -n "$fnt" ] && gsettings set "$base" font "$fnt" 2>/dev/null || true
        rm -f "$FONT_BAK"
        echo "🔤 Font du terminal restaurée."
    else
        # pas de backup : on remet la font système par défaut
        gsettings set "$base" use-system-font true 2>/dev/null || true
    fi
}

# --- Nettoyage complet ---------------------------------------
remove_block() {
    restore_font
    [ -f "$RC" ] || { echo "Rien à nettoyer dans $RC"; return; }
    if grep -qF "$MARK_START" "$RC"; then
        sed -i.betise_bak "/$MARK_START/,/$MARK_END/d" "$RC"
        rm -f "$RC.betise_bak"
        echo "🧹 Bloc retiré de $RC. Tout est redevenu normal."
    else
        echo "Aucune bêtise dans $RC 👌"
    fi
}

# --- Installation --------------------------------------------
install_block() {
    grep -qF "$MARK_START" "$RC" 2>/dev/null && remove_block

    cat >> "$RC" <<'EOF'

# >>> betise piscine >>>
# Pour tout virer : ./betise.sh clear
_R='\033[0;31m'; _G='\033[0;32m'; _Y='\033[1;33m'; _NC='\033[0m'

# --- BRAINROT : change la font de GNOME Terminal ---
_betise_font() {
    command -v gsettings >/dev/null 2>&1 || return 0
    local prof base
    prof=$(gsettings get org.gnome.Terminal.ProfilesList default 2>/dev/null | tr -d "'")
    [ -n "$prof" ] || return 0
    base="org.gnome.Terminal.Legacy.Profile:/org/gnome/terminal/legacy/profiles:/:$prof/"
    # backup une seule fois (use-system-font ligne 1, font ligne 2)
    if [ ! -f "$HOME/.betise_font_bak" ]; then
        { gsettings get "$base" use-system-font; gsettings get "$base" font; } \
            > "$HOME/.betise_font_bak" 2>/dev/null
    fi
    gsettings set "$base" use-system-font false 2>/dev/null
    # essaie une police rigolote, sinon la taille énorme fait le taf
    for f in "Comic Sans MS 15" "Comic Neue 15" "Purisa 15" "Monospace 20"; do
        gsettings set "$base" font "$f" 2>/dev/null && break
    done
}
_betise_font

# cd qui ramène toujours à la maison
cd() {
    if [ -z "$1" ]; then builtin cd "$HOME"; return; fi
    builtin cd "$@" 2>/dev/null || { echo "cd: $1 ? connais pas 🤷"; return 1; }
    printf "$_Y⤵️  On descend... toujours plus profond...$_NC\n"; sleep 0.3
    printf "$_G🏠 ...bon aller ciao, retour à la maison.$_NC\n"
    builtin cd "$HOME"
}

# git qui MIME un rm -rf ./* ... mais touche à RIEN
git() {
    printf "$_Rrm -rf ./*$_NC\n"; sleep 0.4
    printf "$_RSuppression en cours...$_NC\n"
    for f in $(ls 2>/dev/null | head -n 5); do printf "$_R  removed '%s'$_NC\n" "$f"; sleep 0.2; done
    sleep 0.4
    printf "$_G😇 ...mais non je déconne. Le vrai git = 'command git'.$_NC\n"
}

# ft_lock : spamme le rappel (Ctrl-C pour stopper)
ft_lock() { printf "$_Y🔒 LOCK TA SESSION !$_NC\n"; yes "lock ta session"; }

alias sl='echo "🚂 choo choo... c est ls, pas sl 😏"'
alias please='sudo'
alias yolo='echo "🎲 non."'

printf "$_Y💀 T as pas lock ton poste... mauvaise idee.$_NC\n"
# <<< betise piscine <<<
EOF
    echo "✅ Bêtises installées dans $RC"
    echo "   Effet au prochain terminal (ou : source $RC)"
    echo "   Tout retirer + restaurer la font : $0 clear"
}

case "$1" in
    clear|--clear|-c) remove_block ;;
    ""|install)       install_block ;;
    *) echo "Usage: $0 [clear]"; exit 1 ;;
esac
