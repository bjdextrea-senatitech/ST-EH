# Clase 06 · Laboratorio — Web, APIs, Web Services y Móvil (180 min)

> **Sin Docker para los objetivos.** Todo se ataca en **labs reales de PortSwigger Web Security Academy** (gratis, cada lab es una instancia tuya que dura ~20 min y se puede relanzar).
> Herramientas: Kali 2026 · Burp Suite Community · navegador de Burp · MobSF.
> **Evidencia por lab:** hora + petición clave (copiada de Burp) + captura del banner **"Congratulations, you solved the lab!"** → en `plantillas/bitacora-clase06.md`.

## Agenda

| Min | Bloque | Labs | OWASP |
|---|---|---|---|
| 0–20 | Teoría (PPT) | — | Web 2025 · API 2023 · Mobile 2024 |
| 20–30 | **Lab 0** · Burp + cuenta PortSwigger | — | — |
| 30–50 | **Lab 1** · Inyección | 1.1 → 1.4 | A05 · A01 |
| 50–70 | **Lab 2** · Control de acceso + SSRF | 2.1 → 2.4 | A01 · API1 · API7 |
| 70–90 | **Lab 3** · Autenticación + XSS | 3.1 → 3.4 | A07 · A05 |
| 90–100 | Pausa | | |
| 100–135 | **Lab 4** · APIs, GraphQL y Web Services | 4.1 → 4.6 | API1–API10 · A02 · A07 |
| 135–165 | **Lab 5** · Análisis estático con MobSF | InsecureBankv2 | Mobile M1–M10 |
| 165–180 | **Lab 6** · Ronda OWASP (A02, A03, A06, A08, A09, A10) + cierre | 6.1 → 6.5 | resto del Top 10 |

**Meta mínima:** Labs 1–3 completos + 4.1, 4.2, 4.4, 4.5 + MobSF con 6 hallazgos.
**Pros:** todo + sección **Retos pro** al final.

---

## Lab 0 · Preparar Burp y la Academia (10 min)

```bash
# Verificar entorno (Burp, Java, navegador, MobSF/jadx)
bash scripts/00-verificar-entorno.sh
```

1. Crea tu cuenta gratis en **https://portswigger.net/users/register** e inicia sesión (el progreso queda en tu perfil).
2. Abre Burp: `burpsuite &` → *Temporary project* → *Use Burp defaults* → **Start Burp**.
3. **Proxy → Intercept → Open browser** (navegador de Burp: ya trae proxy y certificado).
4. Confirma que **Intercept está en OFF**. Navega a cualquier lab y mira **Proxy → HTTP history**.
5. Filtro útil en HTTP history: *Filter settings* → ocultar imágenes/CSS/JS → solo ver lo que importa.
6. Instala extensiones: **Extensions → BApp Store** → `JWT Editor` y `InQL` (para GraphQL, opcional).
7. Ajuste de Repeater: *Settings → Repeater → Follow redirections: On-site only* (opcional, ahorra clics).

**Atajos que vas a usar 100 veces:** `Ctrl+R` enviar a Repeater · `Ctrl+Espacio` Send en Repeater · `Ctrl+I` a Intruder · `Ctrl+U` URL-encode · `Ctrl+Shift+U` decode.

> Cada lab: botón **ACCESS THE LAB** → se abre tu instancia `https://0a...web-security-academy.net`. Si caduca, solo vuelve a abrirlo.
> Usuario de prueba habitual: **wiener : peter**. Víctima habitual: **carlos**.

---

## Lab 1 · Inyección — OWASP A05 (20 min)

### 1.1 SQLi en WHERE para ver datos ocultos · *Apprentice* · ⭐ guiado
https://portswigger.net/web-security/sql-injection/lab-retrieve-hidden-data

1. Clic en una categoría (ej. *Gifts*). En HTTP history verás `GET /filter?category=Gifts`.
2. Envía a Repeater (`Ctrl+R`).
3. Prueba `'` al final de `Gifts` → ¿error 500? → la entrada llega cruda a SQL.
4. Payload: `Gifts'+OR+1=1--` → la consulta queda `WHERE category='Gifts' OR 1=1--' AND released=1`.
5. Abre esa URL en el navegador → **Solved**.

