# Plan 003 — Nombre, arranque y estética

Spec: `spec.md` (aprobada). Cumple `docs/constitution.md` y la estructura de `AGENTS.md`.
El motor (`MotorDePautas`) no cambia: todo es interfaz y configuración de la app.
Orden: **C1 → C3 → C4 → C2**, cada uno instalado en el iPhone y aceptado antes del siguiente.

## 1. Archivos y responsabilidades

### C1 — Nombre (RF-1–3, RNF-4)
| Archivo | Cambio |
|---|---|
| `TomaAlDia/InfoPlist.xcstrings` (nuevo) | Catálogo de Info.plist: `CFBundleDisplayName` = "Toma al Día" y `NSAlarmKitUsageDescription` = "Toma al Día usa alarmas…". |
| `project.yml` | `INFOPLIST_KEY_CFBundleDisplayName: "Toma al Día"` como valor base y el texto del permiso actualizado. `PRODUCT_BUNDLE_IDENTIFIER` no cambia (RF-3). |
| `TomaAlDia/Localizable.xcstrings` | `app.titulo`, `recordatorio.titulo`, `recordatorio.cuerpo` y `vacio.descripcion` dicen "Toma al Día". |
| `scripts/comprobar-textos.swift` | Además comprueba que `InfoPlist.xcstrings` tiene las dos claves y que ningún valor de los catálogos ni de `project.yml` visible contiene "TomaAlDia". |

### C3 — Cabecera (RF-4–7, RNF-2)
| Archivo | Cambio |
|---|---|
| `scripts/generar-icono.sh` | Además genera `Logo.imageset` a partir del SVG con las esquinas redondeadas (fondo transparente fuera de la forma), en @2x y @3x. |
| `TomaAlDia/Vistas/Cabecera.swift` (nuevo) | `HStack` con el logo (44 × 44 pt, `Estilo.ladoBotonCabecera`), el nombre ("app.titulo", `minimumScaleFactor` y hasta 2 líneas) y el menú "+" (44 × 44 pt con `glassEffect(.regular.interactive(), in: .circle)`). Alineación `.center`. |
| `TomaAlDia/Vistas/VistaPrincipal.swift` | Sustituye el título grande y la barra de herramientas por `.safeAreaBar(edge: .top) { Cabecera(...) }` y oculta la barra de navegación. La lista pasa por debajo con el efecto de borde de iOS 26 (RF-6). |

### C4 — Estética (RF-8–11, RNF-1, RNF-5)
| Archivo | Cambio |
|---|---|
| `TomaAlDia/Estilo/Paleta.swift` (nuevo) | Fuente única de los colores: para cada token (`fondo`, `tarjeta`, `texto`, `textoSecundario`, `principal`, `alarma`) un par de valores RGB claro/oscuro y un `Color` dinámico. |
| `TomaAlDia/Estilo/Contraste.swift` (nuevo) | Función pura `relacionDeContraste(_:_:)` según WCAG 2.x (luminancia relativa). |
| `TomaAlDia/Assets.xcassets/Fondo.colorset` (nuevo) | El color de fondo claro/oscuro para la pantalla de arranque (C2). Un test comprueba que coincide con `Paleta.fondo`. |
| `TomaAlDia/Vistas/*.swift` | `.tint(Paleta.principal)` en la raíz; `scrollContentBackground(.hidden)` + `Paleta.fondo`; `listRowBackground(Paleta.tarjeta)`; los textos secundarios usan `Paleta.textoSecundario`; el icono de notificación usa `Paleta.principal` y el de alarma, `Paleta.alarma`. Los botones destructivos no cambian. |
| `TomaAlDiaTests/EstiloTests.swift` (nuevo) | Contraste de cada pareja en claro y en oscuro (RNF-1), y que `Fondo.colorset` coincide con la paleta. |

Valores iniciales (se ajustan si el test o el autor lo piden):

| Token | Claro | Oscuro |
|---|---|---|
| fondo | `#F1F8F6` | `#0A1311` |
| tarjeta | `#FFFFFF` | `#14201D` |
| texto | `#10201D` | `#E8F2EF` |
| textoSecundario | `#4A5E59` | `#A3B8B3` |
| principal | `#0F766E` | `#2DD4BF` |
| alarma | `#C2410C` | `#FB923C` |

Parejas comprobadas: texto, textoSecundario y principal sobre fondo y tarjeta (≥ 4,5:1); alarma
sobre fondo y tarjeta (≥ 3:1, icono); blanco sobre principal en claro (texto de botones, ≥ 4,5:1).

