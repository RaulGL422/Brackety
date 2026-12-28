# 02 · Stack y versiones

Verificado el 2026-10-28 en fuentes oficiales o documentación vigente.

| Tecnología | Versión | Estado |
|---|---|---|
| Java | 25 (LTS) | Verificada; compatible con Spring Boot 4 |
| Spring Boot | 4.1.2 | Última 4.1.x en Maven Central (2026-10-28) |
| Maven | 3.9.16 (wrapper 3.3.4) | 3.10 rompe la importación de IntelliJ 2026.1; Maven 4 aún en RC |
| PostgreSQL | 18.x (última menor) | PG 19 exige migrar los datos: Dependabot no la propone |
| PostgreSQL embebido | zonky `embedded-postgres` 2.2.2 + binarios 18.7.0 | Solo local y tests (`08-ejecucion-local.md`) |
| Spotless | 3.10.4 + palantir-java-format 2.103.0 | Formato Java; Dart con `dart format` |
| Flutter | 3.47.8 (Dart 3.13.7) | Último parche 3.47; instalado en `C:\dev\flutter` |
| Imágenes Docker | `postgres:18.7-alpine`, `eclipse-temurin:25.0.5.1_2` (jdk/jre), `nginx:1.31.11-alpine`, `cloudflare/cloudflared:2026.12.2`, `debian:trixie-slim` (build Flutter) | Verificadas en Docker Hub (2026-10-29) |
| Acciones Docker | setup-qemu v4, setup-buildx v4, login v4, metadata v6, build-push v7 | Últimas mayores (2026-10-29) |
| Kotlin Multiplatform web | descartado | Compose para web (Wasm) sigue en beta |

## Reglas de versionado
- Antes de añadir una dependencia, comprobar su última versión estable y compatibilidad con Spring Boot 4.1 / Flutter 3.47 en su documentación oficial. No fiarse de memoria.
- Fijar versiones exactas en `pom.xml` y `pubspec.yaml`; actualizar en ramas `chore/` propias.
- Cada dependencia nueva se anota en `decisiones.md` con el motivo.

## Librerías previstas (versiones por fijar al crear los proyectos)
- Backend: spring-boot-starter-web, -data-jpa, -security, -validation, -websocket, -actuator, springdoc-openapi, Flyway, zonky embedded-postgres (test), cliente HTTP para Resend y FCM.
- Front: flutter_riverpod, go_router, dio, drift, intl, flutter_localizations, firebase_messaging, google_sign_in, sign_in_with_apple, mobile_scanner (QR), qr_flutter, pdf viewer para reglamentos.
- Sin generación de código obligatoria al inicio; evaluar OpenAPI → cliente Dart al cerrar el módulo auth.

## Plataformas objetivo
Android (Google Play, ver `pendientes.md`: 12 testers × 14 días), web moderna (Chrome, Edge, Safari/iOS como PWA), servidor Linux Debian/arm64 y Windows (Docker).