> Teoría: `--` comenta el resto de la consulta (el filtro `released=1` desaparece).

### 1.2 SQLi para saltar el login · *Apprentice*
https://portswigger.net/web-security/sql-injection/lab-login-bypass
- Objetivo: entrar como `administrator` sin conocer su contraseña.
- Pista: el usuario va dentro de comillas en un `WHERE username='...' AND password='...'`. ¿Qué pasa si comentas el resto?

### 1.3 Inyección de comandos del SO · *Apprentice*
https://portswigger.net/web-security/os-command-injection/lab-simple
- Objetivo: ejecutar `whoami`.
- Pista: botón **Check stock** → `POST /product/stock` con `productId` y `storeId`. El servidor arma un comando de shell con esos valores. Separadores: `|` `;` `&&`.

### 1.4 Path traversal simple · *Apprentice* (A01)
https://portswigger.net/web-security/file-path-traversal/lab-simple
- Objetivo: leer `/etc/passwd`.
- Pista: las imágenes se cargan con `GET /image?filename=XX.jpg`. En HTTP history activa ver *Images* en el filtro para encontrarla.

---

## Lab 2 · Control de acceso + SSRF — OWASP A01 · API1 · API5 · API7 (20 min)

### 2.1 Panel de administración sin protección · *Apprentice* · ⭐ guiado
https://portswigger.net/web-security/access-control/lab-unprotected-admin-functionality
1. Visita `/robots.txt`. ¿Qué ruta "esconde" el desarrollador?
2. Entra a esa ruta → elimina a `carlos` → **Solved**.

> Teoría: `robots.txt` **no** es control de acceso; solo le pide a Google que no indexe.

### 2.2 Rol controlado por un parámetro · *Apprentice*
https://portswigger.net/web-security/access-control/lab-user-role-controlled-by-request-parameter
- Objetivo: entrar a `/admin` y borrar a `carlos`.
- Pista: inicia sesión como `wiener:peter` y mira las **cookies** de la respuesta del login.

### 2.3 IDOR (Insecure Direct Object Reference) · *Apprentice* — BOLA
https://portswigger.net/web-security/access-control/lab-insecure-direct-object-references
- Objetivo: encontrar la contraseña de `carlos` e iniciar sesión.
- Pista: el **Live chat** permite descargar la transcripción. ¿Cómo se llama el archivo? ¿Qué pasa si pides otro número?

### 2.4 SSRF básico contra el propio servidor · *Apprentice* — A01:2025 / API7
https://portswigger.net/web-security/ssrf/lab-basic-ssrf-against-localhost
- Objetivo: borrar a `carlos` usando el panel `/admin` que **solo responde a localhost**.
- Pista: **Check stock** envía `stockApi=<una URL>`. ¿Y si la URL apunta a `http://localhost/...`?

---

## Lab 3 · Autenticación y XSS — OWASP A07 · A05 (20 min)

### 3.1 Enumeración de usuarios por respuestas distintas · *Apprentice* · ⭐ guiado (Intruder)
https://portswigger.net/web-security/authentication/password-based/lab-username-enumeration-via-different-responses

Listas oficiales del lab: https://portswigger.net/web-security/authentication/auth-lab-usernames y https://portswigger.net/web-security/authentication/auth-lab-passwords

1. Intenta login con cualquier dato → en HTTP history `POST /login` → `Ctrl+I`.
2. En Intruder: selecciona el valor de `username` → **Add §**. Tipo de ataque: **Sniper**.
3. *Payloads* → **Paste** la lista de usuarios → **Start attack**.
4. Ordena por **Length**: la respuesta distinta dice `Incorrect password` en vez de `Invalid username`.
5. Repite fijando ese usuario y atacando `password` → busca el **302**.
6. Inicia sesión con lo encontrado → **Solved**.

> Community limita la velocidad de Intruder: ~100 peticiones tardan 1–3 min. Es suficiente.
> Para la bitácora (A09): ¿cuántos intentos fallidos hiciste? ¿El sitio te bloqueó o alertó? → eso es **A09: falta de alertas**.

