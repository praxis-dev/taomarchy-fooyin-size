#!/usr/bin/env bash
# Checks the factor against fake system settings.
set -euo pipefail
here=$(cd "$(dirname "$0")/.." && pwd)
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
mkdir -p "$tmp/bin" "$tmp/config/qtengine"
fail=0

check() { # name, expected, qt size, gtk font, text scaling
  echo "{\"theme\":{\"font\":{\"size\":$3}}}" > "$tmp/config/qtengine/config.json"
  cat > "$tmp/bin/gsettings" <<G
#!/usr/bin/env bash
case "\$3" in
  font-name) echo "'$4'" ;;
  text-scaling-factor) echo "$5" ;;
esac
G
  chmod +x "$tmp/bin/gsettings"
  local got
  got=$(env -u FOOYIN_SCALE PATH="$tmp/bin:$PATH" XDG_CONFIG_HOME="$tmp/config" \
    "$here/bin/fooyin" --scale-factor)
  if [[ "$got" == "$2" ]]; then echo "ok   $1"; else echo "FAIL $1: got $got, want $2"; fail=1; fi
}

check "usual sizes"         0.74 11 "Adwaita Sans 9" 0.9091
check "same size"           1.00 11 "Adwaita Sans 11" 1.0
check "font name with digit" 0.90 10 "Noto Sans 2 9" 1.0
check "lower limit"         0.50 30 "Adwaita Sans 9" 1.0
check "no qt size"          1    0  "Adwaita Sans 9" 1.0

got=$(FOOYIN_SCALE=0.9 "$here/bin/fooyin" --scale-factor)
if [[ "$got" == "0.9" ]]; then echo "ok   FOOYIN_SCALE"; else echo "FAIL FOOYIN_SCALE: got $got"; fail=1; fi

# Font: the family fontconfig gives for "monospace" goes into a copy of the
# Qt settings; the rest of the settings is kept.
cat > "$tmp/bin/fc-match" <<'G'
#!/usr/bin/env bash
echo "Test Mono"
G
chmod +x "$tmp/bin/fc-match"
echo '{"theme":{"style":"Fusion","font":{"family":"Adwaita Sans","size":11}}}' \
  > "$tmp/config/qtengine/config.json"
real="$tmp/bin/real"
printf '#!/usr/bin/env bash\necho "$QTENGINE_CONFIG"\n' > "$real"
chmod +x "$real"
wrapper="$tmp/bin/wrapper"
sed "s|^real=.*|real=$real|" "$here/bin/fooyin" > "$wrapper"
chmod +x "$wrapper"
run() { env -u QTENGINE_CONFIG PATH="$tmp/bin:$PATH" XDG_CONFIG_HOME="$tmp/config" \
  XDG_CACHE_HOME="$tmp/cache" "$@"; }

got=$(run env -u FOOYIN_FONT "$wrapper" --font)
if [[ "$got" == "Test Mono" ]]; then echo "ok   font from fontconfig"; else echo "FAIL font: got $got"; fail=1; fi

conf=$(run env -u FOOYIN_FONT "$wrapper")
got=$(jq -c '.theme' "$conf" 2>/dev/null)
want='{"style":"Fusion","font":{"family":"Test Mono","size":11}}'
if [[ "$got" == "$want" ]]; then echo "ok   settings copy"; else echo "FAIL settings copy: got $got"; fail=1; fi

conf=$(run env FOOYIN_FONT=Inter "$wrapper")
got=$(jq -r '.theme.font.family' "$conf" 2>/dev/null)
if [[ "$got" == "Inter" ]]; then echo "ok   FOOYIN_FONT"; else echo "FAIL FOOYIN_FONT: got $got"; fail=1; fi

got=$(run env FOOYIN_FONT= "$wrapper")
if [[ -z "$got" ]]; then echo "ok   empty FOOYIN_FONT keeps the Qt font"; else echo "FAIL empty FOOYIN_FONT: got $got"; fail=1; fi

got=$(run env QTENGINE_CONFIG=/own.json "$wrapper")
if [[ "$got" == "/own.json" ]]; then echo "ok   caller's QTENGINE_CONFIG"; else echo "FAIL caller's QTENGINE_CONFIG: got $got"; fail=1; fi
exit $fail
