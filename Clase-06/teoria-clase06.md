# Clase 06 · Teoría — Web, APIs, Web Services y Móvil

> Módulo 05 · Ethical Hacking y Seguridad Ofensiva · TECH SENATI
> Herramientas: **Burp Suite Community**, navegador de Burp, **PortSwigger Web Security Academy** (labs reales, sin Docker), **MobSF** (análisis estático Android).
> Teoría breve: una idea por línea. Lo que importa es el laboratorio.

---

## 1. Cómo se ve un ataque web (en 6 líneas)

- Toda aplicación web, API o web service es **texto que viaja por HTTP**: petición → respuesta.
- El navegador es solo **un cliente más**: todo lo que valida el JavaScript se puede saltar.
- El pentester se pone **en medio** (proxy) para leer, frenar, modificar y repetir peticiones.
- **Entrada** = cualquier cosa que el usuario controle: URL, parámetros, cookies, cabeceras, cuerpo JSON/XML, archivos.
- Una vulnerabilidad aparece cuando el servidor **confía** en esa entrada sin validarla o sin verificar permisos.
- Metodología de siempre: **mapear → identificar entradas → probar → explotar → evidenciar → reportar**.

### Anatomía de una petición

```http
POST /api/checkout HTTP/2
Host: 0a1b...web-security-academy.net
Cookie: session=7Gk2...
Content-Type: application/json

{"chosen_products":[{"product_id":"1","quantity":1}]}
```

| Parte | Qué buscar |
|---|---|
| Método | GET/POST/PUT/PATCH/DELETE/OPTIONS → ¿el servidor acepta otros métodos? |
| Ruta | `/admin`, `/api/v1/`, `/swagger`, `/graphql`, IDs numéricos o GUID |
| Cabeceras | `Cookie`, `Authorization: Bearer <JWT>`, `Content-Type`, `X-Forwarded-For` |
| Cuerpo | Form, JSON, XML (¿XXE?), multipart (subida de archivos) |
| Respuesta | Código (200/302/401/403/500), longitud, mensajes de error, cabeceras de seguridad |

---

## 2. Web vs API vs Web Service

| | Aplicación web | API REST | GraphQL | Web Service SOAP |
|---|---|---|---|---|
| Formato | HTML | JSON | JSON (consulta en un solo endpoint) | XML con sobre `<soap:Envelope>` |
| Contrato | — | OpenAPI/Swagger (`/swagger`, `/openapi.json`, `/api/docs`) | Introspección (`__schema`) | WSDL (`?wsdl`) |
| Auth típica | Cookie de sesión | Bearer JWT / API key | Bearer JWT | WS-Security, Basic |
| Ataques estrella | XSS, CSRF, SQLi | BOLA, BFLA, mass assignment | Introspección, IDOR por argumentos, batching | **XXE**, inyección en parámetros XML |

- **Web service** = máquina hablando con máquina. SOAP es XML estricto; REST es más libre.
- Si ves `Content-Type: application/xml` o `text/xml`, piensa en **XXE**.
- Si encuentras documentación expuesta (Swagger, WSDL, introspección GraphQL) tienes **el mapa completo** del objetivo.
- Las apps móviles casi siempre son **un cliente de una API**: la API es el verdadero objetivo.

---

## 3. Burp Suite Community — lo que hay y lo que no

| Herramienta | Para qué | En Community |
|---|---|---|
| **Proxy** (Intercept + HTTP history) | Ver y frenar el tráfico | ✅ |
| **Navegador de Burp** | Chromium ya configurado con el proxy y el certificado | ✅ |
| **Repeater** (`Ctrl+R`) | Reenviar una petición modificándola a mano | ✅ (la herramienta más usada) |
| **Intruder** (`Ctrl+I`) | Fuerza bruta / fuzzing de parámetros | ⚠️ con limitación de velocidad (sirve para listas cortas) |
| **Decoder** | Base64, URL, HTML, hex | ✅ |
| **Comparer** | Diferencias entre dos respuestas | ✅ |
| **Sequencer** | Aleatoriedad de tokens | ✅ |
| **Target → Site map** | Mapa de lo descubierto | ✅ |
| **Inspector** (panel derecho) | Decodificar/editar parámetros, cookies, JWT al vuelo | ✅ |
| **Extensiones (BApp Store)** | JWT Editor, InQL, Param Miner, Logger++, Autorize | ✅ (casi todas) |
| **Scanner activo / Collaborator** | Escaneo automático, pruebas fuera de banda | ❌ solo Professional |

- Flujo de trabajo: **navegar con el navegador de Burp → HTTP history → clic derecho → Send to Repeater → modificar → Send**.
- Intercept **apagado** por defecto; se enciende solo cuando quieres frenar una petición concreta.
- Para tráfico de otras herramientas (curl, sqlmap, una app Android): proxy `127.0.0.1:8080` y el certificado CA de `http://burp`.

---

## 4. OWASP Top 10:2025 — Aplicaciones web