### 3.2 2FA simple bypass · *Apprentice*
https://portswigger.net/web-security/authentication/multi-factor/lab-2fa-simple-bypass
- Credenciales de la víctima: `carlos:montoya`. No tienes acceso a su correo.
- Pista: después de la contraseña, la app te manda a `/login2`. ¿La sesión **ya** está creada? ¿Qué pasa si vas directo a `/my-account`?

### 3.3 XSS reflejado · *Apprentice*
https://portswigger.net/web-security/cross-site-scripting/reflected/lab-html-context-nothing-encoded
- Objetivo: ejecutar `alert()` desde el buscador.

### 3.4 XSS almacenado · *Apprentice*
https://portswigger.net/web-security/cross-site-scripting/stored/lab-html-context-nothing-encoded
- Objetivo: `alert()` que se ejecute cuando **otro** usuario vea el post (comentario).
- Diferencia clave con 3.3: aquí el payload **queda guardado** y afecta a todos.

---

## ☕ Pausa (10 min)

---

## Lab 4 · APIs, GraphQL y Web Services (35 min)

### 4.1 Explotar un endpoint usando la documentación · *Apprentice* — API5 BFLA · API9 · ⭐ guiado
https://portswigger.net/web-security/api-testing/lab-exploiting-api-endpoint-using-documentation
1. Login `wiener:peter` → cambia tu email. En HTTP history aparece `PATCH /api/user/wiener`.
2. En Repeater, recorta la ruta: `/api/user` → `/api` … ¿qué devuelve `/api`?
3. Encontrarás **documentación interactiva** de la API. Léela: ¿qué verbos existen sobre `/user/{username}`?
4. Ejecuta `DELETE /api/user/carlos` → **Solved**.

> Lección: la documentación expuesta (Swagger/OpenAPI) es el mapa. Siempre prueba `/api`, `/api/docs`, `/swagger`, `/openapi.json`, `/v1`, `/v2`.

### 4.2 Encontrar y explotar un endpoint no usado · *Practitioner* — API9 · API6
https://portswigger.net/web-security/api-testing/lab-exploiting-unused-api-endpoint
- Objetivo: comprar la *Lightweight "l33t" Leather Jacket* con tu crédito (insuficiente).
- Pista: al ver un producto, el JS llama a `/api/products/1/price`. En Repeater cambia el **método** (`OPTIONS` te dice cuáles acepta). Fíjate en los mensajes de error: te dicen qué `Content-Type` y qué campo esperan.

### 4.3 Mass assignment · *Practitioner* — API3 BOPLA
https://portswigger.net/web-security/api-testing/lab-exploiting-mass-assignment-vulnerability
- Objetivo: comprar la chaqueta.
- Pista: compara la respuesta de `GET /api/checkout` con el cuerpo de `POST /api/checkout`. ¿Hay un campo que el servidor devuelve pero tú no envías? Envíalo tú.

### 4.4 GraphQL: posts privados · *Apprentice* — API1 · API9
https://portswigger.net/web-security/graphql/lab-graphql-reading-private-posts
- Objetivo: encontrar el post oculto y enviar su contraseña.
- Pista: mira los `id` de los posts que carga el blog (`POST /graphql/v1`). ¿Falta alguno? En Repeater usa la pestaña **GraphQL** → clic derecho → **GraphQL → Set introspection query** para ver todos los campos del esquema.

### 4.5 XXE: leer archivos (web service XML) · *Apprentice* — A02
https://portswigger.net/web-security/xxe/lab-exploiting-xxe-to-retrieve-files
- Objetivo: leer `/etc/passwd`.
- Pista: **Check stock** envía **XML**. Declara una entidad externa en un `DOCTYPE` y referénciala dentro de `productId`.

```xml
<!DOCTYPE foo [ <!ENTITY xxe SYSTEM "file:///etc/passwd"> ]>
```

> Esto es lo mismo que atacar un web service SOAP: el cuerpo es XML y el parser procesa entidades.

