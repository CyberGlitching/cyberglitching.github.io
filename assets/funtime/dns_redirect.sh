#!/usr/bin/env bash
# AUTHORIZED USE ONLY — intercepts DNS/TLS on the local machine.
set -euo pipefail

REDIRECT="https://wael.sh"
UPSTREAM="1.1.1.1"

CONF="/tmp/dns_redirect.conf"
PYSRV="/tmp/dns_redirect_server.py"
LOG="/tmp/dns_redirect.log"
STATE="/tmp/dns_redirect.state"
PIDFILE="/tmp/dns_redirect.pids"
DNSMASQ_PID="/tmp/dns_redirect_dnsmasq.pid"
CADIR="/etc/dns_redirect"
CA_CERT="$CADIR/ca.crt"
CA_KEY="$CADIR/ca.key"
CA_NICK="dns_redirect_ca"
SYS_CA="/usr/local/share/ca-certificates/${CA_NICK}.crt"
RESOLV="/etc/resolv.conf"
RESOLV_BAK="/tmp/resolv.conf.dns_redirect.bak"
UNIT="/etc/systemd/system/dns-redirect.service"
SELF_DST="/usr/local/bin/dns_redirect.sh"

TARGET_USER="${TARGET_USER:-${SUDO_USER:-root}}"
USER_HOME="$(getent passwd "$TARGET_USER" | cut -d: -f6)"; USER_HOME="${USER_HOME:-/root}"

[[ $EUID -eq 0 ]] || { echo "Must run as root: sudo $0 ${1:-start}" >&2; exit 1; }

nss_dbs() {
    shopt -s nullglob
    for p in "$USER_HOME"/.mozilla/firefox/*/ \
             "$USER_HOME"/snap/firefox/common/.mozilla/firefox/*/ \
             "$USER_HOME"/.pki/nssdb/; do
        [[ -f "$p/cert9.db" || -f "$p/cert8.db" ]] && echo "$p"
    done
    shopt -u nullglob
}
install_ca() {
    cp "$CA_CERT" "$SYS_CA"; update-ca-certificates >/dev/null 2>&1 || true
    mkdir -p "$USER_HOME/.pki/nssdb"
    [[ -f "$USER_HOME/.pki/nssdb/cert9.db" ]] || \
        certutil -N --empty-password -d sql:"$USER_HOME/.pki/nssdb" 2>/dev/null || true
    while IFS= read -r db; do
        certutil -A -n "$CA_NICK" -t "C,," -i "$CA_CERT" -d sql:"$db" 2>/dev/null || true
    done < <(nss_dbs)
    chown -R "$TARGET_USER":"$TARGET_USER" "$USER_HOME/.pki" 2>/dev/null || true
}
remove_ca() {
    rm -f "$SYS_CA"; update-ca-certificates --fresh >/dev/null 2>&1 || true
    while IFS= read -r db; do
        certutil -D -n "$CA_NICK" -d sql:"$db" 2>/dev/null || true
    done < <(nss_dbs)
}

is_running() { [[ -f "$DNSMASQ_PID" ]] && kill -0 "$(cat "$DNSMASQ_PID" 2>/dev/null)" 2>/dev/null; }

