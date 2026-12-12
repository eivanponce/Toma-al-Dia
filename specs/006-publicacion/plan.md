# Plan 006 — Publicación en la App Store

Spec: `spec.md` (aprobada). Cumple `docs/constitution.md` y `AGENTS.md`. El motor no cambia.

## 1. Archivos y responsabilidades

### La app (RF-1 a RF-4)
| Archivo | Cambio |
|---|---|
| `TomaAlDia/PrivacyInfo.xcprivacy` (nuevo) | `NSPrivacyTracking = false`, sin dominios ni datos recopilados, y `NSPrivacyAccessedAPICategoryUserDefaults` con motivo `CA92.1`. |
| `project.yml` | `ITSAppUsesNonExemptEncryption = NO`; `MARKETING_VERSION = 1.0`, `CURRENT_PROJECT_VERSION = 1`. |
| `TomaAlDia/Sistema/DatosDeEjemplo.swift`, `TomaAlDiaApp.swift`, `VistaPrincipal.swift` | Todo lo de capturas y datos de ejemplo dentro de `#if DEBUG`. |
| `scripts/comprobar-version-final.sh` (nuevo) | Compila en Release y comprueba que el binario no contiene `-datosDeEjemplo` ni los modos de captura, que el manifiesto de privacidad está en la app y que `ITSAppUsesNonExemptEncryption` es `false`. Se llama desde `verificar.sh`. |

### Capturas (RF-9)
| Archivo | Cambio |
|---|---|
| `TomaAlDia/Sistema/DatosDeEjemplo.swift` | Nombres y dosis de ejemplo traducidos a los 31 idiomas (diccionario en código, solo en DEBUG: no son textos de la app). |
| `TomaAlDia/Sistema/ModoCaptura.swift` (nuevo, DEBUG) | Argumentos `-capturaFormulario` (abre la edición de un medicamento de ejemplo) y `-capturaPropinas` (abre la hoja con una tienda de ejemplo que muestra los cuatro precios en la moneda del idioma). |
| `scripts/capturas-tienda.sh` (nuevo) | En el simulador iPhone 17 Pro Max (6,9", 1320 × 2868), hora 9:41, para cada uno de los 31 idiomas: principal oscuro, principal claro, formulario y propinas. Salida en `capturas-tienda/<idioma>/` (ignorada por git) y una rejilla de revisión. |

### Páginas web (RF-5 a RF-7)
| Archivo | Cambio |
|---|---|
| `web/index.html`, `web/privacidad.html` (nuevos) | Ayuda y privacidad en español. HTML y CSS propios, sin JavaScript, analítica ni cookies; colores del logo, claro y oscuro. |
| `web/en/index.html`, `web/en/privacidad.html` (nuevos) | Las mismas en inglés. |
| `.github/workflows/pages.yml` (nuevo) | Publica solo la carpeta `web/` en GitHub Pages con las acciones oficiales de GitHub. URL: `https://eivanponce.github.io/Toma-al-Dia/`. |

### Ficha (RF-8, RF-11, RF-12)
| Archivo | Cambio |
|---|---|
| `ficha/<locale>/` (nuevo, 31 carpetas con los códigos de App Store Connect: `es-ES`, `en-US`, `pt-BR`, `fr-FR`, `de-DE`, `it`, `ca`, `zh-Hans`, `zh-Hant`, `ja`, `ko`, `uk`, `ru`, `pl`, `cs`, `sk`, `hr`, `ro`, `nl-NL`, `sv`, `da`, `no`, `fi`, `el`, `hu`, `tr`, `hi`, `id`, `ms`, `th`, `vi`) | `nombre.txt`, `subtitulo.txt`, `descripcion.txt`, `palabras-clave.txt`, `texto-promocional.txt`. |
| `ficha/propinas.json` (nuevo) | Nombre y descripción de cada propina en los 31 idiomas, para pegar en App Store Connect. |
| `ficha/revision.md` (nuevo) | Notas para el revisor (inglés), clasificación por edad, respuestas de privacidad, categoría, copyright y URLs. |
| `scripts/comprobar-ficha.swift` (nuevo) | Límites de caracteres (RNF-1), expresiones prohibidas (RF-8), que estén los 31 idiomas y que no aparezcan "donación"/"donation". Se llama desde `verificar.sh`. |

### Guía (RF-13)
| Archivo | Cambio |
|---|---|
| `docs/publicar-en-app-store.md` (nuevo) | Guía en español con casillas, en el orden de RF-14: contrato, banco e impuestos → páginas → productos → ficha y capturas → compilación y subida → TestFlight → envío a revisión → publicar. Incluye la nota de actualizaciones y la de las vacaciones de Apple. |

### Subida (RF-14 a RF-16)
| Archivo | Cambio |
|---|---|
| `scripts/subir-version.sh` (nuevo) | `xcodebuild archive` + `-exportArchive` con `ExportOptions.plist` (`method = app-store-connect`, `destination = upload`) y `-allowProvisioningUpdates` (usa la cuenta de Xcode). Si falla, la guía explica cómo hacerlo con Xcode → Product → Archive → Distribute App. |

## 2. Decisión pendiente para el autor: subir la ficha a mano o con la API
Pegar a mano 31 idiomas × 5 textos y subir 124 capturas en la web de App Store Connect es mucho trabajo (unas horas).
Alternativa: un script (`scripts/subir-ficha.swift`, solo herramientas de Apple: Swift, CryptoKit y URLSession) que lo
sube todo con la **API de App Store Connect**. Requiere que el autor cree una clave de API en App Store Connect y la
guarde **fuera del repositorio** (`~/.appstoreconnect/`). Es la tarea T8; si el autor prefiere hacerlo a mano, se omite.

## 3. Interfaz
Sin cambios para el usuario. Solo los modos de captura de la versión de desarrollo.

## 4. Cambios en los datos
Ninguno.

## 5. Decisiones
| Decisión | Alternativa descartada | Motivo |
|---|---|---|
| Datos de ejemplo traducidos en un diccionario solo de DEBUG | Claves en el catálogo | No son textos de la app y no deben ir en la versión final. |
| Tienda de ejemplo para la captura de propinas | StoreKit real | Desde la terminal StoreKit no usa el `.storekit` (spec 005): la captura saldría con el mensaje de error. |
| Páginas en `web/` publicadas con GitHub Actions | Carpeta `docs/` o la raíz | `docs/` es documentación interna del proyecto y la raíz publicaría el README. |
| Textos de la ficha en archivos del repositorio | Escribirlos directamente en App Store Connect | Se revisan, se comprueban con un script y sirven para la API o para copiar y pegar. |
| Subida con `xcodebuild` | Solo Xcode | Repetible; Xcode queda como alternativa en la guía. |

## 6. Verificación
- `verificar.sh` en verde con `comprobar-version-final.sh` y `comprobar-ficha.swift` nuevos.
- Rejilla de las 124 capturas revisada.
- Páginas publicadas y abiertas en el navegador (es y en).
- Casillas de la guía marcadas por el autor: TestFlight probado en su iPhone y app enviada a revisión.
