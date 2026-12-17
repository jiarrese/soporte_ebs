-- =====================================================================
-- paso1_precheck_concurso.sql  (SOLO LECTURA)
-- XXAPARSR - Saldo Cuenta Unificada por CUIT - columnas concurso
-- Orden: paso1 -> paso2 -> paso3   (rollback: paso9_rollback_concurso.sql)
-- Salida: salidas\paso1_precheck_concurso.txt
-- =====================================================================
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET PAGESIZE 50000
SET LINESIZE 400
WHENEVER SQLERROR CONTINUE
SPOOL "D:\soporte_ebs\VICENTIN\AP\XX AP AR Reporte Saldo Cuenta Unificada por CUIT\salidas\paso1_precheck_concurso.txt"

PROMPT >>> 1. AP_SUPPLIER_SITES_ALL visible para BOLINF (sinonimo + grant)
SELECT owner, synonym_name, table_owner, table_name FROM all_synonyms
 WHERE synonym_name = 'AP_SUPPLIER_SITES_ALL' AND owner IN ('BOLINF','PUBLIC');
SELECT grantee, owner, table_name, privilege FROM dba_tab_privs
 WHERE grantee = 'BOLINF' AND table_name = 'AP_SUPPLIER_SITES_ALL';

PROMPT >>> 2. Proveedores con site CONCURSO que son FIDEICOMISO (pay group cabecera DAT_FIDEICOMISO)
SELECT v.segment1 cuit, v.vendor_name, v.pay_group_lookup_code, COUNT(*) sites_conc
  FROM ap_suppliers v, ap_supplier_sites_all ss
 WHERE ss.vendor_id = v.vendor_id
   AND ss.attribute6 = 'CONCURSO'
   AND v.pay_group_lookup_code = 'DAT_FIDEICOMISO'
 GROUP BY v.segment1, v.vendor_name, v.pay_group_lookup_code;
SELECT COUNT(*) cant_fideicomiso_con_concurso
  FROM ap_suppliers v
 WHERE v.pay_group_lookup_code = 'DAT_FIDEICOMISO'
   AND EXISTS (SELECT 1 FROM ap_supplier_sites_all ss WHERE ss.vendor_id = v.vendor_id AND ss.attribute6 = 'CONCURSO');

PROMPT >>> 3. Facturas en sites CONCURSO por moneda / tasa
SELECT ai.org_id, ai.invoice_currency_code, NVL(ai.exchange_rate_type,'-') tipo_tc,
       COUNT(*) cant, SUM(ai.invoice_amount) importe, MIN(ai.exchange_rate) tc_min, MAX(ai.exchange_rate) tc_max,
       MIN(ai.invoice_date) fecha_min, MAX(ai.invoice_date) fecha_max
  FROM ap_invoices_all ai, ap_supplier_sites_all ss
 WHERE ss.vendor_site_id = ai.vendor_site_id AND ss.attribute6 = 'CONCURSO'
 GROUP BY ai.org_id, ai.invoice_currency_code, ai.exchange_rate_type;

PROMPT >>> 4. Pagos (AP_CHECKS) en sites CONCURSO por moneda / estado
SELECT ac.org_id, ac.currency_code, ac.status_lookup_code, COUNT(*) cant, SUM(ac.amount) importe
  FROM ap_checks_all ac, ap_supplier_sites_all ss
 WHERE ss.vendor_site_id = ac.vendor_site_id AND ss.attribute6 = 'CONCURSO'
 GROUP BY ac.org_id, ac.currency_code, ac.status_lookup_code;

PROMPT >>> 5. Objetos que referencian BOLINF.XX_AP_AR_AUX
SELECT owner, name, type FROM all_dependencies
 WHERE referenced_owner = 'BOLINF' AND referenced_name = 'XX_AP_AR_AUX' ORDER BY 1,2,3;

PROMPT >>> 6. Lineas de codigo que insertan en XX_AP_AR_AUX (cualquier owner)
SELECT owner, name, type, line, SUBSTR(TRIM(text),1,150) texto FROM dba_source
 WHERE UPPER(text) LIKE '%INSERT%XX_AP_AR_AUX%' ORDER BY 1,2,3,4;

PROMPT >>> 7. Copias del package (BOLINF vs APPS)
SELECT owner, object_name, object_type, status, TO_CHAR(last_ddl_time,'DD-MM-YYYY HH24:MI') last_ddl
  FROM dba_objects WHERE object_name = 'XX_AP_AR_IMP_CTA_UNIF_PK' ORDER BY 1,3;
SELECT owner, type, COUNT(*) lineas FROM dba_source
 WHERE name = 'XX_AP_AR_IMP_CTA_UNIF_PK' GROUP BY owner, type ORDER BY 1,2;

PROMPT ===== FIN =====
SPOOL OFF
