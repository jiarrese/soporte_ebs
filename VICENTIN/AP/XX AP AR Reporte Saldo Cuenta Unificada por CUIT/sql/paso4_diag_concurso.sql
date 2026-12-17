-- =====================================================================
-- paso4_diag_concurso.sql
-- 1) Por que las facturas CONCURSO no entran en la rama AP de cargar_t_ap_ar_aux
-- 2) Re-ejecuta la carga y copia el resultado a tablas BOLINF permanentes
--    (independiente del AutoCommit de TOAD).
--    Tablas de trabajo (borrar al final): BOLINF.XX_VAL_CONC_AUX_20261028, BOLINF.XX_VAL_CONC_CUIT_20261028
-- Salida: salidas\paso4_diag_concurso.txt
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
SPOOL "D:\soporte_ebs\VICENTIN\AP\XX AP AR Reporte Saldo Cuenta Unificada por CUIT\salidas\paso4_diag_concurso.txt"

PROMPT >>> 0. Init sesion (idioma para lookups)
BEGIN
  dbms_session.set_nls('NLS_TERRITORY','"ARGENTINA"');
  dbms_session.set_nls('NLS_LANGUAGE','"LATIN AMERICAN SPANISH"');
  mo_global.set_policy_context('S', 83);
END;
/
SELECT USERENV('LANG') lang FROM dual;

PROMPT >>> 1. Facturas CONCURSO: condiciones de la rama AP (categoria legal / tipo proveedor)
SELECT NVL(ai.global_attribute11,'(NULL)')                                   categ_legal,
       CASE WHEN fnd.lookup_code IS NULL THEN 'NO' ELSE 'SI' END             en_lookup_jlar,
       NVL(pv.vendor_type_lookup_code,'(NULL)')                              tipo_prov,
       CASE WHEN plc.lookup_code IS NULL THEN 'NO' ELSE 'SI' END             en_vendor_type,
       COUNT(*) cant, SUM(ai.invoice_amount) importe
  FROM ap_invoices_all ai, ap_supplier_sites_all ss, ap_suppliers pv,
       (SELECT lookup_code FROM po_lookup_codes WHERE lookup_type = 'VENDOR TYPE') plc,
       (SELECT lookup_code FROM fnd_lookup_values_vl WHERE lookup_type = 'JLAR_LEGAL_TRX_CATEGORY') fnd
 WHERE ss.vendor_site_id = ai.vendor_site_id AND ss.attribute6 = 'CONCURSO'
   AND pv.vendor_id = ai.vendor_id
   AND plc.lookup_code(+) = pv.vendor_type_lookup_code
   AND fnd.lookup_code(+) = ai.global_attribute11
 GROUP BY ai.global_attribute11, fnd.lookup_code, pv.vendor_type_lookup_code, plc.lookup_code
 ORDER BY 5 DESC;

PROMPT >>> 2. Mismo control sobre facturas NO concurso de org 83 (ultimos 90 dias) para comparar
SELECT NVL(ai.global_attribute11,'(NULL)') categ_legal,
       CASE WHEN fnd.lookup_code IS NULL THEN 'NO' ELSE 'SI' END en_lookup_jlar,
       COUNT(*) cant
  FROM ap_invoices_all ai, ap_supplier_sites_all ss,
       (SELECT lookup_code FROM fnd_lookup_values_vl WHERE lookup_type = 'JLAR_LEGAL_TRX_CATEGORY') fnd
 WHERE ss.vendor_site_id = ai.vendor_site_id AND NVL(ss.attribute6,'x') <> 'CONCURSO'
   AND ai.org_id = 83 AND ai.invoice_date >= TRUNC(SYSDATE) - 90
   AND fnd.lookup_code(+) = ai.global_attribute11
 GROUP BY ai.global_attribute11, fnd.lookup_code
 ORDER BY 3 DESC;

PROMPT >>> 3. Ejemplo 5 facturas CONCURSO
SELECT * FROM (
SELECT ai.invoice_id, ai.invoice_num, ai.invoice_type_lookup_code, ai.source, ai.global_attribute_category,
       ai.global_attribute11, ai.global_attribute12, ai.global_attribute13, ai.invoice_amount, ai.exchange_rate
  FROM ap_invoices_all ai, ap_supplier_sites_all ss
 WHERE ss.vendor_site_id = ai.vendor_site_id AND ss.attribute6 = 'CONCURSO')
 WHERE ROWNUM <= 5;