### 4.6 JWT: firma no verificada · *Apprentice* — API2 · A07
https://portswigger.net/web-security/jwt/lab-jwt-authentication-bypass-via-unverified-signature
- Objetivo: entrar a `/admin` y borrar a `carlos`.
- Pista: con **JWT Editor** (pestaña *JSON Web Token* en Repeater) cambia el claim `sub`. ¿El servidor comprueba la firma?

---

## Lab 5 · Análisis estático de una app Android con MobSF (30 min)

**App objetivo:** **InsecureBankv2** (app bancaria vulnerable a propósito, para entrenamiento).

### 5.1 Descargar la APK

```bash
mkdir -p ~/clase06/apk && cd ~/clase06/apk
# InsecureBankv2: APK en la raíz del repo
wget -O InsecureBankv2.apk https://github.com/dineshshetty/Android-InsecureBankv2/raw/master/InsecureBankv2.apk
sha256sum InsecureBankv2.apk          # anótalo en la bitácora (integridad de la evidencia)
unzip -l InsecureBankv2.apk | head -20 # un APK es un ZIP
```

### 5.2 Levantar MobSF

**Opción A (recomendada, una sola línea):** MobSF se distribuye oficialmente como imagen.
```bash
sudo docker run -it --rm -p 8000:8000 opensecurity/mobile-security-framework-mobsf:latest
# Abrir http://127.0.0.1:8000   ·  usuario/clave por defecto: mobsf / mobsf
```
> Es la herramienta, no un laboratorio. Si en tu Kali no hay Docker: `sudo apt install -y docker.io && sudo systemctl start docker`.

**Opción B (sin Docker, CLI):** mismas reglas de código que MobSF.
```bash
sudo apt install -y jadx apktool pipx
pipx install mobsfscan && pipx install apkleaks
jadx -d ~/clase06/insecurebank-src ~/clase06/apk/InsecureBankv2.apk   # decompila a Java
mobsfscan ~/clase06/insecurebank-src                                   # reglas de MobSF
apkleaks -f ~/clase06/apk/InsecureBankv2.apk                           # secretos y URLs
```

### 5.3 Subir la APK y leer el reporte (Opción A)

1. Arrastra `InsecureBankv2.apk` a MobSF → espera el análisis (1–3 min).
2. Recorre en este orden y anota **6 hallazgos mínimo** en la tabla de la bitácora:

| Sección de MobSF | Qué buscar | OWASP Mobile |
|---|---|---|
| **Manifest Analysis** | `android:debuggable`, `android:allowBackup`, actividades/receivers/providers **exportados** | M8 |
| **Permissions** | Permisos *dangerous* que una app bancaria no necesita | M6 |
| **Code Analysis** | Cifrado débil, IV fijo, logs con datos sensibles, SQL crudo | M10 · M9 · M4 |
| **Hardcoded Secrets / Strings** | Llaves, contraseñas, usuarios "de desarrollo" | M1 · M3 |
| **Network Security / URLs** | Tráfico HTTP en claro, IPs/dominios del backend | M5 |
| **Certificate** | Firma con certificado de debug / esquema v1 | M7 |

3. **Confirma** al menos 2 hallazgos abriendo el código fuente (botón *View* en MobSF o `jadx-gui`):

```bash
# Ejemplos de confirmación por línea de comandos (Opción B o desde la carpeta de jadx)
grep -rn "exported" ~/clase06/insecurebank-src/resources/AndroidManifest.xml
grep -rni "key\|secret\|password" ~/clase06/insecurebank-src/sources/com/android/insecurebankv2/ | head
grep -rn "Log\.d\|Log\.e" ~/clase06/insecurebank-src/sources/com/android/insecurebankv2/ | head
```

4. Exporta el **PDF** del reporte (botón *PDF Report*) y guárdalo como evidencia.

**Preguntas para la bitácora:**
- ¿Cuál es la llave de cifrado y en qué clase está? ¿Qué consecuencia tiene?
- ¿Qué actividad exportada permitiría saltarse el login? ¿Con qué comando `adb` la abrirías? (solo responder, no ejecutar)
- ¿A qué servidor/puerto se conecta la app? → ese backend se atacaría con Burp (Lab 4).

> **Puente con la web:** MobSF te da la URL del backend; la app es solo un cliente de una API.

---

