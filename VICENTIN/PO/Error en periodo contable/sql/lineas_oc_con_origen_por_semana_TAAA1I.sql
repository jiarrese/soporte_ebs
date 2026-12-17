-- =====================================================================
-- lineas_oc_con_origen_por_semana_TAAA1I.sql
-- Org 83: lineas de OC estandar vinculadas a cotizacion/acuerdo por semana
-- (para ver si el vinculo automatico empezo con los parches:
--  PAAA1I 05/12/2026 - TAAA1I 19/11/2026)
-- Solo SELECTs. Ejecutar con F5 en TOAD.
-- =====================================================================
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET LINESIZE 300
SET PAGESIZE 5000
WHENEVER SQLERROR CONTINUE

SPOOL "D:\soporte_ebs\VICENTIN\PO\Error en periodo contable\salidas\lineas_oc_con_origen_por_semana_TAAA1I.txt"

PROMPT >>> 0. Base conectada
SELECT SYS_CONTEXT('USERTAAA1I','DB_NAME') db_name, TO_CHAR(SYSDATE,'DD/MM/YYYY HH24:MI') fecha FROM dual;

PROMPT >>> 1. Lineas de OC estandar org 83 por semana (desde 01/06/2026): total y vinculadas a origen
SELECT TO_CHAR(TRUNC(pl.creation_date,'IW'),'DD/MM/YYYY') semana,
       COUNT(*) lineas,
       SUM(CASE WHEN pl.from_header_id IS NOT NULL THEN 1 ELSE 0 END) con_origen,
       SUM(CASE WHEN bh.type_lookup_code = 'QUOTATION' THEN 1 ELSE 0 END) con_cotizacion,
       SUM(CASE WHEN bh.type_lookup_code = 'BLANKET' THEN 1 ELSE 0 END) con_acuerdo,
       SUM(CASE WHEN pl.contract_id IS NOT NULL THEN 1 ELSE 0 END) con_contrato
  FROM po_headers_all ph, po_lines_all pl, po_headers_all bh
 WHERE ph.org_id = 83
   AND ph.type_lookup_code = 'STANDARD'
   AND pl.po_header_id = ph.po_header_id
   AND pl.creation_date >= TO_DATE('01/06/2026','DD/MM/YYYY')
   AND bh.po_header_id (+) = pl.from_header_id
 GROUP BY TRUNC(pl.creation_date,'IW')
 ORDER BY TRUNC(pl.creation_date,'IW');

PROMPT >>> 2. Ultimas 30 lineas vinculadas a origen (cualquier fecha)
SELECT * FROM (
SELECT ph.segment1 oc, NVL(ph.authorization_status,'INCOMPLETE') estado, pl.line_num,
       pl.unit_price precio_oc, bl.unit_price precio_origen, bh.segment1 doc_origen, bh.type_lookup_code tipo,
       TO_CHAR(pl.creation_date,'DD/MM/YYYY HH24:MI') creada
  FROM po_headers_all ph, po_lines_all pl, po_headers_all bh, po_lines_all bl
 WHERE ph.org_id = 83
   AND ph.type_lookup_code = 'STANDARD'
   AND pl.po_header_id = ph.po_header_id
   AND pl.from_header_id IS NOT NULL
   AND bh.po_header_id = pl.from_header_id
   AND bl.po_line_id (+) = pl.from_line_id
 ORDER BY pl.creation_date DESC)
 WHERE ROWNUM <= 30;

PROMPT ===== FIN =====
SPOOL OFF