> Lista oficial 2025 (8.ª edición). Cambios frente a 2021: **SSRF se fusiona en A01**, entran **A03 Cadena de suministro** y **A10 Manejo de condiciones excepcionales**.

| # | Categoría | Qué es (una línea) | Ejemplo típico | Lab PortSwigger de la clase |
|---|---|---|---|---|
| **A01** | Pérdida de control de acceso | El servidor no verifica si **ese** usuario puede hacer **eso** | IDOR, `/admin` sin protección, rol en una cookie, **SSRF** | Unprotected admin · Role por parámetro · IDOR · Basic SSRF |
| **A02** | Configuración de seguridad incorrecta | Valores por defecto, debug activo, parser XML con entidades externas | `phpinfo()` expuesto, **XXE**, CORS abierto | Debug page · XXE |
| **A03** | Fallas en la cadena de suministro de software | Dependencias vulnerables o comprometidas, build/CI inseguro | Struts 2 viejo, paquete npm troyanizado | Info disclosure en errores (versión de framework vulnerable) |
| **A04** | Fallas criptográficas | Cifrado débil, secretos débiles, datos sensibles en claro | JWT firmado con `secret1`, HTTP sin TLS | JWT weak signing key (pro) |
| **A05** | Inyección | Datos del usuario interpretados como código | **SQLi, NoSQLi, OS command, XSS**, LDAP, SSTI | SQLi ×2 · OS command · XSS ×3 · NoSQLi (pro) |
| **A06** | Diseño inseguro | El fallo está en la lógica, no en el código | Confiar en el precio que manda el cliente | Excessive trust in client-side controls |
| **A07** | Fallas de autenticación | Enumeración, fuerza bruta, MFA saltable, sesión mal gestionada | Mensajes distintos para usuario/clave | Username enumeration · 2FA bypass · JWT unverified |
| **A08** | Fallas de integridad de software o datos | Se confía en datos/objetos sin verificar su integridad | Deserialización insegura, actualizaciones sin firma | Modifying serialized objects |
| **A09** | Fallas de registro y alertas de seguridad | No se registra, no se alerta, no se responde | 100 intentos de login sin alerta | Ejercicio de bitácora (¿qué vio el SOC?) |
| **A10** | Manejo inadecuado de condiciones excepcionales | Errores mal manejados: fuga de info, *fail-open*, estados raros | Stack trace con versiones, lógica que "abre" ante un error | Info disclosure en errores |

**Para recordar:** A01 sigue siendo #1. Casi toda la clase gira en torno a A01, A05 y A07.

---

## 5. OWASP API Security Top 10:2023

| # | Riesgo | Idea | Cómo se prueba con Burp | Lab |
|---|---|---|---|---|
| **API1** | BOLA (Broken Object Level Authorization) | Cambiar el ID del objeto y ver datos ajenos | Repeater: `/api/users/123` → `124` | IDOR / User ID con GUID |
| **API2** | Autenticación rota | Tokens débiles, JWT sin verificar, sin rate-limit en login | JWT Editor, Intruder | JWT unverified signature |
| **API3** | BOPLA (autorización a nivel de propiedad) | Exposición excesiva de datos + **mass assignment** | Añadir campos ocultos al JSON | Mass assignment |
| **API4** | Consumo de recursos sin restricción | Sin límites de tamaño, paginación o tasa | `?limit=100000`, Intruder | Teoría |
| **API5** | BFLA (autorización a nivel de función) | Usuario normal llama a funciones de admin | Cambiar `GET` por `DELETE`/`PATCH` | API endpoint using documentation |
| **API6** | Acceso sin restricción a flujos sensibles de negocio | Automatizar compras, reservas, cupones | Repetir el flujo sin límites | Unused API endpoint (precio) |
| **API7** | SSRF | La API pide una URL que controla el atacante | Cambiar `stockApi=` / `url=` | Basic SSRF · XXE→SSRF |
| **API8** | Configuración de seguridad incorrecta | CORS, verbos, errores verbosos, TLS | Ver cabeceras y errores | Info disclosure |
| **API9** | Gestión de inventario inadecuada | Versiones viejas (`/v1`), docs expuestas, endpoints olvidados | Probar `/api`, `/v1`, `/swagger` | API documentation · Unused endpoint |
| **API10** | Consumo inseguro de APIs | El backend confía ciegamente en otra API | **Server-side parameter pollution** | SSPP en query string (pro) |

**Truco de API:** siempre prueba `OPTIONS` sobre un endpoint; el encabezado `Allow:` te dice qué verbos acepta.

---

## 6. OWASP Mobile Top 10:2024 + MASVS

