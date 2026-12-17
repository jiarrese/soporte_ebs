# SIRCIP – Vicentin (org 83): diseño e instalación

## Diseño (copia el modelo del padrón de Santa Fe)

| Componente | Detalle |
|---|---|
| Padrón | Archivo COMARB (7 campos) subido descomprimido a `/interface/i_aaaa/<INSTANCIA>/incoming`; se lee con UTL_FILE (directorio `XX_SIRCIP_IN`) y queda histórico en `BOLINF.XX_SIRCIP_PADRON` (PK período + CUIT) |
| Alícuotas | `BOLINF.XX_SIRCIP_ALICUOTAS`: letras A–X con vigencia |
| Cálculo | Latin Tax Engine, categoría nueva **TOPSI**. El concurrente de padrón deja una excepción por sitio de entrega en `JL_ZZ_AR_TX_EXC_CUS_ALL`, con vigencia del 1 al último día del mes. Facturación sin cambios |
| Sobretasa | Se resuelve al procesar: campo 7 en la posición de la provincia del sitio (`25 - (jur - 900)`); si vale 2 → código ST (letra + 1%) |
| Adhesión | Lookup `JLZZ_STATE_PROVINCE`: TAG = jurisdicción CM (901–924), ATTRIBUTE2 = fecha de inicio SIRCIP. Sin fecha = no adherida |
| CRC | No se guarda en la factura: la DDJJ lo busca en el padrón histórico (mes de la factura; en NC, mes de la factura original) |
| Tipo de comprobante | DFF ATTRIBUTE1 del value set `XX_AP_TIPO_DOC_VENTAS_RG3685` (código AFIP → tipo SIRCIP); si no hay mapeo, default por clase (INV 1/5, DM 2/6, CM 102/106) |
| Exclusión manual | Excepción con ATTRIBUTE2 = Y en el sitio (igual que Santa Fe): el proceso no la toca |

### Reglas por sitio de entrega (provincia adherida y fecha de inicio ≤ fin del período)

| Situación | Código de impuesto | Registro DDJJ |
|---|---|---|
| En padrón, campo 7 = 1 o 3, letra ≠ A | `SIRCIP n.nn` | 1 Percepción |
| En padrón, letra A (0%) | `SIRCIP 0.00` | 2 Informativo |
| En padrón, campo 7 = 2 | `SIRCIP ST n.nn` (letra + 1) | 5 Sobretasa |
| No está en padrón (clase ≠ C-CF/C-EX) | `SIRCIP NI 2.00` | 4 No inscripto |
| En padrón, campo 7 = 4 o 5 | sin excepción (WARN) | — |

## Instalación (TAAA1I primero)

| Paso | Script / tarea | Quién |
|---|---|---|
| 1 | `sircip_paso1_objetos.sql` – tablas, vista, directorio, grants | Pepe |
| 2 | `sircip_paso2_tags_provincias.sql` – completa TAG faltantes (con backup) | Pepe |
| 3 | `sircip_paso3_paquete.sql` – `APPS.XX_SIRCIP_PKG` | Pepe |
| 4 | `sircip_paso4_concurrentes.sql` – XXARSIRCIPPAD / XXARSIRCIPDDJJ | Pepe |
| 5 | Setup funcional (abajo) | Funcional / Nora |
| 6 | `sircip_paso6_validacion_setup.sql` | Pepe |
| 7 | Subir `SIRCIP_202610.txt` a incoming y correr el padrón en **borrador**; o bien `sircip_paso5_carga_padron_202610.sql` + concurrente sin archivo | Pepe |

## Setup funcional (por formularios, copiando TOPSF)

