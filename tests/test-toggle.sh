#!/bin/sh
# The toggle script. It only ever starts ~/.local/bin/maprisma-launcher, and
# only while that file still has the size and SHA-256 pinned in
# release-pin.sh (here: a fake app whose own checksum a test copy of the pin
# file names); never a program found on PATH. --check says whether that copy
# is there; --dock starts nothing unless the dock is on in the app's
# settings.json, and checks that before it looks at the app file.
# HOME is a throwaway folder: the real ~/.local/bin and ~/.config are never
# looked at. The test copy runs a fake notify-send instead of the real one.
set -eu
here=$(cd "$(dirname "$0")/.." && pwd)
toggle=${TOGGLE:-$here/maprisma-launcher-toggle}
work=$(mktemp -d); trap 'rm -rf "$work"' EXIT
fail() { echo "FAIL: $*"; exit 1; }
export HOME="$work/home"
unset XDG_CONFIG_HOME
mkdir -p "$HOME/.local/bin" "$work/fake" "$work/onpath" "$work/plugin" "$work/real"

# The fake app records its arguments and session; the pins name its checksum.
printf '#!/bin/sh\nprintf "%%s\\n" "$@" > "%s/args"\n/usr/bin/ps -o sid= -p $$ > "%s/app-sid"\n' "$work" "$work" > "$work/app"
chmod 755 "$work/app"
sum=$(sha256sum "$work/app" | cut -d' ' -f1); size=$(stat -c %s "$work/app")
# A same-size impostor with another checksum.
sed 's/args/argz/' "$work/app" > "$work/impostor"; chmod 755 "$work/impostor"
for dir in plugin real; do
  cp "$here/folder-checks.sh" "$work/$dir/"
  sed -e "s/^SHA256=.*/SHA256=$sum/" -e "s/^SIZE=.*/SIZE=$size/" "$here/release-pin.sh" > "$work/$dir/release-pin.sh"
done
# "real": the script as shipped. "plugin": the same with a fake notify-send and
# sha256sum (it records each use) in front of the system folders.
cp "$toggle" "$work/real/maprisma-launcher-toggle"
sed -e "s|^PATH=/usr/bin:/bin\$|PATH=$work/fake:/usr/bin:/bin|" \
  -e "s|/usr/bin/notify-send|$work/fake/notify-send|g" "$toggle" > "$work/plugin/maprisma-launcher-toggle"
printf '#!/bin/sh\nprintf "%%s\\n" "$@" > "%s/note"\n' "$work" > "$work/fake/notify-send"
printf '#!/bin/sh\necho used >> "%s/hashed"\nexec /usr/bin/sha256sum "$@"\n' "$work" > "$work/fake/sha256sum"
chmod 755 "$work/fake/notify-send" "$work/fake/sha256sum"
# A maprisma-launcher on the caller's PATH: must never run.
printf '#!/bin/sh\ntouch "%s/path-app-ran"\n' "$work" > "$work/onpath/maprisma-launcher"
chmod 755 "$work/onpath/maprisma-launcher"

T="$work/plugin/maprisma-launcher-toggle"
R="$work/real/maprisma-launcher-toggle"
run() { PATH="$work/onpath:/usr/bin:/bin" /bin/sh "$@"; }
code_of() { set +e; run "$@"; c=$?; set -e; echo "$c"; }
wait_args() {
  i=0
  while [ ! -s "$work/args" ] && [ "$i" -lt 100 ]; do sleep 0.02; i=$((i + 1)); done
  [ -s "$work/args" ] || fail "app did not start"
}
none_started() {
  sleep 0.3
  [ ! -e "$work/args" ] && [ ! -e "$work/argz" ] && [ ! -e "$work/path-app-ran" ] || fail "$1"
}
settings="$HOME/.config/maprisma-launcher/settings.json"
dock() { mkdir -p "${settings%/*}"; printf '{\n  "language": "en",\n  "dock_enabled": %s,\n  "dock_pinned": []\n}\n' "$1" > "$settings"; }

# Not installed, only on PATH: not found, nothing started (as shipped too).
[ "$(code_of "$T" --check)" = 3 ] || fail "check without the installer's copy"
[ "$(code_of "$R" --check)" = 3 ] || fail "app on PATH trusted"
dock true
run "$R" --dock; none_started "app on PATH started as dock"
run "$T"; none_started "app on PATH toggled"
grep -q "bar to install it" "$work/note" || fail "no install note"

# The installer's copy: found, started with --toggle in its own session.
cp "$work/app" "$HOME/.local/bin/maprisma-launcher"
run "$T" --check || fail "check with the pinned copy"
run "$T"; wait_args
[ "$(cat "$work/args")" = "--toggle" ] || fail "app args"
i=0; while [ ! -s "$work/app-sid" ] && [ "$i" -lt 100 ]; do sleep 0.02; i=$((i + 1)); done
[ -s "$work/app-sid" ] && [ "$(tr -d ' ' < "$work/app-sid")" != "$(/usr/bin/ps -o sid= -p $$ | tr -d ' ')" ] || fail "app inherited terminal session"
rm -f "$work/args"