PROMPT >>> 4. Tablas de trabajo (si ya existen da ORA-00955, ignorar)
CREATE TABLE bolinf.xx_val_conc_aux_20261028 (paso VARCHAR2(400), concurso VARCHAR2(10), currency_code VARCHAR2(20), cant NUMBER, amount NUMBER);
CREATE TABLE bolinf.xx_val_conc_cuit_20261028 AS SELECT 'X' origen, t.* FROM bolinf.xx_ap_ar_ctacte_cuit t WHERE 1 = 0;

PROMPT >>> 5. Carga + copia (en un solo bloque)
DECLARE
  l_f VARCHAR2(30) := TO_CHAR(TRUNC(SYSDATE));
  l_err VARCHAR2(400);
BEGIN
  DELETE bolinf.xx_val_conc_aux_20261028;
  DELETE bolinf.xx_val_conc_cuit_20261028;
  INSERT INTO bolinf.xx_val_conc_aux_20261028 (paso, concurso, cant) VALUES ('FECHA_PARAM='||l_f, NULL, NULL);
  bolinf.xx_ap_ar_imp_cta_unif_pk.cargar_t_ap_ar_aux            (l_f, '83');
  INSERT INTO bolinf.xx_val_conc_aux_20261028
  SELECT 'AUX', NVL(concurso,'(null)'), currency_code, COUNT(*), SUM(amount) FROM bolinf.xx_ap_ar_aux GROUP BY concurso, currency_code;
  bolinf.xx_ap_ar_imp_cta_unif_pk.cargar_t_ctacte_cuit_uni_cuit (l_f, '83');
  bolinf.xx_ap_ar_imp_cta_unif_pk.cargar_t_fid_cta_cuit_uni_cuit(l_f, '83');
  INSERT INTO bolinf.xx_val_conc_cuit_20261028 SELECT 'C', t.* FROM bolinf.xx_ap_ar_ctacte_cuit t;
  INSERT INTO bolinf.xx_val_conc_cuit_20261028 SELECT 'F', t.* FROM bolinf.xx_ap_ar_fid_ctacte_cuit t;
  COMMIT;
EXCEPTION WHEN OTHERS THEN
  l_err := SUBSTR('ERROR '||SQLERRM,1,400);
  ROLLBACK;
  INSERT INTO bolinf.xx_val_conc_aux_20261028 (paso) VALUES (l_err);
  COMMIT;
END;
/

PROMPT >>> 6. AUX por flag concurso / moneda
SELECT * FROM bolinf.xx_val_conc_aux_20261028 ORDER BY 1,2,3;

PROMPT >>> 7. Totales C=CTACTE / F=FID
SELECT origen, COUNT(*) cuits, SUM(imp_pesos) imp_pesos_sin_conc, SUM(imp_conc_dolares) conc_usd, SUM(imp_conc_pesos) conc_conv,
       SUM(CASE WHEN NVL(imp_conc_pesos,0) <> 0 THEN 1 ELSE 0 END) cuits_con_conc,
       SUM(CASE WHEN imp_pesos = 0 AND NVL(imp_conc_pesos,0) <> 0 THEN 1 ELSE 0 END) cuits_solo_conc
  FROM bolinf.xx_val_conc_cuit_20261028 GROUP BY origen;

PROMPT >>> 8. Top 30 CUIT con concurso (TOTAL_COMO_ANTES = SALDO CLI-PROV previo al cambio)
SELECT * FROM (
  SELECT cuit, SUBSTR(cuit_name,1,40) razon, TRUNC(imp_pesos,2) saldo_cli_prov, imp_conc_dolares,
         TRUNC(imp_conc_pesos,2) conc_conv, TRUNC(imp_pesos + NVL(imp_conc_pesos,0),2) total_como_antes
    FROM bolinf.xx_val_conc_cuit_20261028
   WHERE NVL(imp_conc_pesos,0) <> 0
   ORDER BY ABS(imp_conc_pesos) DESC)
 WHERE ROWNUM <= 30;

PROMPT ===== FIN =====
SPOOL OFF
