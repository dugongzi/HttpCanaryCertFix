#!/system/bin/sh
set -eu
dir=$(cd "${0%/*}" && pwd -P)
umask 077
exec >>"$dir/ca.log" 2>&1
echo "$(date) phase=$1"
app=/data/user/0/com.guoshi.httpcanary
cache=$app/cache
pem=HttpCanary.pem
marker=HttpCanary.jks
name=87bc3517.0
if [ ! -d "$cache" ] || [ -L "$cache" ]; then
    echo "cache unavailable, unlock and retry"
    exit 1
fi
cd "$cache"
owner=$(stat -c %u "$app")
if [ ! -f "$pem" ] || [ -L "$pem" ] || [ "$(stat -c %u "$pem")" != "$owner" ]; then
    echo "missing or invalid HttpCanary.pem"
    exit 1
fi
work=$(mktemp -d "$dir/.ca.XXXXXX")
stage=$work/store
mkdir "$stage"
mounted=0
cleanup() {
    if [ "$mounted" = 1 ]; then umount "$stage" || return; fi
    rm -f "$work/$name"
    rmdir "$stage" "$work"
}
trap cleanup EXIT
[ "$(stat -c %s "$pem")" -le 16384 ]
cp -P "$pem" "$work/$name"
[ -f "$work/$name" ] && [ ! -L "$work/$name" ] || exit 1
cmp -s "$pem" "$work/$name"
awk 'NR==1 {if ($0!="-----BEGIN CERTIFICATE-----") exit 1; next}
     end {exit 1}
     /^-----END CERTIFICATE-----$/ {end=1; next}
     !/^[A-Za-z0-9+\/=]+$/ {exit 1}
     END {if (!end || NR<4) exit 1}' "$work/$name" || { echo "invalid PEM"; exit 1; }

merge_store() {
    target=$1
    old=0
    # Only retire the exact legacy CA shipped as .1 in v1.4.
    if [ -f "$target/87bc3517.1" ] && sha256sum "$target/87bc3517.1" | grep -q '^9f5828b1aa6b524bf4f6d4a314d42595e409ad54d79cc032f1016bbf96c419c4 '; then
        old=1
    fi
    if [ "$old" = 0 ] && cmp -s "$work/$name" "$target/$name"; then
        echo "already present $target"
        return
    fi
    mount -t tmpfs -o mode=0755,nodev,nosuid,noexec tmpfs "$stage"
    mounted=1
    cp -R "$target/." "$stage/"
    if [ "$old" = 1 ]; then rm -f "$stage/87bc3517.1"; fi
    rm -f "$stage/$name"
    cp "$work/$name" "$stage/"
    chown 0:0 "$stage" "$stage"/*
    chmod 0755 "$stage"
    chmod 0644 "$stage"/*
    label=$(ls -Zd "$target" | awk '{print $1}')
    /system/bin/chcon -R "$label" "$stage"
    mount -o remount,ro,nodev,nosuid,noexec "$stage"
    mount -o bind "$stage" "$target"
    umount "$stage"
    mounted=0
    cmp -s "$work/$name" "$target/$name"
    echo "mounted $target"
}

apex=/apex/com.android.conscrypt/cacerts
if [ -d "$apex" ]; then merge_store "$apex"; fi
merge_store /system/etc/security/cacerts
cmp -s "$work/$name" "$pem"
if [ -L "$marker" ]; then echo "refusing symlink"; exit 1; fi
if [ ! -e "$marker" ]; then
    # Create exclusively with mode 0600. Never truncate an existing keystore.
    (set -C; : > "$marker")
    chown -h "$owner:$(stat -c %g "$pem")" "$marker"
    /system/bin/chcon -h "$(ls -Zd "$pem" | awk '{print $1}')" "$marker"
    echo "created $marker"
fi
ls -lnZ "$marker"
echo done
