#!/bin/bash
# Days until Christmas for polybar
today=$(date +%s)
year=$(date +%Y)
xmas=$(date -d "$year-12-25" +%s)
md=$(date +%m%d)
if [ "$md" = "1225" ]; then echo "Merry Christmas!"; exit; fi
[ "$today" -gt "$xmas" ] && xmas=$(date -d "$((year+1))-12-25" +%s)
echo "$(( (xmas - today) / 86400 + 1 ))d to Xmas"