1. **Categoría Latin Tax Engine TOPSI** (Latin Tax Engine → Categorías): copiar TOPSF (nivel OPERATION, mismos umbrales/mínimos si aplica, autoridad ARGENTINA). Atributos de condición: definir los tres (organización, contribuyente, transacción) como en TOPSF, con nombres propios (`TO SI ORG STATUS`, `TO SI CONT STATUS`, `TO SI TRANS STATUS`) y sus valores y esquemas de condición.
2. **Reglas de impuesto TOPSI** (igual que TOPSF, nivel RATE, contribuyente DEFAULT): prioridad 10 `GET_CUST_EXC_TX_CODE` (excepción por cliente) y prioridad 20 `GET_LATIN_TX_GRP_TX_CODE` (grupo de impuesto, que trae `SIRCIP NA 0.00`). En la categoría: agrupar umbral por `TO SI TRANS STATUS`, sin mínimo.
   Asociar condiciones (como TOPSF): clases de contribuyente C-MN, C-MN 0, C-RI, C-RI AGP, C-RI-PIVA, C-RI-PIVA 0, C-RI-PIVA-FSA-L, C-RI-PIVA-FSA-L 0, C-RI-PIVA-FSA-C → DEFAULT; clase de organización O-ORGANIZACION → RESPINSCRIPTO; clases de transacción T-FRACCIONADO, T-FRACCIONADO 0, T-BIENES, T-BIENES 10.50% → APLICABLE.
3. **50 códigos de impuesto** (como se crearon los `IIBB SF x.xx` el 01/03/26), global DFF categoría = TOPSI:
   - `SIRCIP 0.00`, `0.01`, `0.05`, `0.10`, `0.20`, `0.30`, `0.40`, `0.50`, `0.60`, `0.70`, `0.80`, `1.00`, `1.20`, `1.40`, `1.50`, `1.60`, `1.80`, `2.00`, `2.50`, `3.00`, `3.50`, `4.00`, `4.50`, `5.00` (24)
   - `SIRCIP ST 1.00`, `1.01`, `1.05`, `1.10`, `1.20`, `1.30`, `1.40`, `1.50`, `1.60`, `1.70`, `1.80`, `2.00`, `2.20`, `2.40`, `2.50`, `2.60`, `2.80`, `3.00`, `3.50`, `4.00`, `4.50`, `5.00`, `5.50`, `6.00` (24)
   - `SIRCIP NI 2.00` (1)
   - `SIRCIP NA 0.00` (1): 0%, es el que va en los grupos de impuesto; no se informa en la DDJJ
   - El nombre debe ser exacto: el proceso y la DDJJ lo usan para saber el tipo de registro.
4. **Grupos de impuesto (Latin Tax Groups)**: agregar TOPSI con código `SIRCIP NA 0.00` en todos los grupos que hoy tienen TOPSF.
5. **DFF lookup** (Flexfield descriptivo "Common Lookups", contexto `JLZZ_STATE_PROVINCE`): segmento ATTRIBUTE2 "Fecha Inicio SIRCIP", value set `FND_STANDARD_DATE`. Cargar la fecha en cada provincia cuando COMARB confirme la adhesión.
6. **DFF value set** (Flexfield descriptivo "Flexfield Segment Values"): crear contexto `XX_AP_TIPO_DOC_VENTAS_RG3685` con ATTRIBUTE1 "Tipo Cbte SIRCIP" y completar: 001/006→1, 002→2, 003→102, 004→3, 005→4, 019→5, 020→6, 021→106, 033/063/186/331→7, 201/206/211→1, 202/207/212→2, 203/208/213→102 (a confirmar).
7. **Santa Fe**: si Santa Fe adhiere, cerrar TOPSF (fin de vigencia de códigos/excepciones) a la misma fecha de inicio, para no percibir dos veces.

## Operación mensual

1. Día 22: bajar el ZIP del Portal Federal Tributario, descomprimir y subir el TXT a `incoming`.
2. Correr **XX AR SIRCIP Proceso de Padron** con el archivo, en borrador (Y); revisar salida y `BOLINF.XX_SIRCIP_LOG`; volver a correr con borrador N.
3. Mes siguiente: **XX AR SIRCIP DDJJ Percepciones** (período = mes facturado); guardar la salida como TXT, comprimir en ZIP y subir en "Declaración Jurada". Totales en el log del concurrente.

## Pendientes

- Leyendas en factura ("Percepción SIRCIP…").
- Confirmar mapeo de liquidaciones de granos y FCE.
- Corregir aparte en `XX_JL_AR_PADRON_IBSF_PKG`: categoría 55 fija en `f_existPercepMonth` / `f_existLastPercepRate`.
