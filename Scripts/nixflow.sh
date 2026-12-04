#!/usr/bin/env bash

set -uo pipefail

flake="$HOME/NixOS"
host="naxce"
mode="${1:-}"
shift || true
msg="${*:-Update Commit}"
logs="${XDG_STATE_HOME:-$HOME/.local/state}/nixflow"
started=$SECONDS
current=""
step=0

case "$mode" in
all) plan=(update gitsync system home clean reload) ;;
up) plan=(update gitsync system) ;;
os) plan=(gitsync system) ;;
build) plan=(system) ;;
home) plan=(gitsync home) ;;
test) plan=(check trial homebuild hypr) ;;
*)
    printf 'usage: nixflow all|up|os|build|home|test [commit message]\n' >&2
    exit 2
    ;;
esac

if [ -t 1 ]; then
    B=$'\e[1m' D=$'\e[2m' R=$'\e[0m' G=$'\e[32m' E=$'\e[31m' Y=$'\e[33m' C=$'\e[36m'
else
    B="" D="" R="" G="" E="" Y="" C=""
fi

width() {
    local w
    w=$(tput cols 2>/dev/null || echo 80)
    [ "$w" -gt 88 ] && w=88
    printf '%s' "$w"
}

rule() {
    local text="$1" plain="$2" n
    n=$(($(width) - ${#plain}))
    [ "$n" -lt 2 ] && n=2
    printf '%s%s%s\n' "$text" "$D" "$(printf '─%.0s' $(seq "$n"))$R"
}

took() {
    local s=$((SECONDS - started))
    if [ "$s" -ge 60 ]; then printf '%dm %02ds' $((s / 60)) $((s % 60)); else printf '%ds' "$s"; fi
}

ok() { printf '   %s✓%s %s\n' "$G" "$R" "$1"; }
info() { printf '   %s· %s%s\n' "$D" "$1" "$R"; }
warn() { printf '   %s!%s %s\n' "$Y" "$R" "$1"; }

stage() {
    step=$((step + 1))
    current="$1"
    printf '\n %s◆%s %s%-9s%s%s%d/%d  %s%s\n' "$C" "$R" "$B" "$1" "$R" "$D" "$step" "${#plan[@]}" "$2" "$R"
}

finish() {
    local code=$?
    trap - EXIT INT
    printf '\n'
    if [ "$code" -eq 0 ]; then
        local gen
        gen=$(readlink /nix/var/nix/profiles/system | grep -o '[0-9]\+' | head -1)
        rule " ${D}╰─${R} ${G}✓${R} ${B}done${R} ${D}in $(took) · system generation ${gen:-?}${R} " " ╰─ ✓ done in $(took) · system generation ${gen:-?} "
    else
        rule " ${D}╰─${R} ${E}✗ ${B}$current failed${R} ${D}after $(took)${R} " " ╰─ ✗ $current failed after $(took) "
    fi
    exit "$code"
}

quiet() {
    local name="$1" out
    shift
    mkdir -p "$logs"
    out="$logs/$name.log"
    if "$@" >"$out" 2>&1; then
        return 0
    fi
    printf '   %s✗%s %s\n' "$E" "$R" "$*"
    local errors
    errors=$(grep -E '^\s*error:' "$out" | sed 's/^\s*//' | tail -3)
    if [ -n "$errors" ]; then
        printf '%s\n' "$errors" | while IFS= read -r line; do printf '     %s%s%s\n' "$E" "$line" "$R"; done
    else
        tail -n 8 "$out" | while IFS= read -r line; do printf '     %s%s%s\n' "$D" "$line" "$R"; done
    fi
    printf '     %sfull log: %s%s\n' "$D" "$out" "$R"
    exit 1
}

update() {
    stage flake "update inputs"
    local before changes
    before=$(jq -c '.nodes' "$flake/flake.lock")
    quiet flake-update nix flake update --flake "$flake" --allow-dirty-locks
    changes=$(jq -r --argjson old "$before" '
        def short: if .rev then .rev[0:7] elif .narHash then .narHash[7:14] else "new" end;
        .nodes as $new | .nodes.root.inputs | to_entries[] | select(.value | type == "string") | .value as $id
        | ($old[$id].locked // {}) as $o | ($new[$id].locked // {}) as $n
        | select(($o.rev // $o.narHash) != ($n.rev // $n.narHash))
        | [.key, ($o | short), ($n | short), (($n.lastModified // 0) | todate | .[0:10])] | @tsv' "$flake/flake.lock")
    if [ -z "$changes" ]; then
        info "every input is current"
        return
    fi
    while IFS=$'\t' read -r name old new date; do
        printf '   %s↻%s %-15s %s%s%s %s→%s %s  %s%s%s\n' "$C" "$R" "$name" "$D" "$old" "$R" "$D" "$R" "$new" "$D" "$date" "$R"
    done <<<"$changes"
}

gitsync() {
    stage git "commit, pull, push"
    cd "$flake" || exit 1
    git add -A
    if git diff --cached --quiet; then
        info "nothing to commit"
    else
        local files plus minus
        read -r files plus minus < <(git diff --cached --numstat | awk '{f++; a+=$1; d+=$2} END {print f, a+0, d+0}')
        quiet git-commit git commit -q -m "$msg"
        ok "$(git log -1 --format=%h) $msg  ${D}$files file$([ "$files" = 1 ] || printf s) ${G}+$plus${R}${D} ${E}−$minus${R}"
    fi
    local head
    head=$(git rev-parse HEAD)
    quiet git-pull git pull -q --rebase origin main
    if [ "$(git rev-parse HEAD)" = "$head" ]; then
        info "up to date with origin/main"
    else
        ok "↓ pulled $(git rev-list --count "$head"..HEAD) commits"
    fi
    if [ "$(git rev-parse HEAD)" = "$(git rev-parse origin/main 2>/dev/null)" ]; then
        info "nothing to push"
    else
        local from
        from=$(git rev-parse --short origin/main 2>/dev/null)
        quiet git-push git push -q origin main
        ok "↑ ${from:-?}..$(git rev-parse --short HEAD) → origin/main"
    fi
}

system() {
    stage system "build and switch"
    sudo /run/current-system/sw/bin/nh os switch "$flake" -H "$host" -R || exit 1
}

home() {
    stage home "home-manager switch"
    nh home switch "$flake" -c "$host" -b backup || exit 1
}

clean() {
    stage clean "old generations and garbage"
    sudo /run/current-system/sw/bin/nh clean all || exit 1
}

reload() {
    stage desktop "reload compositors"
    if pgrep -x Hyprland >/dev/null; then
        hyprctl reload >/dev/null
        local errors
        errors=$(hyprctl configerrors | sed '/^\s*$/d')
        if [ -z "$errors" ]; then
            ok "hyprland reloaded, no config errors"
        else
            warn "hyprland config errors:"
            printf '%s\n' "$errors" | while IFS= read -r line; do printf '     %s%s%s\n' "$Y" "$line" "$R"; done
        fi
    else
        info "hyprland not running"
    fi
    if [ -n "${SWAYSOCK:-}" ]; then
        swaymsg reload >/dev/null && ok "sway reloaded"
    else
        info "sway not running"
    fi
}

check() {
    stage check "nix flake check"
    quiet flake-check nix flake check "$flake"
    ok "flake checks pass"
}

trial() {
    stage system "build and activate, not as boot default"
    sudo /run/current-system/sw/bin/nh os test "$flake" -H "$host" -R || exit 1
}

homebuild() {
    stage home "home-manager build"
    nh home build "$flake" -c "$host" || exit 1
}

hypr() {
    stage desktop "hyprland config"
    local errors
    errors=$(hyprctl configerrors 2>/dev/null | sed '/^\s*$/d')
    if [ -z "$errors" ]; then ok "no config errors"; else
        warn "hyprland config errors:"
        printf '%s\n' "$errors" | while IFS= read -r line; do printf '     %s%s%s\n' "$Y" "$line" "$R"; done
    fi
}

trap finish EXIT
trap 'exit 130' INT

branch=$(git -C "$flake" rev-parse --abbrev-ref HEAD 2>/dev/null)
short=$(git -C "$flake" rev-parse --short HEAD 2>/dev/null)
printf '\n'
rule " ${D}╭─${R} ${B}nixos${R} ${D}·${R} ${C}$mode${R} ${D}· $branch@$short · $(date +%H:%M)${R} " " ╭─ nixos · $mode · $branch@$short · $(date +%H:%M) "

for s in "${plan[@]}"; do
    "$s"
done