| # | Riesgo | En un APK se ve como… | ¿MobSF estático lo detecta? |
|---|---|---|---|
| **M1** | Uso inadecuado de credenciales | Contraseñas, API keys o llaves AES *hardcodeadas* | ✅ "Hardcoded secrets" / código |
| **M2** | Seguridad inadecuada de la cadena de suministro | SDK/librerías de terceros viejas o maliciosas | ✅ Librerías / trackers |
| **M3** | Autenticación/autorización insegura | Lógica de login en el cliente, backdoors de desarrollador | ⚠️ revisión de código |
| **M4** | Validación insuficiente de entrada/salida | SQLi local, WebView con JavaScript habilitado | ✅ WebView / SQL raw |
| **M5** | Comunicación insegura | HTTP en claro, `cleartextTrafficPermitted`, sin pinning, TrustManager que acepta todo | ✅ Network Security / URLs |
| **M6** | Controles de privacidad inadecuados | Datos personales en logs, permisos excesivos | ✅ Permisos peligrosos |
| **M7** | Protecciones binarias insuficientes | Sin ofuscación, sin detección de root/tampering | ✅ APKiD / ofuscación |
| **M8** | Configuración de seguridad incorrecta | `debuggable=true`, `allowBackup=true`, **componentes exportados** | ✅ Manifest analysis |
| **M9** | Almacenamiento de datos inseguro | SharedPreferences, SQLite o SD card con datos en claro | ✅ código |
| **M10** | Criptografía insuficiente | AES/ECB, IV fijo, MD5/SHA1, llave fija | ✅ Code analysis |

- **OWASP MASVS** (el estándar) agrupa los controles en: STORAGE, CRYPTO, AUTH, NETWORK, PLATFORM, CODE, RESILIENCE, PRIVACY.
- **OWASP MASTG** es la guía de pruebas: dice *cómo* probar cada control de MASVS.

---

## 7. Análisis estático de aplicaciones con MobSF

**Estático** = se analiza el APK **sin ejecutarlo**. **Dinámico** = se ejecuta en un emulador/dispositivo y se observa (Frida, proxy, logs).

### Qué es un APK (por dentro)

```
app.apk  (es un ZIP)
├── AndroidManifest.xml   → permisos, componentes, exported, debuggable, allowBackup
├── classes.dex           → código compilado (Dalvik) → jadx lo devuelve a Java
├── res/ · assets/        → recursos, a veces configs, llaves, URLs
├── lib/                  → librerías nativas .so
└── META-INF/             → firma (certificado del desarrollador)
```

### Qué hace MobSF con el APK

1. Lo descomprime y decompila (jadx/apktool) → código Java + Manifest legible.
2. **Manifest analysis**: permisos peligrosos, componentes exportados, `debuggable`, `allowBackup`, `usesCleartextTraffic`, minSdk.
3. **Code analysis**: reglas tipo semgrep → crypto débil, logs con datos, SQL crudo, WebView inseguro, secretos.
4. **Certificate analysis**: firma v1/v2/v3, certificado de debug, algoritmos débiles.
5. **Network security**: `network_security_config.xml`, dominios en claro.
6. **Secretos, URLs, correos, trackers, librerías** + puntaje de seguridad y mapeo a **OWASP MASVS / Mobile Top 10 / CWE**.
7. Genera reporte PDF y expone una **API REST** (para CI/CD).

### Cómo leer un reporte de MobSF sin ahogarse

1. **Security Score** y resumen → solo orienta, no es el hallazgo.
2. **Manifest Analysis** (severidad *high*) → lo más rápido de explotar.
3. **Code Analysis** → abrir cada archivo señalado y confirmar (hay falsos positivos).
4. **Hardcoded Secrets / Strings** → llaves, contraseñas, URLs internas.
5. **Domain/URL** → descubre el **backend (API)** → vuelve a Burp: la API se ataca con lo de la sección 5.

> Un hallazgo de MobSF **no es un hallazgo** hasta que lo confirmas en el código o lo explotas.

**Alternativa sin Docker:** `jadx` (decompilar) + `mobsfscan` (las mismas reglas de código de MobSF, en CLI) + `apkleaks` (secretos).

---

## 8. Otros OWASP que conviene conocer

- **OWASP Top 10 para aplicaciones LLM (2025)**: prompt injection, agencia excesiva, fuga de información sensible… PortSwigger tiene labs (reto pro de la clase).
- **OWASP ASVS**: estándar de verificación para aplicaciones web (el "qué debe cumplir" detrás del Top 10).
- **OWASP WSTG**: guía de pruebas web, la metodología paso a paso (equivalente de MASTG para web).
- **OWASP ZAP** (hoy *ZAP by Checkmarx*): alternativa libre a Burp con escáner activo incluido.

---

## 9. Reglas del laboratorio (ética y alcance)

- Los labs de PortSwigger son **tuyos, temporales y autorizados**: cada uno es una instancia propia en `*.web-security-academy.net`.
- **Nunca** apuntes Burp, Intruder o sqlmap a un sitio real que no te pertenezca (Ley 30096, Delitos Informáticos).
- Las APK de práctica (InsecureBankv2, AndroGoat) son **intencionalmente vulnerables** y públicas para entrenamiento.
- Evidencia válida = **bitácora con hora + petición de Burp + captura del banner "Solved"**.
