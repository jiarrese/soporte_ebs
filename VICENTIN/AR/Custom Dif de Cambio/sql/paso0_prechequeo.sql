-- paso0_prechequeo.sql
-- Custom Dif. de Cambio -> cuentas de ingreso de las facturas aplicadas (Vicentin, org 83)
-- Correr en TAAA1I con F5 (Ejecutar secuencia de comandos) en TOAD.
-- Orden: paso0 -> paso1 -> (generar ND/NC desde la custom) -> paso2. Rollback: paso9.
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
SPOOL "D:\soporte_ebs\VICENTIN\AR\Custom Dif de Cambio\salidas\paso0_prechequeo.txt"

BEGIN
  dbms_session.set_nls('NLS_TERRITORY','"ARGENTINA"');
  dbms_session.set_nls('NLS_LANGUAGE','"LATIN AMERICAN SPANISH"');
  mo_global.set_policy_context('S', 83);
END;
/

PROMPT >>> 1. Estado de los packages involucrados
SELECT owner, object_name, object_type, status, TO_CHAR(last_ddl_time,'DD/MM/YYYY HH24:MI') last_ddl
FROM   dba_objects
WHERE  object_name IN ('XX_AR_DIF_CBIO_PK','XX_AR_GEN_TRX_PK','XX_AR_R_TRX_PUB_PK')
ORDER  BY object_name, object_type;

PROMPT >>> 2. Columna DIST_CCID en la tabla de lineas del generador (debe existir)
SELECT owner, table_name, column_name, data_type
FROM   dba_tab_columns
WHERE  table_name IN ('XX_AR_CUST_TRX_LINES_ALL','XX_AR_CUST_TRX_LINES')
AND    column_name = 'DIST_CCID';

PROMPT >>> 3. Tablas auxiliares (deben ser temporales, TEMPORARY = Y)
SELECT owner, table_name, temporary, duration
FROM   dba_tables
WHERE  table_name IN ('XX_AUX_COMO_MAS_IMP','XX_AR_AUX_LINES');

PROMPT >>> 4. Otros usos de p_genera_dist en la base (antecedente de uso de distribuciones por API)
SELECT owner, name, type, line, TRIM(text) texto
FROM   dba_source
WHERE  UPPER(text) LIKE '%GENERA_DIST%'
AND    owner IN ('APPS','BOLINF')
ORDER  BY owner, name, type, line;

PROMPT >>> 5. Memo de dif. de cambio (uso DIFCAM) y su cuenta de ingreso (respaldo si la factura no tiene REV)
SELECT a.memo_line_id, a.org_id, t.name memo, a.gl_id_rev, k.concatenated_segments cuenta_rev, a.end_date
FROM   ar_memo_lines_all_b a, ar_memo_lines_all_tl t, ar_memo_lines_all_b_dfv b, gl_code_combinations_kfv k
WHERE  a.rowid = b.row_id
AND    b.xx_ar_uso = 'DIFCAM'
AND    t.memo_line_id = a.memo_line_id AND t.org_id = a.org_id AND t.language = USERENV('LANG')
AND    k.code_combination_id(+) = a.gl_id_rev;

PROMPT >>> 6. ND/NC del Excel y su lote (ATTRIBUTE4 / ATTRIBUTE9 de AR_BATCHES_ALL)
SELECT t.trx_number, t.customer_trx_id, b.batch_id, b.name lote, b.attribute4, b.attribute9
FROM   ra_customer_trx_all t, ar_batches_all b
WHERE  t.org_id = 83
AND    t.trx_number IN ('A-0059-00037422','A-0059-00035747')
AND    b.org_id = 83
AND   (b.attribute4 = TO_CHAR(t.customer_trx_id) OR b.attribute9 = TO_CHAR(t.customer_trx_id));

