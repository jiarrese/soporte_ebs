/* =====================================================================
   SIRCIP - Vicentin - PASO 7a: Vigencia de alicuotas desde 01/01/2026
   (permite procesar el padron de prueba 202610). Correr antes del concurrente.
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
SPOOL D:\soporte_ebs\VICENTIN\AR\SIRCIP\salidas\sircip_paso7a_alicuotas_vigencia.txt

PROMPT >>> 1. UPDATE fecha_desde 01/01/2026
UPDATE bolinf.xx_sircip_alicuotas
   SET fecha_desde = TO_DATE('01/01/2026','DD/MM/YYYY')
 WHERE fecha_desde = TO_DATE('01/11/2026','DD/MM/YYYY');
COMMIT;

PROMPT >>> 2. POST (24 letras desde 01/01/2026)
SELECT fecha_desde, COUNT(*) letras FROM bolinf.xx_sircip_alicuotas GROUP BY fecha_desde;

PROMPT ===== FIN =====
SPOOL OFF
