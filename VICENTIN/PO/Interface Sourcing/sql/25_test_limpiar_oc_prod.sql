-- =====================================================================
-- 25_test_limpiar_oc_prod.sql   (APPS, SOLO TAAA1I)  -- F5 en Toad
-- Integración Sourced: borra de las tablas de la integración en TEST las OC que llegaron
-- con IDs de Sourced PRODUCCION (2863, 3131, 3241, 4888), antes de que el conector pase
-- al ambiente de test de Sourced. Si no, la vista le pediría informar CREATED/CONFIRMED
-- con IDs que en test no existen.
-- NO toca las OC de Oracle (227685/86/87 quedan como están). Deja backup en BOLINF.
-- Corta si no se ejecuta en TAAA1I.
-- Salida: D:\soporte_ebs\VICENTIN\PO\Interface Sourcing\salidas\25_test_limpiar_oc_prod.txt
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
SET SERVEROUTPUT ON SIZE UNLIMITED
COLUMN sourced_code    FORMAT A12
COLUMN ebs_segment1    FORMAT A10
COLUMN ebs_auth_status FORMAT A12
COLUMN tabla           FORMAT A30
WHENEVER SQLERROR CONTINUE
SPOOL "D:\soporte_ebs\VICENTIN\PO\Interface Sourcing\salidas\25_test_limpiar_oc_prod.txt"

PROMPT >>> 1. Antes: contenido de la integración en TEST
SELECT sourced_po_id, sourced_code, process_status, ebs_segment1, ebs_auth_status
  FROM bolinf.xx_src_po_result_v
 ORDER BY sourced_po_id;

PROMPT >>> 2. Backup y borrado (solo TAAA1I)
DECLARE
  l_db VARCHAR2(30) := SYS_CONTEXT('USERENV', 'DB_NAME');
BEGIN
  IF l_db <> 'TAAA1I' THEN
    DBMS_OUTPUT.put_line('ABORTADO: instancia ' || l_db || '. Este script es solo para TAAA1I.');
    RETURN;
  END IF;

  EXECUTE IMMEDIATE 'CREATE TABLE bolinf.bkp_xx_src_po_in_20261125      AS SELECT * FROM bolinf.xx_src_po_in';
  EXECUTE IMMEDIATE 'CREATE TABLE bolinf.bkp_xx_src_po_headers_20261125 AS SELECT * FROM bolinf.xx_src_po_headers';
  EXECUTE IMMEDIATE 'CREATE TABLE bolinf.bkp_xx_src_po_lines_20261125   AS SELECT * FROM bolinf.xx_src_po_lines';
  DBMS_OUTPUT.put_line('Backup creado: BOLINF.BKP_XX_SRC_PO_IN/HEADERS/LINES_20261125');

  DELETE FROM bolinf.xx_src_po_lines   WHERE sourced_po_id IN (2863, 3131, 3241, 4888);
  DBMS_OUTPUT.put_line('Líneas borradas   : ' || SQL%ROWCOUNT);
  DELETE FROM bolinf.xx_src_po_headers WHERE sourced_po_id IN (2863, 3131, 3241, 4888);
  DBMS_OUTPUT.put_line('Cabeceras borradas: ' || SQL%ROWCOUNT);
  DELETE FROM bolinf.xx_src_po_in      WHERE sourced_po_id IN (2863, 3131, 3241, 4888);
  DBMS_OUTPUT.put_line('Recepción borrada : ' || SQL%ROWCOUNT);
  COMMIT;
EXCEPTION
  WHEN OTHERS THEN
    ROLLBACK;
    DBMS_OUTPUT.put_line('ERROR: ' || SQLERRM);
END;
/

PROMPT >>> 3. Después: la integración debe quedar vacía
SELECT 'XX_SRC_PO_IN' tabla, COUNT(*) filas FROM bolinf.xx_src_po_in
UNION ALL SELECT 'XX_SRC_PO_HEADERS', COUNT(*) FROM bolinf.xx_src_po_headers
UNION ALL SELECT 'XX_SRC_PO_LINES',   COUNT(*) FROM bolinf.xx_src_po_lines;

PROMPT >>> 4. Las OC de Oracle siguen intactas
SELECT segment1, authorization_status, comments
  FROM po_headers_all
 WHERE segment1 IN ('227685', '227686', '227687') AND org_id = 83
 ORDER BY segment1;

PROMPT ===== FIN =====
SPOOL OFF
