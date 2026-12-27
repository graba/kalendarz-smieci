#!/bin/sh
# Test: pobiera i wyświetla obrazek raz, bez wyłączania interfejsu Kindle'a
. /mnt/us/extensions/smieci/bin/common.sh
sleep 3
sync_time
rm -f "$SHOWN"
refresh
