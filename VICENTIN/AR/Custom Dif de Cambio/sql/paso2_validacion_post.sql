-- paso2_validacion_post.sql
-- Custom Dif. de Cambio -> cuentas de ingreso de las facturas aplicadas (Vicentin, org 83)
-- Correr en TAAA1I con F5 (Ejecutar secuencia de comandos) en TOAD.
-- Correr despues de generar ND/NC desde la custom en TEST. Muestra las ND/NC DIF CBIO de los ultimos 3 dias.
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
SPOOL "D:\soporte_ebs\VICENTIN\AR\Custom Dif de Cambio\salidas\paso2_validacion_post.txt"

BEGIN
  dbms_session.set_nls('NLS_TERRITORY','"ARGENTINA"');
  dbms_session.set_nls('NLS_LANGUAGE','"LATIN AMERICAN SPANISH"');
  mo_global.set_policy_context('S', 83);
END;
/

PROMPT >>> 1. ND/NC por dif. de cambio generadas en los ultimos 3 dias
SELECT t.customer_trx_id, t.trx_number, ty.name tipo, TO_CHAR(t.creation_date,'DD/MM/YYYY HH24:MI') creado,
       t.complete_flag, t.invoice_currency_code
FROM   ra_customer_trx_all t, ra_cust_trx_types_all ty
WHERE  t.org_id = 83
AND    ty.cust_trx_type_id = t.cust_trx_type_id AND ty.org_id = t.org_id
AND    ty.name IN ('ND DIF CBIO','NC DIF CBIO')
AND    t.creation_date >= TRUNC(SYSDATE) - 3
ORDER  BY t.creation_date DESC;

PROMPT >>> 2. Lineas generadas (una LINE + TAX por alicuota y cuenta)
SELECT t.trx_number, l.line_number, l.line_type, l.extended_amount, l.tax_rate, SUBSTR(l.description,1,80) descripcion
FROM   ra_customer_trx_all t, ra_cust_trx_types_all ty, ra_customer_trx_lines_all l
WHERE  t.org_id = 83
AND    ty.cust_trx_type_id = t.cust_trx_type_id AND ty.org_id = t.org_id
AND    ty.name IN ('ND DIF CBIO','NC DIF CBIO')
AND    t.creation_date >= TRUNC(SYSDATE) - 3
AND    l.customer_trx_id = t.customer_trx_id
ORDER  BY t.trx_number, l.customer_trx_line_id;

PROMPT >>> 3. Distribuciones por clase y cuenta (REV debe ir a las cuentas de ingreso de las facturas)
SELECT t.trx_number, g.account_class, k.concatenated_segments cuenta, SUM(g.amount) importe, SUM(g.acctd_amount) importe_func
FROM   ra_customer_trx_all t, ra_cust_trx_types_all ty, ra_cust_trx_line_gl_dist_all g, gl_code_combinations_kfv k
WHERE  t.org_id = 83
AND    ty.cust_trx_type_id = t.cust_trx_type_id AND ty.org_id = t.org_id
AND    ty.name IN ('ND DIF CBIO','NC DIF CBIO')
AND    t.creation_date >= TRUNC(SYSDATE) - 3
AND    g.customer_trx_id = t.customer_trx_id
AND    g.account_set_flag = 'N'
AND    k.code_combination_id = g.code_combination_id
GROUP  BY t.trx_number, g.account_class, k.concatenated_segments
ORDER  BY t.trx_number, g.account_class, k.concatenated_segments;

PROMPT >>> 4. Cuadre: REC = REV + TAX por comprobante (diferencia debe ser 0)
SELECT t.trx_number,
       SUM(DECODE(g.account_class,'REC',g.amount,0)) rec,
       SUM(DECODE(g.account_class,'REV',g.amount,0)) rev,
       SUM(DECODE(g.account_class,'TAX',g.amount,0)) tax,
       SUM(DECODE(g.account_class,'REC',g.amount,0)) - SUM(DECODE(g.account_class,'REV',g.amount,'TAX',g.amount,0)) diferencia
FROM   ra_customer_trx_all t, ra_cust_trx_types_all ty, ra_cust_trx_line_gl_dist_all g
WHERE  t.org_id = 83
AND    ty.cust_trx_type_id = t.cust_trx_type_id AND ty.org_id = t.org_id
AND    ty.name IN ('ND DIF CBIO','NC DIF CBIO')
AND    t.creation_date >= TRUNC(SYSDATE) - 3
AND    g.customer_trx_id = t.customer_trx_id
AND    g.account_set_flag = 'N'
GROUP  BY t.trx_number
ORDER  BY t.trx_number;

PROMPT >>> 5. Lineas del generador (XX_AR_CUST_TRX_LINES_ALL) con DIST_CCID de los ultimos 3 dias (puede venir vacio si build_trx depura el repositorio)
SELECT l.trx_sequence, l.line_sequence, l.line_type, l.extended_amount, l.tax_rate, l.dist_ccid,
       k.concatenated_segments cuenta, l.status
FROM   xx_ar_cust_trx_lines_all l, gl_code_combinations_kfv k
WHERE  l.creation_date >= TRUNC(SYSDATE) - 3
AND    k.code_combination_id(+) = l.dist_ccid
ORDER  BY l.trx_sequence, l.line_sequence;

PROMPT >>> 6. Ajuste generado (solo lotes sin "aplica factura primero")
SELECT t.trx_number, a.adjustment_number, a.amount, a.status, k.concatenated_segments cuenta_actividad
FROM   ra_customer_trx_all t, ra_cust_trx_types_all ty, ar_adjustments_all a, gl_code_combinations_kfv k
WHERE  t.org_id = 83
AND    ty.cust_trx_type_id = t.cust_trx_type_id AND ty.org_id = t.org_id
AND    ty.name IN ('ND DIF CBIO','NC DIF CBIO')
AND    t.creation_date >= TRUNC(SYSDATE) - 3
AND    a.customer_trx_id = t.customer_trx_id
AND    k.code_combination_id(+) = a.code_combination_id;

PROMPT ===== FIN =====
SPOOL OFF