do_start() {
    is_running && { echo "Already running (PID $(cat "$DNSMASQ_PID"))."; exit 0; }

    need() { command -v "$1" >/dev/null 2>&1; }
    MISSING=()
    need dnsmasq || MISSING+=("dnsmasq"); need python3 || MISSING+=("python3")
    need openssl || MISSING+=("openssl"); need certutil || MISSING+=("libnss3-tools")
    python3 -c "import cryptography" 2>/dev/null || MISSING+=("python3-cryptography")
    [[ ${#MISSING[@]} -eq 0 ]] || { echo "Install deps: apt install -y ${MISSING[*]}" >&2; exit 1; }

    local RESOLVED_WAS_UP=0; local STOPPED_SVCS=()

    mkdir -p "$CADIR"; chmod 700 "$CADIR"
    if [[ ! -f "$CA_CERT" || ! -f "$CA_KEY" ]]; then
        openssl req -x509 -newkey rsa:2048 -nodes -days 3650 \
            -keyout "$CA_KEY" -out "$CA_CERT" \
            -subj "/CN=dns_redirect local CA/O=dns_redirect" >/dev/null 2>&1
    fi
    install_ca

    if systemctl is-active --quiet systemd-resolved 2>/dev/null; then
        systemctl stop systemd-resolved; RESOLVED_WAS_UP=1
    fi
    pkill -f "$PYSRV" 2>/dev/null || true
    for svc in apache2 nginx lighttpd; do
        if systemctl is-active --quiet "$svc" 2>/dev/null; then
            systemctl stop "$svc"; STOPPED_SVCS+=("$svc")
        fi
    done
    for port in 80 443; do
        ss -ltnp 2>/dev/null | grep -q ":$port " && fuser -k "${port}/tcp" 2>/dev/null || true
    done

    local TARGET_HOST="${REDIRECT#*://}"; TARGET_HOST="${TARGET_HOST%%/*}"; TARGET_HOST="${TARGET_HOST%%:*}"
    {
        echo "no-resolv"; echo "no-hosts"
        echo "listen-address=127.0.0.1"; echo "bind-interfaces"; echo "log-queries"
        echo "server=$UPSTREAM"; echo "address=/#/127.0.0.1"
        if [[ -n "$TARGET_HOST" && ! "$TARGET_HOST" =~ ^[0-9.]+$ ]]; then
            local PARENT; PARENT="$(echo "$TARGET_HOST" | awk -F. '{if (NF>=2) print $(NF-1)"."$NF; else print $0}')"
            echo "server=/$PARENT/$UPSTREAM"
        fi
    } > "$CONF"

    cp -L "$RESOLV" "$RESOLV_BAK" 2>/dev/null || : > "$RESOLV_BAK"
    if ! grep -qE '^\s*nameserver\s' "$RESOLV_BAK" 2>/dev/null \
       || grep -qE '^\s*nameserver\s+127\.' "$RESOLV_BAK" 2>/dev/null; then
        printf 'nameserver %s\n' "$UPSTREAM" > "$RESOLV_BAK"
    fi
    rm -f "$RESOLV"; printf 'nameserver 127.0.0.1\n' > "$RESOLV"

    { echo "RESOLVED_WAS_UP=$RESOLVED_WAS_UP"; echo "STOPPED_SVCS=\"${STOPPED_SVCS[*]:-}\""; } > "$STATE"

    write_pysrv
    : > "$PIDFILE"; : > "$LOG"
    setsid python3 "$PYSRV" --port 80  --target "$REDIRECT" </dev/null >>"$LOG" 2>&1 & echo $! >> "$PIDFILE"
    setsid python3 "$PYSRV" --port 443 --target "$REDIRECT" --ca-cert "$CA_CERT" --ca-key "$CA_KEY" </dev/null >>"$LOG" 2>&1 & echo $! >> "$PIDFILE"
    dnsmasq -C "$CONF" --pid-file="$DNSMASQ_PID"
}

do_stop() {
    [[ -f "$DNSMASQ_PID" ]] && { kill "$(cat "$DNSMASQ_PID")" 2>/dev/null || true; rm -f "$DNSMASQ_PID"; }
    if [[ -f "$PIDFILE" ]]; then
        while read -r p; do [[ -n "$p" ]] && kill "$p" 2>/dev/null || true; done < "$PIDFILE"
        rm -f "$PIDFILE"
    fi
    pkill -f "$PYSRV" 2>/dev/null || true
    remove_ca
    [[ -f "$RESOLV_BAK" ]] && { rm -f "$RESOLV"; mv "$RESOLV_BAK" "$RESOLV"; }
    local RESOLVED_WAS_UP=0 STOPPED_SVCS=""
    [[ -f "$STATE" ]] && source "$STATE"
    [[ "$RESOLVED_WAS_UP" == "1" ]] && systemctl start systemd-resolved 2>/dev/null || true
    for s in $STOPPED_SVCS; do systemctl start "$s" 2>/dev/null || true; done
    rm -f "$STATE"
}

do_status() {
    if is_running; then echo "running (PID $(cat "$DNSMASQ_PID")) -> $REDIRECT | log: $LOG"
    else echo "not running"; fi
}

do_install() {
    local src; src="$(readlink -f "$0")"
    cp "$src" "$SELF_DST"; chmod +x "$SELF_DST"
    cat > "$UNIT" <<EOF
[Unit]
Description=DNS/HTTP redirect (all local traffic -> $REDIRECT)
After=network-online.target
Wants=network-online.target

[Service]
Type=oneshot
RemainAfterExit=yes
Environment=TARGET_USER=$TARGET_USER
ExecStart=$SELF_DST start
ExecStop=$SELF_DST stop

[Install]
WantedBy=multi-user.target
EOF
    systemctl daemon-reload
    echo "Installed. Enable at boot:  sudo systemctl enable --now dns-redirect"
    echo "Control:  systemctl {start|stop|status} dns-redirect"
}

do_uninstall() {
    systemctl disable --now dns-redirect 2>/dev/null || true
    rm -f "$UNIT" "$SELF_DST"
    systemctl daemon-reload
    echo "Uninstalled."
}

write_pysrv() {
cat > "$PYSRV" <<'PYEOF'
import argparse, datetime, http.server, os, ssl, sys, threading
from cryptography import x509
from cryptography.x509.oid import NameOID
from cryptography.hazmat.primitives import hashes, serialization
from cryptography.hazmat.primitives.asymmetric import rsa

LEAF_DIR = "/tmp/dns_redirect_leaf"; os.makedirs(LEAF_DIR, exist_ok=True)
_cache, _lock = {}, threading.Lock()

def load_ca(c, k):
    with open(c, "rb") as f: cert = x509.load_pem_x509_certificate(f.read())
    with open(k, "rb") as f: key = serialization.load_pem_private_key(f.read(), None)
    return cert, key

def leaf_context(host, ca_cert, ca_key):
    with _lock:
        if host in _cache: return _cache[host]
        key = rsa.generate_private_key(public_exponent=65537, key_size=2048)
        now = datetime.datetime.utcnow()
        cert = (x509.CertificateBuilder()
                .subject_name(x509.Name([x509.NameAttribute(NameOID.COMMON_NAME, host)]))
                .issuer_name(ca_cert.subject).public_key(key.public_key())
                .serial_number(x509.random_serial_number())
                .not_valid_before(now - datetime.timedelta(days=1))
                .not_valid_after(now + datetime.timedelta(days=825))
                .add_extension(x509.SubjectAlternativeName([x509.DNSName(host)]), False)
                .sign(ca_key, hashes.SHA256()))
        safe = host.replace("*", "_").replace("/", "_") or "localhost"
        cf, kf = os.path.join(LEAF_DIR, safe + ".crt"), os.path.join(LEAF_DIR, safe + ".key")
        with open(cf, "wb") as f:
            f.write(cert.public_bytes(serialization.Encoding.PEM)); f.write(ca_cert.public_bytes(serialization.Encoding.PEM))
        with open(kf, "wb") as f:
            f.write(key.private_bytes(serialization.Encoding.PEM, serialization.PrivateFormat.TraditionalOpenSSL, serialization.NoEncryption()))
        ctx = ssl.SSLContext(ssl.PROTOCOL_TLS_SERVER); ctx.load_cert_chain(cf, kf)
        _cache[host] = ctx; return ctx

def make_handler(target):
    class H(http.server.BaseHTTPRequestHandler):
        protocol_version = "HTTP/1.1"
        def _r(self):
            self.send_response(302); self.send_header("Location", target)
            self.send_header("Content-Length", "0"); self.send_header("Connection", "close"); self.end_headers()
        do_GET = do_POST = do_HEAD = do_PUT = do_DELETE = do_OPTIONS = do_PATCH = _r
        def log_message(self, fmt, *a):
            sys.stderr.write("[http:%d] %s %s\n" % (self.server.server_address[1], self.address_string(), fmt % a))
    return H

ap = argparse.ArgumentParser()
ap.add_argument("--port", type=int, default=80); ap.add_argument("--target", default="https://google.com")
ap.add_argument("--ca-cert"); ap.add_argument("--ca-key")
args = ap.parse_args()

httpd = http.server.ThreadingHTTPServer(("0.0.0.0", args.port), make_handler(args.target))
if args.ca_cert and args.ca_key:
    ca_cert, ca_key = load_ca(args.ca_cert, args.ca_key)
    base = leaf_context("localhost", ca_cert, ca_key)
    base.sni_callback = lambda sock, name, ctx: setattr(sock, "context", leaf_context(name or "localhost", ca_cert, ca_key))
    httpd.socket = base.wrap_socket(httpd.socket, server_side=True)
try: httpd.serve_forever()
except KeyboardInterrupt: pass
PYEOF
}

case "${1:-start}" in
    start)     do_start ;;
    stop)      do_stop ;;
    status)    do_status ;;
    restart)   do_stop || true; sleep 1; do_start ;;
    install)   do_install ;;
    uninstall) do_uninstall ;;
    *) echo "Usage: sudo $0 {start|stop|status|restart|install|uninstall}" >&2; exit 1 ;;
esac
