#!/bin/bash
# Runs many projects on one server. Each has its own user, folder, port and log, and starts by itself with the server.
#   project deploy NAME PORT [http|tcp|udp] < files.tar.gz   a new project, or a new version of it
#   project back NAME                       the version before this one
#   project remove NAME... [--with-data]    stops them and deletes their files; their data stays unless you add --with-data
#   project list                            all projects, and which updates did not work
#   project logs NAME                       its log, and the last lines of an update that did not work
# The files need a start.sh, which starts the project on 0.0.0.0 and the port in $PORT. A build.sh, if there is one, runs first.
# $PROJECT is its name. A project writes only to the folder in $DATA_DIR, which updates never touch. Its secrets go in /srv/projects/NAME/env, one KEY=value per line.
set -uo pipefail
base=/srv/projects; act=list; name=; dir=; unit=; why=
[ $# -ge 1 ] && act=$1
stop() { echo "$1" >&2; exit 1; }
help() { sed -n '2,/^set /p' "$0" | sed '$d; s/^# *//; s/^project /  project /'; }
pick() {
  [[ "$1" =~ ^[a-z0-9][a-z0-9-]{0,27}$ ]] || stop "$1 is not a name of a project. Names have small letters, digits and dashes, at most 28 of them."
  name=$1; dir=$base/$name; unit=project@$name
}
# Nothing extra is ever ignored: a word nobody reads is a wish nobody grants.
most=2
case "$act" in help|-h|--help) help; exit 0 ;; deploy) most=4 ;; back|logs) ;; remove) most=1000 ;; list) most=1 ;; *) help >&2; exit 1 ;; esac
[ $# -le $most ] || stop "That is more than project $act understands. project --help shows how it works."
if [ $most -gt 1 ]; then [ $# -ge 2 ] || stop "Which project? For example: project $act shop"; [ "$act" = remove ] || pick "$2"; fi
[ "$(id -u)" = 0 ] || exec sudo -n "$0" "$@"
mkdir -p $base

prepare() {
  local kind file changed=; id project-build >/dev/null 2>&1 || useradd --system --create-home --shell /usr/sbin/nologin project-build
  # project@NAME is what visitors reach. project-trial@NAME runs a new version beside it for a moment, on a spare port.
  for kind in "project current port" "project-trial trial trial-port"; do
    set -- $kind; file=/etc/systemd/system/$1@.service; sed "s/CURRENT/$2/; s/PORT-FILE/$3/" > "$file.new" <<'UNIT'
[Unit]
Description=Project %i
After=network-online.target
Wants=network-online.target
StartLimitIntervalSec=0
[Service]
DynamicUser=yes
User=p-%i
StateDirectory=projects/%i
Environment=PROJECT=%i HOST=0.0.0.0 HOME=/var/lib/projects/%i DATA_DIR=/var/lib/projects/%i
EnvironmentFile=-/srv/projects/%i/env
EnvironmentFile=/srv/projects/%i/PORT-FILE
WorkingDirectory=/srv/projects/%i/CURRENT
ExecStart=/bin/sh start.sh
Restart=always
RestartSec=2
[Install]
WantedBy=multi-user.target
UNIT
    if cmp -s "$file.new" "$file"; then rm -f "$file.new"; else mv "$file.new" "$file"; changed=1; fi
  done
  [ -z "$changed" ] || systemctl daemon-reload
}
port_of() { sed -n 's/^PORT=//p' "$1/port" 2>/dev/null; }
spare_port() { local try; while :; do try=$((20000 + RANDOM % 10000)); [ -z "$(listens tcp $try)$(listens udp $try)" ] && ! grep -qsx "PORT=$try" $base/*/port && echo $try && return; done; }
kind_of() { cat "$1/kind" 2>/dev/null || echo http; }
listens() { ss -Hln $([ "$1" = udp ] && echo -u || echo -t) "sport = :$2" | awk '{print $4}'; }

# Runs, stays up, and answers. When it does not, $why says what is wrong.
answers() { # unit, port, kind
  local unit=$1 port=$2 kind=$3 code where i
  for i in $(seq 120); do
    [ "$(systemctl show -p NRestarts --value "$unit")" -ge 2 ] && { why="It keeps stopping."; return 1; }
    where=$(listens "$kind" "$port")
    if [ -n "$where" ] && [ "$(systemctl is-active "$unit")" = active ]; then
      echo "$where" | grep -qvE '^(127\.|\[::1\])' || { why="It listens on 127.0.0.1 only, so visitors cannot reach it. Start it on 0.0.0.0."; return 1; }
      code=200; [ "$kind" = http ] && code=$(curl -s -A macserve-check -o /dev/null -m 10 -w '%{http_code}' "http://127.0.0.1:$port/")
      if [ "$code" -ge 100 ] && [ "$code" -lt 500 ]; then sleep 1; [ "$(systemctl is-active "$unit")" = active ] && return 0; fi
      [ "$code" -ge 500 ] && [ "$i" -ge 20 ] && { why="It answers with error $code."; return 1; }
    fi
    sleep 0.5
  done
  why="Nothing answers on port $port."; return 1
}
# Points the project at one version, restarts it and waits for an answer.
switch() { ln -sfn "$1" "$dir/current"; printf 'PORT=%s\n' "$2" > "$dir/port"; echo "$3" > "$dir/kind"; systemctl enable -q "$unit"; systemctl reset-failed "$unit" 2>/dev/null; systemctl restart "$unit"; answers "$unit" "$2" "$3"; }
# Runs a version beside the one visitors have. They notice nothing of it, whatever happens.
try_out() {
  local spare works=1; spare=$(spare_port); ln -sfn "$1" "$dir/trial"; printf 'PORT=%s\n' "$spare" > "$dir/trial-port"; systemctl reset-failed "project-trial@$name" 2>/dev/null; systemctl start "project-trial@$name"
  answers "project-trial@$name" "$spare" "$2" && works=0; systemctl stop "project-trial@$name"; rm -f "$dir/trial" "$dir/trial-port"; return $works
}
# The log of the version that was tried last, for project logs. A log can hold secrets, so other projects cannot read it.
keep() { (umask 077; tee "$dir/tried"); }
log_of() { echo "The last lines of its log:" >&2; journalctl -u "$1" --since "@$since" -n 30 --no-pager -o cat | grep -vE "^(Start|Stopp|project(-trial)?@)" | tail -40 | keep | tail -15 >&2; }
# What went wrong with the last update stays in the list until one works.
failed() { printf '%s: %s\n' "$(date '+%Y-%m-%d %H:%M')" "$why" > "$dir/problem"; }

case "$act" in
  deploy)
    [ $# -ge 3 ] && [[ "$3" =~ ^[0-9]{4,5}$ ]] && [ "$3" -ge 1024 ] && [ "$3" -le 65535 ] || stop "Which port? Any free one from 1024 to 65535, for example: project deploy $name 4001 < files.tar.gz"
    port=$3; kind=http; [ $# -ge 4 ] && kind=$4; [[ "$kind" =~ ^(http|tcp|udp)$ ]] || stop "Use http, tcp or udp."
    exec 8> $base/.prepare; flock 8; prepare
    other=$(grep -lsx "PORT=$port" $base/*/port | grep -vx "$dir/port" | head -1)
    [ -z "$other" ] || stop "Port $port belongs to $(basename "$(dirname "$other")"). Choose another one."
    was=$(port_of "$dir"); [ "$was" = "$port" ] || [ -z "$(listens "$kind" "$port")" ] || stop "Something else already uses port $port. Choose another one."
    mkdir -p "$dir/versions"; [ -n "$was" ] || printf 'PORT=%s\n' "$port" > "$dir/port"; flock -u 8; exec 9> "$dir/lock"; flock 9
    forget() { rm -rf -- "$new"; [ -e "$dir/current" ] || rm -rf -- "$dir"; }
    new=$dir/versions/$(date +%Y%m%d-%H%M%S-%3N); mkdir "$new"
    tar -xzf - --no-same-owner --exclude='._*' --exclude=.DS_Store -C "$new" 2>/dev/null || { forget; stop "The files did not arrive whole. Send them as a .tar.gz on standard input. Nothing was changed."; }
    [ -f "$new/start.sh" ] || { forget; stop "There is no start.sh at the top of the files. Nothing was changed."; }
    chown -R project-build: "$new"
    if [ -f "$new/build.sh" ]; then
      (cd "$new" && PORT=$port PROJECT=$name HOME=/home/project-build runuser -u project-build -- /bin/sh build.sh) 2>&1 | keep >&2 || { why="build.sh failed."; [ -L "$dir/current" ] && failed; forget; stop "build.sh failed. Nothing was changed."; }
    fi
    chmod -R a+rX "$new"; old=$(readlink "$dir/current"); oldkind=$(kind_of "$dir")
    since=$(date +%s.%6N)
    if [ -n "$old" ] && ! try_out "$new" "$kind"; then
      log_of "project-trial@$name"; failed; forget; stop "The new version of $name does not work: $why Visitors still have the version before it and noticed nothing."
    fi
    if switch "$new" "$port" "$kind"; then
      ls -1d "$dir"/versions/* | head -n -3 | while read -r past; do [ "$past" = "$old" ] || rm -rf -- "$past"; done
      rm -f "$dir/problem" "$dir/tried"; echo "$name is running on port $port, version $(basename "$new")."; exit 0
    fi
    log_of "$unit"
    if [ -n "$old" ]; then
      failed; problem=$why
      if switch "$old" "$was" "$oldkind"; then forget; stop "The new version of $name did not work: $problem The version before it is back and answers."; fi
      stop "The new version of $name did not work: $problem The version before it does not answer either."
    fi
    systemctl disable -q --now "$unit" 2>/dev/null; forget; stop "$name did not work: $why It was taken away again." ;;
  back)
    now=$(readlink "$dir/current") || stop "There is no project called $name."
    past=$(ls -1d "$dir"/versions/* | grep -B1 -x "$now" | grep -vx "$now"); [ -n "$past" ] || stop "There is no earlier version of $name."
    switch "$past" "$(port_of "$dir")" "$(kind_of "$dir")" || stop "$name was put back to $(basename "$past"), but does not work: $why"
    echo "$name is back on version $(basename "$past")." ;;
  remove)
    shift; all=; names=; missing=0
    for word in "$@"; do case "$word" in --with-data) all=1 ;; *) pick "$word"; names="$names $word" ;; esac; done
    [ -n "$names" ] || stop "Which project? For example: project remove shop"
    for word in $names; do
      pick "$word"; data=/var/lib/private/projects/$name
      if [ ! -d "$dir" ] && { [ -z "$all" ] || [ ! -d "$data" ]; }; then echo "There is no project called $name." >&2; missing=1; continue; fi
      systemctl disable -q --now "$unit" 2>/dev/null; systemctl reset-failed "$unit" 2>/dev/null; rm -rf -- "$dir"
      if [ -n "$all" ]; then rm -rf -- "$data"; rm -f -- "/var/lib/projects/$name"; echo "$name and its data are gone."
      elif [ -n "$(ls -A "$data" 2>/dev/null)" ]; then echo "$name is gone. Its data is still in $data."; else echo "$name is gone."; fi
    done; exit $missing ;;
  logs)
    [ -d "$dir" ] || stop "There is no project called $name."
    journalctl -u "$unit" -n 100 --no-pager -o short-iso
    if [ -f "$dir/problem" ]; then echo; echo "Its last update did not work, $(cat "$dir/problem") The last lines of that version:"; tail -40 "$dir/tried" 2>/dev/null; fi ;;
  list) for dir in $base/*/; do [ -L "$dir/current" ] || continue; name=$(basename "$dir"); printf '%-28s port %-5s  %-11s  version %s\n' "$name" "$(port_of "$dir")" "$([ "$(systemctl is-active "project@$name")" = active ] && echo running || echo "not running")" "$(basename "$(readlink "$dir/current")")"; [ -f "$dir/problem" ] && echo "    its last update did not work, $(cat "$dir/problem") Visitors have the version before it. More: project logs $name"; done
    old=$(for data in /var/lib/private/projects/*/; do name=$(basename "$data"); [ -d "$data" ] && [ ! -d "$base/$name" ] && echo "$name"; done | xargs)
    [ -z "$old" ] || echo "Removed, but their data is still here: $old" ;;
esac
