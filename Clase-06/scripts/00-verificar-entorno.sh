#!/usr/bin/env bash
# Clase 06 · Verificador de entorno (Kali 2026)
# Revisa: Burp, Java, conexión a PortSwigger, proxy de Burp, herramientas Android y MobSF.
set -u

ok()   { printf '  \033[32m[OK]\033[0m %s\n' "$1"; }
warn() { printf '  \033[33m[!!]\033[0m %s\n' "$1"; }
fail() { printf '  \033[31m[XX]\033[0m %s\n' "$1"; FALLOS=$((FALLOS + 1)); }
FALLOS=0

echo "== Clase 06 · Web, APIs, Web Services y Móvil =="

echo "-- Burp Suite"
if command -v burpsuite >/dev/null 2>&1; then ok "burpsuite instalado"; else fail "burpsuite no encontrado → sudo apt install -y burpsuite"; fi
if command -v java >/dev/null 2>&1; then ok "java: $(java -version 2>&1 | head -1)"; else warn "java no está en PATH (Burp de Kali trae su propio JRE)"; fi

echo "-- Proxy de Burp (abre Burp antes de esta prueba)"
if curl -s -o /dev/null -m 5 -x http://127.0.0.1:8080 http://burp/cert; then
  ok "Burp escucha en 127.0.0.1:8080"
else
  warn "Burp no responde en 127.0.0.1:8080 (¿está abierto?)"
fi

echo "-- Internet hacia PortSwigger"
codigo=$(curl -s -o /dev/null -m 10 -w '%{http_code}' https://portswigger.net/web-security || echo 000)
if [ "$codigo" = "200" ]; then ok "portswigger.net accesible"; else fail "sin acceso a portswigger.net (HTTP $codigo)"; fi

echo "-- Android estático (opción B, sin Docker)"
for h in jadx apktool unzip; do
  if command -v "$h" >/dev/null 2>&1; then ok "$h"; else warn "$h falta → sudo apt install -y $h"; fi
done
for h in mobsfscan apkleaks; do
  if command -v "$h" >/dev/null 2>&1; then ok "$h"; else warn "$h falta → pipx install $h"; fi
done

echo "-- MobSF web (opción A)"
if command -v docker >/dev/null 2>&1; then
  ok "docker disponible"
  if sudo -n docker image inspect opensecurity/mobile-security-framework-mobsf:latest >/dev/null 2>&1; then
    ok "imagen de MobSF ya descargada"
  else
    warn "imagen de MobSF no descargada aún → sudo docker pull opensecurity/mobile-security-framework-mobsf:latest (~1 GB, hazlo antes de clase)"
  fi
else
  warn "docker no instalado → usa la opción B o: sudo apt install -y docker.io"
fi

echo "-- APK de práctica"
APK="$HOME/clase06/apk/InsecureBankv2.apk"
if [ -s "$APK" ]; then ok "InsecureBankv2.apk presente ($(sha256sum "$APK" | cut -c1-16)…)"; else warn "falta $APK (ver Lab 5.1)"; fi

echo
if [ "$FALLOS" -eq 0 ]; then echo "Entorno listo. A cazar labs."; else echo "Hay $FALLOS problema(s) bloqueante(s). Revísalos antes de empezar."; fi
exit "$FALLOS"
