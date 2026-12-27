#!/bin/sh
# Uruchamia pętlę w tle, odłączoną od KUAL
nohup /bin/sh /mnt/us/extensions/smieci/bin/loop.sh >/dev/null 2>&1 &
