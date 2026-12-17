/* =====================================================================
   *** VERSION PROD (carpeta sql\PROD) - salida en salidas\PROD - archivo: 21_borrador.sql ***
   SIRCIP - VICENTIN (org 83) - PASO 37: Resumen de la ultima corrida del Proceso de Padron
   (borrador o definitiva) por jurisdiccion y codigo de impuesto. Solo SELECT.
   Correr con F5 en TOAD.
   Salida: D:\soporte_ebs\VICENTIN\AR\SIRCIP\salidas\PROD\sircip_paso37_borrador_202612.txt
   ===================================================================== */
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET LINESIZE 32767
SET PAGESIZE 50000
WHENEVER SQLERROR CONTINUE
SPOOL D:\soporte_ebs\VICENTIN\AR\SIRCIP\salidas\PROD\sircip_paso37_borrador_202612.txt

PROMPT >>> 1. Ultima corrida: accion por jurisdiccion
SELECT l.jurisdiccion, l.accion, COUNT(*) sitios
  FROM xx_sircip_log l
 WHERE l.request_id = (SELECT MAX(request_id) FROM xx_sircip_log WHERE proceso = 'PADRON')
 GROUP BY l.jurisdiccion, l.accion
 ORDER BY 1, 2;

PROMPT >>> 2. Ultima corrida: codigo de impuesto por jurisdiccion
SELECT l.jurisdiccion, l.tax_code, COUNT(*) sitios
  FROM xx_sircip_log l
 WHERE l.request_id = (SELECT MAX(request_id) FROM xx_sircip_log WHERE proceso = 'PADRON')
   AND l.tax_code IS NOT NULL
 GROUP BY l.jurisdiccion, l.tax_code
 ORDER BY 1, 2;

PROMPT >>> 3. Ultima corrida: resumen por tipo (en padron general / sobretasa / no inscripto)
SELECT CASE WHEN l.tax_code LIKE 'SIRCIP NI%' THEN '4 NO INSCRIPTO (fuera de padron)'
            WHEN l.tax_code LIKE 'SIRCIP ST%' THEN '5 SOBRETASA (campo 7 = 2)'
            WHEN l.tax_code = 'SIRCIP 0.00' THEN '2 LETRA A (informativo)'
            ELSE '1 GENERAL' END tipo,
       COUNT(*) sitios, COUNT(DISTINCT l.cuit) cuits
  FROM xx_sircip_log l
 WHERE l.request_id = (SELECT MAX(request_id) FROM xx_sircip_log WHERE proceso = 'PADRON')
   AND l.tax_code IS NOT NULL
 GROUP BY CASE WHEN l.tax_code LIKE 'SIRCIP NI%' THEN '4 NO INSCRIPTO (fuera de padron)'
               WHEN l.tax_code LIKE 'SIRCIP ST%' THEN '5 SOBRETASA (campo 7 = 2)'
               WHEN l.tax_code = 'SIRCIP 0.00' THEN '2 LETRA A (informativo)'
               ELSE '1 GENERAL' END
 ORDER BY 1;

PROMPT >>> 4. Ultima corrida: SIN_JURISDICCION por texto de provincia
SELECT TRIM(SUBSTR(l.mensaje, INSTR(l.mensaje, 'lookup:') + 8)) provincia_texto, COUNT(*) sitios
  FROM xx_sircip_log l
 WHERE l.request_id = (SELECT MAX(request_id) FROM xx_sircip_log WHERE proceso = 'PADRON')
   AND l.accion = 'SIN_JURISDICCION'
 GROUP BY TRIM(SUBSTR(l.mensaje, INSTR(l.mensaje, 'lookup:') + 8))
 ORDER BY 2 DESC;

PROMPT >>> 5. Distribucion por letra del padron 202612
SELECT p.letra, p.porcentaje, COUNT(*) cuits
  FROM xx_sircip_padron_v p
 WHERE p.periodo = '202612'
 GROUP BY p.letra, p.porcentaje
 ORDER BY 1;

PROMPT ===== FIN =====
SPOOL OFF