## Lab 6 · Ronda OWASP — completar el Top 10:2025 (15 min, elige 3)

| Lab | Nivel | OWASP 2025 | Pista |
|---|---|---|---|
| 6.1 [Information disclosure in error messages](https://portswigger.net/web-security/information-disclosure/exploiting/lab-infoleak-in-error-messages) | Apprentice | **A10** + **A03** | Manda un `productId` que no sea número. El error te dice qué framework y versión usa (componente vulnerable). |
| 6.2 [Information disclosure on debug page](https://portswigger.net/web-security/information-disclosure/exploiting/lab-infoleak-on-debug-page) | Apprentice | **A02** | Lee los **comentarios HTML** de la página principal (Target → Site map ayuda). |
| 6.3 [Excessive trust in client-side controls](https://portswigger.net/web-security/logic-flaws/examples/lab-logic-flaws-excessive-trust-in-client-side-controls) | Apprentice | **A06** | ¿Quién manda el **precio** cuando agregas al carrito? |
| 6.4 [Modifying serialized objects](https://portswigger.net/web-security/deserialization/exploiting/lab-deserialization-modifying-serialized-objects) | Apprentice | **A08** | La cookie es Base64 de un objeto PHP serializado. Usa el **Inspector** para editarla. |
| 6.5 [Remote code execution via web shell upload](https://portswigger.net/web-security/file-upload/lab-file-upload-remote-code-execution-via-web-shell-upload) | Apprentice | **A05/A01** | Sube un `.php` como avatar que lea `/home/carlos/secret`. |

**A09 (registro y alertas)** no tiene lab: responde en la bitácora → de todo lo que hiciste hoy, ¿qué **3 eventos** debería haber detectado un SOC y con qué regla?

---

## 🏆 Retos pro (para los que terminan)

| Reto | Nivel | OWASP |
|---|---|---|
| [JWT bypass via flawed signature verification](https://portswigger.net/web-security/jwt/lab-jwt-authentication-bypass-via-flawed-signature-verification) (`alg: none`) | Apprentice | API2 · A07 |
| [JWT bypass via weak signing key](https://portswigger.net/web-security/jwt/lab-jwt-authentication-bypass-via-weak-signing-key) (hashcat `-m 16500`) | Practitioner | A04 |
| [Exploiting XXE to perform SSRF attacks](https://portswigger.net/web-security/xxe/lab-exploiting-xxe-to-perform-ssrf) (metadata EC2 `169.254.169.254`) | Apprentice | A02 · API7 |
| [Exploiting NoSQL operator injection to bypass authentication](https://portswigger.net/web-security/nosql-injection/lab-nosql-injection-bypass-authentication) | Apprentice | A05 |
| [Server-side parameter pollution in a query string](https://portswigger.net/web-security/api-testing/server-side-parameter-pollution/lab-exploiting-server-side-parameter-pollution-in-query-string) | Practitioner | API10 |
| [User ID controlled by request parameter, with unpredictable user IDs](https://portswigger.net/web-security/access-control/lab-user-id-controlled-by-request-parameter-with-unpredictable-user-ids) | Apprentice | API1 |
| [DOM XSS in document.write sink](https://portswigger.net/web-security/cross-site-scripting/dom-based/lab-document-write-sink) | Apprentice | A05 |
| [CSRF vulnerability with no defenses](https://portswigger.net/web-security/csrf/lab-no-defenses) (usa el *exploit server*) | Apprentice | A01 |
| [Exploiting LLM APIs with excessive agency](https://portswigger.net/web-security/llm-attacks/lab-exploiting-llm-apis-with-excessive-agency) | Apprentice | OWASP LLM Top 10 |
| MobSF sobre **AndroGoat** (https://github.com/satishpatnayak/AndroGoat/releases/latest) y comparar puntajes | — | Mobile |

---

## Entregable

1. `bitacora-clase06.md` completa (hora + petición + captura por lab).
2. Captura de tu perfil de PortSwigger mostrando los labs resueltos.
3. PDF del reporte de MobSF + tabla de 6 hallazgos mapeados a OWASP Mobile 2024.
4. Respuesta A09 (3 eventos y regla de detección).
