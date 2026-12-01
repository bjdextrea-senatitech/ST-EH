# Clase 06 · Ataques a Web, APIs, Web Services y Móvil

Módulo 05 · Ethical Hacking y Seguridad Ofensiva · Diplomado de Gestión de la Ciberseguridad · TECH SENATI

**Esta clase no usa Docker para los objetivos:** se trabaja con **labs reales de PortSwigger Web Security Academy** (gratis, con cuenta) y análisis estático de una APK vulnerable con **MobSF**.

## Contenido

| Archivo | Para qué |
|---|---|
| `Clase06_Web_APIs_Movil.pptx` | Teoría breve para proyectar (15 láminas) |
| `teoria-clase06.md` | Teoría completa: HTTP, Burp Community, OWASP Top 10:2025, API Top 10:2023, Mobile Top 10:2024, MobSF |
| `laboratorio-clase06.md` | Guía de 180 min: 18 labs base + ronda OWASP + retos pro + MobSF |
| `chuleta-burp-owasp.md` | Atajos de Burp, payloads, checklist de APIs, comandos Android |
| `scripts/00-verificar-entorno.sh` | Verificador de entorno (único script) |
| `plantillas/bitacora-clase06.md` | Bitácora de evidencias (se evalúa esto) |

## Requisitos
- Kali 2026 con **Burp Suite Community** (`sudo apt install -y burpsuite`).
- Cuenta gratis en https://portswigger.net/users/register
- Para MobSF: Docker en Kali (**opción A**, la herramienta) o `jadx` + `mobsfscan` (**opción B**, sin Docker).
- Antes de clase: `sudo docker pull opensecurity/mobile-security-framework-mobsf:latest` (~1 GB).

## Inicio rápido
```bash
bash scripts/00-verificar-entorno.sh
burpsuite &
```

## Evaluación
Se evalúa la **bitácora** (hora + petición + captura "Solved"), la captura del perfil de PortSwigger y el reporte de MobSF con 6 hallazgos mapeados a OWASP Mobile 2024.

> Ética: solo se ataca lo autorizado (labs de PortSwigger, APKs de entrenamiento). Ley 30096 de Delitos Informáticos.
