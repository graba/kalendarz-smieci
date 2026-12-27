#!/bin/sh
# Wspólne ustawienia i funkcje ekranu śmieci
DIR=/mnt/us/extensions/smieci
URL=https://raw.githubusercontent.com/graba/kalendarz-smieci/main/kindle
LOG=$DIR/log.txt
IMG=/tmp/smieci.png
SHOWN=/tmp/smieci-shown.png
TZ_PL="CET-1CEST,M3.5.0,M10.5.0/3"
# Napis o baterii: kolumna eips; wiersz wykrywany automatycznie (ostatni, który działa)
BATT_COL=1
ROWFILE=/tmp/smieci-battrow

log() { echo "$(date '+%Y-%m-%d %H:%M:%S') $*" >> "$LOG"; }

# Zegar Kindle'a bywa wyzerowany: ustaw go z nagłówka Date serwera GitHub (UTC)
sync_time() {
	H=$(curl -sI -m 30 https://raw.githubusercontent.com/ 2>/dev/null | grep -i '^date:' | head -1)
	[ -z "$H" ] && return 1
	# "date: Mon, 28 Dec 2026 23:14:05 GMT" -> "2026-12-28 23:14:05"
	T=$(echo "$H" | awk '{
		split("Jan Feb Mar Apr May Jun Jul Aug Sep Oct Nov Dec", m, " ");
		for (i = 1; i <= 12; i++) if (m[i] == $4) mm = i;
		printf "%s-%02d-%02d %s", $5, mm, $3, $6 }')
	date -u -s "$T" >/dev/null 2>&1 && log "zegar: $T UTC"
}

# Poziom baterii w % i czy się ładuje (+)
batt() {
	L=$(lipc-get-prop com.lab126.powerd battLevel 2>/dev/null)
	[ -z "$L" ] && L=$(gasgauge-info -c 2>/dev/null | tr -dc '0-9')
	C=$(lipc-get-prop com.lab126.powerd isCharging 2>/dev/null)
	S="${L:-?}%"
	[ "$C" = "1" ] && S="$S+"
	echo "$S"
}

# Napis na dole ekranu: bateria i godzina odświeżenia; zapis do logu
show_batt() {
	B=$(batt)
	HM=$(TZ="$TZ_PL" date +%H:%M)
	TXT="$(printf '%-34s' "Bateria $B   odswiezono $HM")"
	if [ -s "$ROWFILE" ]; then
		eips "$BATT_COL" "$(cat "$ROWFILE")" "$TXT" >/dev/null 2>&1
	else
		# szukaj od dołu pierwszego wiersza, który eips przyjmie
		for r in 39 38 37 36 35 34 33 32 31 30 29 28; do
			OUT=$(eips "$BATT_COL" "$r" "$TXT" 2>&1)
			RC=$?
			if [ $RC -eq 0 ] && ! echo "$OUT" | grep -qi -e error -e invalid -e usage -e range; then
				echo "$r" > "$ROWFILE"
				log "napis o baterii w wierszu $r"
				break
			fi
			log "wiersz $r odrzucony (kod $RC: $OUT)"
		done
	fi
	log "bateria $B"
}

today() { TZ="$TZ_PL" date +%Y-%m-%d; }

# Pobierz obrazek na dziś (albo brak.png) i pokaż, jeśli się zmienił
refresh() {
	D=$(today)
	if curl -fsS -m 60 -o "$IMG" "$URL/$D.png" 2>>"$LOG" || curl -fsS -m 60 -o "$IMG" "$URL/brak.png" 2>>"$LOG"; then
		if ! cmp -s "$IMG" "$SHOWN"; then
			eips -c
			eips -f -g "$IMG"
			cp "$IMG" "$SHOWN"
			log "pokazano obrazek dla $D"
		fi
	else
		log "nie udalo sie pobrac obrazka dla $D"
	fi
	show_batt
}
