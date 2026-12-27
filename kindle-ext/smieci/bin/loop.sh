#!/bin/sh
# Ekran śmieci: wyłącza interfejs Kindle'a i co godzinę odświeża obrazek.
# Wyjście: przytrzymaj przycisk zasilania ok. 40 s (restart przywraca zwykły Kindle).
trap '' HUP TERM
. /mnt/us/extensions/smieci/bin/common.sh
log "loop: start (pid $$)"
sleep 5
lipc-set-prop com.lab126.powerd preventScreenSaver 1 && log "wygaszacz wylaczony"
stop lab126_gui >/dev/null 2>&1; log "interfejs zatrzymany (kod $?)"
sleep 5
lipc-set-prop com.lab126.wifid enable 1 >/dev/null 2>&1
# poczekaj na sieć (do 2 minut)
i=0
while [ $i -lt 24 ]; do
	if curl -sI -m 10 https://raw.githubusercontent.com/ >/dev/null 2>&1; then
		log "siec ok po $((i * 5)) s"
		break
	fi
	i=$((i + 1))
	sleep 5
done
[ $i -ge 24 ] && log "brak sieci po 2 min (stan wifi: $(lipc-get-prop com.lab126.wifid cmState 2>/dev/null))"
rm -f "$SHOWN"
N=0
while true; do
	if [ $((N % 12)) -eq 0 ]; then sync_time; fi
	refresh
	N=$((N + 1))
	[ -f "$LOG" ] && [ "$(wc -l < "$LOG")" -gt 500 ] && tail -n 200 "$LOG" > "$LOG.tmp" && mv "$LOG.tmp" "$LOG"
	sleep 3600
done
