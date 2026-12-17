/* SIRCIP - Buyanor (org 824) - B29: detalle completo de los codigos SIRCIP como se cargaron
   (para replicarlos en Vicentin). Solo SELECT. Correr con F5 en TOAD.
   Salida: D:\soporte_ebs\BUYANOR\AR\SIRCIP\salidas\sircip_b29_codigos_detalle.txt */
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
SPOOL D:\soporte_ebs\BUYANOR\AR\SIRCIP\salidas\sircip_b29_codigos_detalle.txt

PROMPT >>> 1. Codigos de impuesto (pantalla Codigos de Impuesto AR) - lista corta
SELECT v.tax_code || '|' || v.tax_rate || '|' || v.description || '|' ||
       v.tax_type || '|' || v.tax_class || '|' || v.validate_flag || '|' || v.displayed_flag || '|' ||
       v.amount_includes_tax_flag || '|' || v.amount_includes_tax_override || '|' || v.taxable_basis || '|' ||
       TO_CHAR(v.start_date, 'DD/MM/YYYY') || '|' || TO_CHAR(v.end_date, 'DD/MM/YYYY') || '|' ||
       v.global_attribute1 || '|' || v.global_attribute2 || '|' || v.global_attribute3 || '|' || v.global_attribute4 || '|' ||
       v.global_attribute5 || '|' || v.global_attribute6 || '|' || v.global_attribute7 || '|' || g.concatenated_segments
       linea
  FROM ar_vat_tax_all v, gl_code_combinations_kfv g
 WHERE v.org_id = 824
   AND (v.tax_code LIKE 'SIRCIP%' OR v.tax_code = 'IIBB SF 2.50')
   AND g.code_combination_id (+) = v.tax_account_id
 ORDER BY DECODE(SUBSTR(v.tax_code, 8, 2), 'ST', 2, 'NI', 3, 'NA', 4, 1), v.tax_rate;


PROMPT >>> 3. E-Business Tax: descripcion de las tasas
SELECT r.tax_rate_code || '|' || r.percentage_rate || '|' || r.tax_regime_code || '|' || r.tax || '|' ||
       r.tax_status_code || '|' || r.rate_type_code || '|' || TO_CHAR(r.effective_from, 'DD/MM/YYYY') || '|' ||
       r.active_flag || '|' || r.description linea
  FROM zx_rates_vl r
 WHERE r.tax_rate_code LIKE 'SIRCIP%'
 ORDER BY r.tax_rate_code;

PROMPT ===== FIN =====
SPOOL OFF
