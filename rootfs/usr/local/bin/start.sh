#!/bin/sh
mkdir -p /tmp/lists /etc/app/feed
for f in /etc/app/seeds/*.yaml; do b=$(basename "$f"); [ -f "/tmp/lists/$b" ] || cp "$f" "/tmp/lists/$b"; done
sed -i "s/__UUID__/$APP_UUID/g" /etc/app/core.yaml
sed -i "s/__TOKEN__/$APP_TOKEN/g" /etc/app/edge.conf
sed -i "s/__UR_HOST__/$UR_HOST/g; s/__UR_PORT__/$UR_PORT/g; s/__UR_TOKEN__/$UR_TOKEN/g" /etc/app/core.yaml
python3 - <<'PY'
import os, base64
domain=os.environ.get('APP_DOMAIN','localhost'); uid=os.environ['APP_UUID']
lines=[]
for cc,name in [('jp','JP-home'),('us','US-home'),('ur','UR-JP-home')]:
    lines.append(f"vless://{uid}@{domain}:443?encryption=none&security=tls&type=ws&host={domain}&path=%2Fch%2F{cc}#{name}")
open('/etc/app/feed/list.txt','w').write(base64.b64encode(("\n".join(lines)).encode()).decode())
PY
GOMEMLIMIT=280MiB /usr/local/bin/core -d /tmp -f /etc/app/core.yaml &
GOMEMLIMIT=48MiB /usr/local/bin/refresh &
exec env GOMEMLIMIT=64MiB /usr/local/bin/edge run --config /etc/app/edge.conf --adapter caddyfile
