#!/bin/bash
# usage: run-date.sh <label> [<YYYY-MM-DD>]
# Runs the prebuilt test binaries twice. With a date, the clock is moved first and put back at the end.
label=$1; day=$2
out=$GITHUB_WORKSPACE/out/$VARIANT/$label; mkdir -p "$out"
if [ -n "$day" ]; then
  real0=$(date +%s); up0=$(cut -d' ' -f1 /proc/uptime | cut -d. -f1)
  sudo timedatectl set-ntp false || true
  sudo systemctl stop systemd-timesyncd chrony 2>/dev/null || true
  sudo date -u -s "$day 12:00:00" >/dev/null
fi
echo "date(1): $(date -u +%FT%TZ)  Go time.Now(): $(/tmp/bins/now)" | tee "$out/clock.txt"
for round in 1 2; do
  while read -r name dir; do
    ( cd "$GITHUB_WORKSPACE/src/$dir" && timeout 600 "/tmp/bins/$name.test" -test.v -test.count=1 > "$out/r$round-$name.txt" 2>&1; echo "exit $?" >> "$out/r$round-$name.txt" )
    if [ "$name" = "security_pkg_pki_util" ]; then
      ( cd "$GITHUB_WORKSPACE/src/$dir" && timeout 600 "/tmp/bins/$name.test" -test.v -test.count=1 -test.skip '^TestGenCertFromCSR$' > "$out/r$round-$name-skipGenCertFromCSR.txt" 2>&1; echo "exit $?" >> "$out/r$round-$name-skipGenCertFromCSR.txt" )
    fi
  done < /tmp/bins/list.txt
done
if [ -n "$day" ]; then
  up1=$(cut -d' ' -f1 /proc/uptime | cut -d. -f1)
  sudo date -u -s "@$((real0 + up1 - up0))" >/dev/null
  sudo systemctl start chrony 2>/dev/null || true
  echo "clock back: $(date -u +%FT%TZ)" | tee -a "$out/clock.txt"
fi
python3 "$GITHUB_WORKSPACE/proof/.proof/summary.py" "$out"
