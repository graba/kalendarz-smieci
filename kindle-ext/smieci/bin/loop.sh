#!/bin/sh
# Ekran śmieci: wyłącza interfejs Kindle'a i co godzinę odświeża obrazek.
# Wyjście: przytrzymaj przycisk zasilania ok. 40 s (restart przywraca zwykły Kindle).
. /mnt/us/extensions/smieci/bin/common.sh
log "start"
sleep 3
lipc-set-prop com.lab126.powerd preventScreenSaver 1
stop lab126_gui >/dev/null 2>&1
sleep 5
lipc-set-prop com.lab126.wifid enable 1 >/dev/null 2>&1
rm -f "$SHOWN"
N=0
while true; do
	# zegar synchronizuj przy starcie i potem raz na 12 godzin
	if [ $((N % 12)) -eq 0 ]; then sync_time; fi
	refresh
	N=$((N + 1))
	# przytnij log, żeby nie rósł w nieskończoność
	[ -f "$LOG" ] && [ "$(wc -l < "$LOG")" -gt 500 ] && tail -n 200 "$LOG" > "$LOG.tmp" && mv "$LOG.tmp" "$LOG"
	sleep 3600
done