# --dock: started only while the dock is switched on.
run "$T" --dock; wait_args
[ "$(cat "$work/args")" = "--dock" ] || fail "dock args"
rm -f "$work/args"
mkdir -p "$work/xdg/maprisma-launcher"; mv "$settings" "$work/xdg/maprisma-launcher/"
XDG_CONFIG_HOME="$work/xdg" run "$T" --dock; wait_args
rm -f "$work/args" "$work/hashed"
# Off, missing, only nested, too large, a pipe, a link, a folder others may
# write to (the app's own or the root above it): nothing started, no hang, the
# app not even hashed.
mv "$work/xdg/maprisma-launcher/settings.json" "$settings"
for state in false missing nested large fifo link shared-dir shared-root relative; do
  dock true
  case $state in
    false) dock false ;;
    missing) rm "$settings" ;;
    nested) printf '{\n  "other": {\n    "dock_enabled": true\n  }\n}\n' > "$settings" ;;
    large) head -c 1048577 /dev/zero | tr '\0' ' ' >> "$settings" ;;
    fifo) rm "$settings"; mkfifo "$settings" ;;
    link) mv "$settings" "$work/linked.json"; ln -s "$work/linked.json" "$settings" ;;
    shared-dir) chmod 777 "${settings%/*}" ;;
    shared-root) chmod 777 "$HOME/.config" ;;
  esac
  if [ "$state" = relative ]; then
    XDG_CONFIG_HOME=relative timeout 5 sh -c 'PATH="$1:/usr/bin:/bin" /bin/sh "$2" --dock' _ "$work/onpath" "$T" || fail "dock $state"
  else
    timeout 5 sh -c 'PATH="$1:/usr/bin:/bin" /bin/sh "$2" --dock' _ "$work/onpath" "$T" || fail "dock $state"
  fi
  none_started "dock started with settings $state"
  [ ! -e "$work/hashed" ] || fail "app looked at with the dock $state"
  rm -f "$settings" "$work/linked.json"
  chmod 755 "${settings%/*}" "$HOME/.config"
done
# Replaced between checks: a stat in front of the system one answers for the
# small file and then puts a pipe in its place. A size check followed by a
# second open of the path would block on that pipe; one open never does.
dock true
printf '#!/bin/sh\n/usr/bin/stat "$@"; s=$?\nfor a; do case $a in */settings.json) rm -f "$a"; mkfifo "$a" ;; esac; done\nexit $s\n' > "$work/fake/stat"
chmod 755 "$work/fake/stat"
timeout 5 sh -c 'PATH="$1:/usr/bin:/bin" /bin/sh "$2" --dock' _ "$work/onpath" "$T" || fail "dock blocked on a swapped settings file"
sleep 0.3; rm -f "$settings" "$work/fake/stat" "$work/args" "$work/hashed"

# A file that is not the pinned release (another build, a link, shared folders): refused.
dock true
cp "$work/impostor" "$HOME/.local/bin/maprisma-launcher"
[ "$(code_of "$T" --check)" = 3 ] || fail "impostor accepted"
run "$T" --dock; run "$T"; none_started "impostor started"
cp "$work/app" "$HOME/.local/bin/maprisma-launcher"
chmod 777 "$HOME/.local/bin"
[ "$(code_of "$T" --check)" = 3 ] || fail "shared ~/.local/bin trusted"
chmod 755 "$HOME/.local/bin"
ln -s "$HOME" "$work/home-link"
set +e; HOME="$work/home-link" PATH="$work/onpath:/usr/bin:/bin" /bin/sh "$T" --check; code=$?; set -e
[ "$code" = 3 ] || fail "symlinked home trusted ($code)"
mv "$HOME/.local/bin/maprisma-launcher" "$work/real-app"; ln -s "$work/real-app" "$HOME/.local/bin/maprisma-launcher"
[ "$(code_of "$T" --check)" = 3 ] || fail "linked app trusted"
rm "$HOME/.local/bin/maprisma-launcher"; mv "$work/real-app" "$HOME/.local/bin/maprisma-launcher"
[ "$(code_of "$T" --bogus)" = 2 ] || fail "took another argument"
none_started "something started by a refused call"

# As shipped: the PATH is fixed before anything runs, the pins are one file.
grep -qx 'PATH=/usr/bin:/bin' "$toggle" || fail "PATH not fixed"
! grep -q 'command -v' "$toggle" || fail "a PATH lookup"
echo "toggle: OK"