PROMPT >>> 7. Distribuciones actuales de esas ND/NC (como sale hoy)
SELECT t.trx_number, g.account_class, k.concatenated_segments cuenta, SUM(g.amount) importe
FROM   ra_customer_trx_all t, ra_cust_trx_line_gl_dist_all g, gl_code_combinations_kfv k
WHERE  t.org_id = 83
AND    t.trx_number IN ('A-0059-00037422','A-0059-00035747')
AND    g.customer_trx_id = t.customer_trx_id
AND    g.account_set_flag = 'N'
AND    k.code_combination_id = g.code_combination_id
GROUP  BY t.trx_number, g.account_class, k.concatenated_segments
ORDER  BY t.trx_number, g.account_class, k.concatenated_segments;

PROMPT >>> 8. SIMULACION con la logica nueva para los lotes del Excel (comparar contra columna "asiento" del Excel)
WITH lote AS (
  SELECT b.batch_id
  FROM   ra_customer_trx_all t, ar_batches_all b
  WHERE  t.org_id = 83
  AND    t.trx_number IN ('A-0059-00037422','A-0059-00035747')
  AND    b.org_id = 83
  AND   (b.attribute4 = TO_CHAR(t.customer_trx_id) OR b.attribute9 = TO_CHAR(t.customer_trx_id))
), apl AS (
  SELECT v.batch_id, v.customer_trx_id, v.trx_number, v.exchange_gain_loss
  FROM   xx_ar_trans_to_apply_v v
  WHERE  v.batch_id IN (SELECT batch_id FROM lote)
  AND    v.currency_code != v.receipt_currency_code
  AND    v.exchange_gain_loss != 0
), iva AS (
  SELECT l.customer_trx_id, MIN(l.tax_rate) tax_rate
  FROM   ra_customer_trx_lines_all l, ar_vat_tax t, jl_zz_ar_tx_categry_v cat
  WHERE  l.customer_trx_id IN (SELECT customer_trx_id FROM apl)
  AND    l.line_type = 'TAX'
  AND    l.vat_tax_id = t.vat_tax_id
  AND    NVL(l.extended_amount,0) <> 0
  AND    t.tax_type = 'VAT'
  AND    NVL(t.global_attribute1,-1) = cat.tax_category_id
  AND    cat.tax_category = 'VAT'
  GROUP  BY l.customer_trx_id
), d AS (
  SELECT g.customer_trx_id, g.code_combination_id, SUM(g.amount) amt,
         SUM(SUM(g.amount)) OVER (PARTITION BY g.customer_trx_id) tot
  FROM   ra_cust_trx_line_gl_dist_all g
  WHERE  g.account_class = 'REV'
  AND    g.account_set_flag = 'N'
  AND    g.customer_trx_id IN (SELECT customer_trx_id FROM apl)
  GROUP  BY g.customer_trx_id, g.code_combination_id
  HAVING SUM(g.amount) <> 0
), x AS (
  SELECT a.batch_id, SIGN(a.exchange_gain_loss) signo, NVL(i.tax_rate,0) tax_rate,
         d.code_combination_id ccid,
         a.exchange_gain_loss * NVL(d.amt / NULLIF(d.tot,0), 1) bruto
  FROM   apl a, iva i, d
  WHERE  i.customer_trx_id(+) = a.customer_trx_id
  AND    d.customer_trx_id(+) = a.customer_trx_id
)
SELECT x.batch_id, DECODE(x.signo,1,'ND','NC') tipo, x.tax_rate,
       NVL(k.concatenated_segments,'(memo DIFCAM)') cuenta_ingreso,
       ROUND(SUM(x.bruto),2) bruto,
       ROUND(SUM(x.bruto)*100/(100+x.tax_rate),2) neto_linea,
       ROUND(SUM(x.bruto)*x.tax_rate/(100+x.tax_rate),2) iva_linea
FROM   x, gl_code_combinations_kfv k
WHERE  k.code_combination_id(+) = x.ccid
GROUP  BY x.batch_id, x.signo, x.tax_rate, k.concatenated_segments
ORDER  BY x.batch_id, x.signo DESC, x.tax_rate, k.concatenated_segments;

PROMPT ===== FIN =====
SPOOL OFF
