/* =====================================================================
   *** VERSION PROD (carpeta sql\PROD) - salida en salidas\PROD - archivo: 23_rollback_excepciones_202612.sql ***
   SIRCIP - VICENTIN (org 83) - 23: Rollback de las excepciones TOPSI de diciembre 2026 generadas con el
   padron 202612 provisorio, para reprocesar limpio con el padron definitivo.
   Borra las excepciones TOPSI con vigencia 01/12/2026 - 31/12/2026 (con backup). No toca TOPSF ni otras
   categorias, ni el perfil TOPSI de los sitios, ni las facturas ya emitidas.
   Hacerlo inmediatamente antes de reprocesar: mientras no esten las nuevas, las facturas no calculan SIRCIP.
   Backup: BOLINF.BKP_SIRCIP_EXC_202612_V1
   Rollback de este script: INSERT INTO jl_zz_ar_tx_exc_cus_all SELECT * FROM bolinf.bkp_sircip_exc_202612_v1; COMMIT;
   Correr con F5 en TOAD (como APPS).
   Salida: D:\soporte_ebs\VICENTIN\AR\SIRCIP\salidas\PROD\23_rollback_excepciones_202612.txt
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
SPOOL D:\soporte_ebs\VICENTIN\AR\SIRCIP\salidas\PROD\23_rollback_excepciones_202612.txt

PROMPT >>> 1. Facturas ya emitidas con percepcion SIRCIP (quedan como estan - informativo)
SELECT v.tax_code, COUNT(DISTINCT t.customer_trx_id) comprobantes, SUM(l.extended_amount) importe
  FROM ra_customer_trx_all t, ra_customer_trx_lines_all l, ar_vat_tax_all_b v
 WHERE t.org_id = 83 AND t.trx_date >= TO_DATE('01/12/2026', 'DD/MM/YYYY')
   AND l.customer_trx_id = t.customer_trx_id AND l.line_type = 'TAX'
   AND v.vat_tax_id = l.vat_tax_id AND v.tax_code LIKE 'SIRCIP%'
 GROUP BY v.tax_code ORDER BY 1;

PROMPT >>> 2. PRE: excepciones TOPSI por vigencia (esperado 21394 en 01/12 - 31/12)
SELECT e.start_date_active, e.end_date_active, COUNT(*) excepciones
  FROM jl_zz_ar_tx_exc_cus_all e
 WHERE e.org_id = 83
   AND e.tax_category_id = (SELECT tax_category_id FROM jl_zz_ar_tx_categ_all WHERE tax_category = 'TOPSI' AND org_id = 83)
 GROUP BY e.start_date_active, e.end_date_active ORDER BY 1;

PROMPT >>> 3. Backup
CREATE TABLE bolinf.bkp_sircip_exc_202612_v1 AS
SELECT e.* FROM jl_zz_ar_tx_exc_cus_all e
 WHERE e.org_id = 83
   AND e.tax_category_id = (SELECT tax_category_id FROM jl_zz_ar_tx_categ_all WHERE tax_category = 'TOPSI' AND org_id = 83)
   AND e.start_date_active = TO_DATE('01/12/2026', 'DD/MM/YYYY')
   AND e.end_date_active = TO_DATE('31/12/2026', 'DD/MM/YYYY');
SELECT COUNT(*) filas_backup FROM bolinf.bkp_sircip_exc_202612_v1;

PROMPT >>> 4. DELETE
DELETE FROM jl_zz_ar_tx_exc_cus_all
 WHERE exc_cus_id IN (SELECT exc_cus_id FROM bolinf.bkp_sircip_exc_202612_v1);
COMMIT;

PROMPT >>> 5. POST: excepciones TOPSI de diciembre (esperado 0)
SELECT COUNT(*) quedan
  FROM jl_zz_ar_tx_exc_cus_all e
 WHERE e.org_id = 83
   AND e.tax_category_id = (SELECT tax_category_id FROM jl_zz_ar_tx_categ_all WHERE tax_category = 'TOPSI' AND org_id = 83)
   AND e.start_date_active <= TO_DATE('31/12/2026', 'DD/MM/YYYY')
   AND NVL(e.end_date_active, TO_DATE('31/12/4712', 'DD/MM/YYYY')) >= TO_DATE('01/12/2026', 'DD/MM/YYYY');

PROMPT ===== FIN =====
SPOOL OFF
