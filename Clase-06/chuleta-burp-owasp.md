# Chuleta · Burp Community + payloads + MobSF

## Burp Suite Community
| Acción | Cómo |
|---|---|
| Abrir navegador con proxy | Proxy → Intercept → **Open browser** |
| Frenar una petición | Intercept **On** → editar → **Forward** |
| Mandar a Repeater / Intruder | `Ctrl+R` / `Ctrl+I` |
| Enviar en Repeater | `Ctrl+Espacio` |
| URL-encode / decode selección | `Ctrl+U` / `Ctrl+Shift+U` |
| Cambiar GET ↔ POST | Clic derecho → **Change request method** |
| Ver/editar cookie, JWT, Base64 | Panel **Inspector** (derecha) |
| Introspección GraphQL | Repeater → pestaña GraphQL → clic derecho → **GraphQL → Set introspection query** |
| Comparar dos respuestas | Clic derecho → **Send to Comparer** |
| Proxy para otras herramientas | `127.0.0.1:8080` · CA en `http://burp` |
| curl por Burp | `curl -x http://127.0.0.1:8080 -k https://objetivo/` |
| sqlmap por Burp | `sqlmap -r peticion.txt --proxy=http://127.0.0.1:8080 --batch` (solo en labs) |

## Payloads de diagnóstico (una línea de teoría cada uno)
| Payload | Para qué |
|---|---|
| `'` | ¿error SQL? → la entrada llega cruda a la consulta |
| `' OR 1=1--` | condición siempre verdadera + comentar el resto |
| `admin'--` | saltar la verificación de contraseña |
| `\|whoami` · `;id` · `` `id` `` | separadores de comando de shell |
| `../../../etc/passwd` | salir del directorio permitido |
| `<script>alert(1)</script>` | XSS en contexto HTML |
| `"><svg onload=alert(1)>` | cerrar atributo y abrir etiqueta nueva |
| `<!DOCTYPE x [<!ENTITY e SYSTEM "file:///etc/passwd">]>` + `&e;` | XXE lectura de archivo |
| `http://localhost/admin` · `http://169.254.169.254/` | SSRF a interno / metadata de nube |
| `{"$ne":""}` · `{"$regex":"admin.*"}` | NoSQL operator injection |
| `%23` (#) · `%26` (&) | truncar / inyectar parámetros en la API interna (SSPP) |

## APIs — checklist rápido
1. Buscar docs: `/api`, `/api/docs`, `/swagger`, `/swagger-ui.html`, `/openapi.json`, `/v1`, `/v2`, `/graphql`, `?wsdl`.
2. `OPTIONS /endpoint` → cabecera `Allow:` = verbos aceptados.
3. Cambiar IDs (BOLA) · cambiar verbo (BFLA) · añadir campos al JSON (mass assignment).
4. Cambiar `Content-Type` (JSON ↔ XML → ¿XXE?).
5. JWT: decodificar, cambiar `sub`/`role`, probar sin firma, `alg:none`, clave débil (`hashcat -m 16500`).

## Android — estático
```bash
unzip -l app.apk                          # el APK es un ZIP
apktool d app.apk -o app-apktool          # Manifest legible + smali
jadx -d app-src app.apk                   # código Java
jadx-gui app.apk                          # lo mismo con interfaz
mobsfscan app-src/                        # reglas de código de MobSF (CLI)
apkleaks -f app.apk                       # secretos, URLs, llaves
grep -n 'exported="true"' app-apktool/AndroidManifest.xml
sudo docker run -it --rm -p 8000:8000 opensecurity/mobile-security-framework-mobsf:latest  # MobSF web (mobsf/mobsf)
```

## Mapa OWASP de bolsillo
- **Web 2025:** A01 Control de acceso · A02 Configuración · A03 Cadena de suministro · A04 Criptografía · A05 Inyección · A06 Diseño inseguro · A07 Autenticación · A08 Integridad · A09 Registro y alertas · A10 Condiciones excepcionales
- **API 2023:** BOLA · Auth rota · BOPLA · Recursos sin límite · BFLA · Flujos de negocio · SSRF · Configuración · Inventario · Consumo inseguro de APIs
- **Mobile 2024:** Credenciales · Cadena de suministro · Auth/Authz · Validación E/S · Comunicación · Privacidad · Protección binaria · Configuración · Almacenamiento · Criptografía