### C2 — Arranque (RF-12–17)
| Archivo | Cambio |
|---|---|
| `scripts/generar-icono.sh` | Además genera `LogoArranque.imageset`: el mismo logo redondeado a 160 pt (≈ 40 % del ancho de un iPhone 17), en @2x y @3x. |
| `project.yml` | `UILaunchScreen`: `UIImageName = LogoArranque`, `UIColorName = Fondo` (o sin color si C4 se rechaza), `UIImageRespectsSafeAreaInsets = false`. |
| `TomaAlDia/Vistas/Arranque.swift` (nuevo) | `enum Arranque` con las duraciones (`espera = 0,25 s`, `desplazamiento = 0,5 s`, `fundidoContenido = 0,25 s`, `fundidoReducido = 0,4 s`) y el estado de proceso `yaMostrado`/`terminado`. Capa superpuesta con **un único logo** de 160 pt centrado que se desplaza y encoge hasta el marco medido del logo de la cabecera (`onGeometryChange`). |
| `TomaAlDia/Vistas/VistaPrincipal.swift` | La primera vez que aparece en el proceso (arranque en frío) muestra la superposición, bloquea los toques y lanza la animación (o el fundido si `accessibilityReduceMotion`). Si la app pasa a segundo plano a mitad, salta al estado final (RF-16). |
| `TomaAlDia/Sistema/EntornoApp.swift` | `alActivarse()` replanifica siempre; los permisos los pide la propia vista al terminar la animación en el arranque en frío, y `alActivarse()` en los demás casos (RF-17). |
| `TomaAlDiaTests/ArranqueTests.swift` (nuevo) | Duración total ≤ 1 s y fundido reducido ≤ 0,5 s. |

## 2. Algoritmos
```
relacionDeContraste(a, b):
  L(c) = 0,2126·R + 0,7152·G + 0,0722·B, con cada canal linealizado:
         c ≤ 0,04045 ? c/12,92 : ((c+0,055)/1,055)^2,4
  devolver (max(La, Lb) + 0,05) / (min(La, Lb) + 0,05)

Arranque (VistaPrincipal.onAppear, solo si !Arranque.yaMostrado):
  Arranque.yaMostrado = true; mostrandoArranque = true; contenidoVisible = false
  si reducirMovimiento:
      withAnimation(.easeOut(0,4)) { mostrandoArranque = false; contenidoVisible = true }
  si no:
      withAnimation(.smooth(0,7)) { logoEnCabecera = true }          // matchedGeometryEffect
      tras 0,7 s: withAnimation(.easeIn(0,3)) { contenidoVisible = true; mostrandoArranque = false }
  al terminar: entorno.pedirPermisosTrasArranque()
  si scenePhase pasa a .background durante la animación: estado final sin animar
```

## 3. Interfaz
- **Cabecera:** `[logo 44 pt] Toma al Día ··· (+)`, fija arriba, con el efecto de borde de iOS 26 al desplazar.
- **Colores:** el fondo es menta suave en claro y negro verdoso en oscuro. Las tarjetas son blancas en claro y gris verdoso en oscuro. El acento es verde azulado, y las alarmas, naranja.
- **Arranque:** la pantalla de iOS (logo de 160 pt sobre `Fondo`) se continúa con la misma imagen en la app, que se anima hasta la cabecera.

## 4. Cambios en los datos
Ninguno. El identificador de la app no cambia, así que se conservan los datos (RF-3).

## 5. Decisiones
| Decisión | Alternativa descartada | Motivo |
|---|---|---|
| Cabecera propia con `safeAreaBar` | `ToolbarItem` en la barra de navegación | La animación necesita medir el hueco del logo de la cabecera en la misma jerarquía de SwiftUI. Además controlamos la alineación de ±1 pt (RF-5). `safeAreaBar` mantiene el efecto de borde de iOS 26 (RF-6). |
| Un único logo que se desplaza hasta el marco medido de la cabecera, tras una pausa explícita | `matchedGeometryEffect` entre dos logos | Con `matchedGeometryEffect` y transiciones de opacidad se veían dos logos fundiéndose; además, al aparecer la vista el marco de la cabecera aún no existe (medido: 0 → 174 → 122 → 68 pt), así que el desplazamiento se esperaba a tenerlo. |
| Pantalla de arranque con `UILaunchScreen` en Info.plist | Storyboard | Más simple, sin archivos de Interface Builder, y admite imagen y color con variante oscura. |
| Colores en código (`Paleta`), más `Fondo.colorset` solo para el arranque | Todos los colores en el catálogo de recursos | El test de contraste necesita los valores numéricos; un test comprueba que `Fondo.colorset` coincide. |
| Logo redondeado generado desde el SVG (esquinas transparentes) | Recortarlo en SwiftUI | La pantalla de arranque no puede recortar: la imagen tiene que venir ya redondeada, y así la cabecera usa la misma. |
| Arranque en frío = primera aparición de la vista en el proceso | Guardar una marca en disco | Es exactamente la definición de la spec, y no deja estado que limpiar. |

## 6. Verificación
- **Tests automáticos:** `EstiloTests` (contraste y coincidencia de Fondo), `ArranqueTests` (duraciones) y `comprobar-textos.swift` ampliado (nombre).
- **Por cada cambio:** `./scripts/verificar.sh` en verde, capturas del simulador en claro y en oscuro, instalación en el iPhone del autor sin perder datos, y parar hasta que lo acepte o lo rechace. Si lo rechaza: se restauran los archivos desde `.copias/Tn/` (el autor no quiere commits por ahora) o se ajusta y se vuelve a probar.
- **Pruebas manuales:** en `tasks.md`.
