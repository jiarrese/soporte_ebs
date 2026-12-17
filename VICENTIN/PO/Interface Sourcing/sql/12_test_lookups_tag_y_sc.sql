-- =====================================================================
-- 12_test_lookups_tag_y_sc.sql   (APPS, SOLO TAAA1I)  -- F5 en Toad
-- Integración Sourced:
--   a) Pasa el valor de las lookups XX_SRC_* de DESCRIPCIÓN a TAG (no traducible), así un
--      cambio hecho desde la pantalla en español o inglés vale para ambos idiomas.
--   b) MATCH_REQ_LINE = LINE_NUM: Oracle envía hoy las SC a Sourced con
--      external_line_id = '<nro SC>-L<nro línea>' (ej. 105532-L2).
--   c) Verifica si SC del archivo enviado a Sourced existen en TAAA1I (para planificar pruebas).
-- En PROD no se usa: 03_lookups.sql ya crea los valores en TAG.
--
-- ORDEN EN TAAA1I:
--   1. este script                               (APPS)
--   2. v2_concurrente\05_XX_SRC_PO_IMP_PKG.sql   (APPS)  recompila el paquete (lee TAG y el nuevo formato)
--
-- Salida: D:\soporte_ebs\VICENTIN\PO\Interface Sourcing\salidas\12_test_lookups_tag_y_sc.txt
-- =====================================================================
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET LINESIZE 300
SET PAGESIZE 50000
COLUMN lookup_type FORMAT A25
COLUMN lookup_code FORMAT A20
COLUMN meaning     FORMAT A45
COLUMN tag         FORMAT A30
COLUMN description FORMAT A30
WHENEVER SQLERROR CONTINUE
SPOOL "D:\soporte_ebs\VICENTIN\PO\Interface Sourcing\salidas\12_test_lookups_tag_y_sc.txt"

PROMPT >>> 1. Largo de la columna TAG
SELECT column_name, data_type, data_length
  FROM all_tab_columns
 WHERE owner = 'APPLSYS' AND table_name = 'FND_LOOKUP_VALUES' AND column_name = 'TAG';

PROMPT >>> 2. Backup de los valores actuales
CREATE TABLE bolinf.bkp_xx_src_lookups_20261016 AS
SELECT * FROM fnd_lookup_values WHERE lookup_type LIKE 'XX_SRC%';

PROMPT >>> 3. Valor a TAG (todas las filas de idioma) y descripción en blanco
UPDATE fnd_lookup_values v
   SET v.tag = (SELECT b.description
                  FROM fnd_lookup_values b
                 WHERE b.lookup_type = v.lookup_type
                   AND b.lookup_code = v.lookup_code
                   AND b.security_group_id = v.security_group_id
                   AND b.view_application_id = v.view_application_id
                   AND b.language = (SELECT language_code FROM fnd_languages WHERE installed_flag = 'B')),
       v.description      = NULL,
       v.last_update_date = SYSDATE
 WHERE v.lookup_type IN ('XX_SRC_PARAMETROS', 'XX_SRC_TERMINOS_PAGO')
   AND v.security_group_id = 0
   AND v.view_application_id = 3;

PROMPT >>> 4. MATCH_REQ_LINE = LINE_NUM
UPDATE fnd_lookup_values
   SET tag = 'LINE_NUM',
       meaning = DECODE(language, 'US', 'Identificación de la línea de SC (LINE_NUM / LINE_ID)', meaning),
       last_update_date = SYSDATE
 WHERE lookup_type = 'XX_SRC_PARAMETROS' AND lookup_code = 'MATCH_REQ_LINE'
   AND security_group_id = 0 AND view_application_id = 3;

PROMPT >>> 5. Descripciones de los tipos
UPDATE fnd_lookup_types_tl
   SET description = REPLACE(REPLACE(description, 'Descripción = ', 'Tag = '), 'Significado = ', 'Tag = '),
       last_update_date = SYSDATE
 WHERE lookup_type LIKE 'XX_SRC%' AND security_group_id = 0 AND view_application_id = 3;

COMMIT;

PROMPT >>> 6. Valores resultantes (US y ESA deben tener el mismo TAG)
SELECT v.lookup_type, v.lookup_code, v.language, v.meaning, v.tag, v.description
  FROM fnd_lookup_values v
 WHERE v.lookup_type LIKE 'XX_SRC%'
 ORDER BY 1, 2, 3;

PROMPT >>> 7. Control: TAG distinto entre idiomas (debe volver vacío)
SELECT lookup_type, lookup_code, COUNT(DISTINCT NVL(tag, '#')) tags_distintos
  FROM fnd_lookup_values
 WHERE lookup_type LIKE 'XX_SRC%'
 GROUP BY lookup_type, lookup_code
HAVING COUNT(DISTINCT NVL(tag, '#')) > 1;

PROMPT >>> 8. SC del archivo enviado a Sourced: ¿existen en TAAA1I? (formato <nro SC>-L<línea>)
WITH muestra AS (
  SELECT '105532-L2'   ext FROM dual UNION ALL
  SELECT '105532-L3'       FROM dual UNION ALL
  SELECT '106089-L1'       FROM dual UNION ALL
  SELECT '106098-L1'       FROM dual UNION ALL
  SELECT '106098-L2'       FROM dual UNION ALL
  SELECT '107935.1-L3'     FROM dual UNION ALL
  SELECT '108011.2-L3'     FROM dual UNION ALL
  SELECT '109592.1-L1'     FROM dual
)
SELECT m.ext,
       REGEXP_SUBSTR(m.ext, '^(.+)-L([0-9]+)$', 1, 1, NULL, 1) nro_sc,
       REGEXP_SUBSTR(m.ext, '^(.+)-L([0-9]+)$', 1, 1, NULL, 2) linea,
       rh.requisition_header_id, rl.requisition_line_id, rh.authorization_status,
       rl.line_location_id oc_asociada, rl.reqs_in_pool_flag en_pool,
       CASE WHEN rl.requisition_line_id IS NULL THEN 'NO EXISTE EN TEST' END control
  FROM muestra m
  LEFT JOIN po_requisition_headers_all rh
         ON rh.segment1 = REGEXP_SUBSTR(m.ext, '^(.+)-L([0-9]+)$', 1, 1, NULL, 1)
        AND rh.org_id = 83
  LEFT JOIN po_requisition_lines_all rl
         ON rl.requisition_header_id = rh.requisition_header_id
        AND rl.line_num = TO_NUMBER(REGEXP_SUBSTR(m.ext, '^(.+)-L([0-9]+)$', 1, 1, NULL, 2))
 ORDER BY 1;

PROMPT >>> 9. Fecha de la última SC creada en TAAA1I (para saber hasta cuándo está copiado de PROD)
SELECT MAX(creation_date) ultima_sc, MAX(segment1) KEEP (DENSE_RANK LAST ORDER BY creation_date) nro
  FROM po_requisition_headers_all
 WHERE org_id = 83;

PROMPT ===== FIN =====
SPOOL OFF
