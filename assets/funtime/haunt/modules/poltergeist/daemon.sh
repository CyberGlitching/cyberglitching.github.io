#!/usr/bin/env bash
DIR=/usr/local/lib/haunt/poltergeist/ambient
MIN=${HAUNT_POLTER_MIN:-180}
MAX=${HAUNT_POLTER_MAX:-480}

sleep 30
while true; do
    span=$((MAX - MIN)); (( span < 1 )) && span=1
    sleep $((RANDOM % span + MIN))
    shopt -s nullglob
    fx=("$DIR"/*.sh)
    (( ${#fx[@]} )) || continue
    pick="${fx[$((RANDOM % ${#fx[@]}))]}"
    echo "$(date '+%F %T') $(basename "$pick" .sh)" >> /tmp/haunt-poltergeist.log 2>/dev/null
    bash "$pick" >/dev/null 2>&1 &
done
