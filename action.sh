#!/system/bin/sh
dir=$(cd "${0%/*}" && pwd -P)
if ! /system/bin/sh "$dir/ca.sh" action; then
    tail -10 "$dir/ca.log"
    exit 1
fi
tail -8 "$dir/ca.log"
