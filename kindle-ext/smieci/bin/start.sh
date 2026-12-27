#!/bin/sh
# Uruchamia pętlę w tle w osobnej sesji, żeby przeżyła wyłączenie interfejsu (i KUAL)
L=/mnt/us/extensions/smieci/log.txt
echo "$(date '+%Y-%m-%d %H:%M:%S') start.sh" >> "$L"
if command -v setsid >/dev/null 2>&1; then
	setsid /bin/sh /mnt/us/extensions/smieci/bin/loop.sh </dev/null >>"$L" 2>&1 &
else
	echo "brak setsid, uzywam nohup" >> "$L"
	nohup /bin/sh /mnt/us/extensions/smieci/bin/loop.sh </dev/null >>"$L" 2>&1 &
fi
