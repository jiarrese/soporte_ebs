/* =====================================================================
   Reporte AP "XX AP Facturas sin Adjunto (Excel)" - PASO 6: diagnostico (solo lectura)
   Acentos salen mal en el Excel (ej. "Pago RÃ¡pido"): ver encodings de XX_REPORTES_PKG
   y charset de la base para corregir p_encoding.
   ===================================================================== */
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET LINESIZE 400
SET PAGESIZE 50000
WHENEVER SQLERROR CONTINUE

SPOOL "D:\soporte_ebs\JUVIAR\AP\Verificar Adjunto en comprobante\salidas\paso6_diag_encoding.txt"

PROMPT >>> 1. Charset de la base
SELECT parameter, value FROM nls_database_parameters
 WHERE parameter IN ('NLS_CHARACTERSET', 'NLS_NCHAR_CHARACTERSET');

PROMPT >>> 2. Spec de XX_REPORTES_PKG
SELECT owner, line, text FROM all_source
 WHERE name = 'XX_REPORTES_PKG' AND type = 'PACKAGE'
 ORDER BY owner, line;

PROMPT >>> 3. Body de XX_REPORTES_PKG: uso de encoding / conversion
SELECT owner, line, text FROM all_source
 WHERE name = 'XX_REPORTES_PKG' AND type = 'PACKAGE BODY'
   AND (UPPER(text) LIKE '%ENCODING%' OR UPPER(text) LIKE '%CONVERT%' OR UPPER(text) LIKE '%PROCEDURE%')
 ORDER BY owner, line;

PROMPT >>> 4. Ejemplo: descripcion con acento en la base (dump)
SELECT invoice_id, description, DUMP(SUBSTR(description, 1, 12), 1016) dump_desc
  FROM ap_invoices_all
 WHERE org_id = 164
   AND description LIKE 'Pago R%pido%'
   AND ROWNUM <= 2;

PROMPT ===== FIN =====
SPOOL OFF
