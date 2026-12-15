#!/usr/bin/env bash
# ~/.config/sway/status.sh — swaybar status: CPU │ RAM │ DISK │ VPN │ date
# Pure bash builtins each second; df runs every 30 s, ip only when the VPN interface exists.

VPN_IF=${VPN_IF:-tun0}
DISK_PATH=${DISK_PATH:-/}

read_cpu() {
    local _ u n s i w q sq st
    read -r _ u n s i w q sq st _ < /proc/stat
    cpu_idle=$(( i + w ))
    cpu_total=$(( u + n + s + i + w + q + sq + st ))
}

read_mem() {
    local k v total=0 avail=0
    while read -r k v _; do
        case $k in
            MemTotal:)     total=$v ;;
            MemAvailable:) avail=$v; break ;;
        esac
    done < /proc/meminfo
    local used=$(( (total - avail) * 10 / 1048576 ))
    mem="RAM $(( used / 10 )).$(( used % 10 ))Gi / $(( (total + 524288) / 1048576 ))Gi"
}

read_disk() {
    local line
    { read -r _; read -r line; } < <(df -h --output=avail "$DISK_PATH")
    disk="DISK ${line// /} free"
}

read_vpn() {
    vpn=""
    [[ -e /sys/class/net/$VPN_IF ]] || return
    local out
    out=$(ip -4 -o addr show dev "$VPN_IF" 2>/dev/null)
    [[ $out =~ inet\ ([0-9.]+) ]] && vpn="VPN ${BASH_REMATCH[1]}"
}

out=""
add() {  # add <text> [last]
    local sep=true
    [[ $2 == last ]] && sep=false
    out+="${out:+,}{\"full_text\":\"$1\",\"separator\":$sep,\"separator_block_width\":21}"
}

# Sleep without forking `sleep` every second
exec {sleep_fd}<> <(:)

printf '{"version":1}\n[\n'
read_cpu; prev_idle=$cpu_idle; prev_total=$cpu_total
tick=0
while :; do
    read -rt 1 -u "$sleep_fd"

    read_cpu
    dt=$(( cpu_total - prev_total )); di=$(( cpu_idle - prev_idle ))
    cpu=$(( dt > 0 ? (100 * (dt - di) + dt / 2) / dt : 0 ))
    prev_idle=$cpu_idle; prev_total=$cpu_total

    read_mem
    (( tick % 30 == 0 )) && read_disk
    (( tick % 5  == 0 )) && read_vpn
    printf -v now '%(%A, %-d %B %Y %H:%M:%S)T' -1

    out=""
    add "CPU ${cpu}%"
    add "$mem"
    add "$disk"
    [[ -n $vpn ]] && add "$vpn"
    add "$now" last
    printf '[%s],\n' "$out"

    (( tick++ ))
done
