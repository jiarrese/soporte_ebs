-- Diagnostico paso 5: de donde salen las lineas extra de la ND por reversion (org 824)
-- Ejecutar con F5 en TOAD. Salida: diag_reversion_6045529_paso5.txt
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET LINESIZE 400
SET PAGESIZE 500
WHENEVER SQLERROR CONTINUE
SPOOL "D:\soporte_ebs\BUYANOR\AR\Error al revertir cheque\diag_reversion_6045529_paso5.txt"

COLUMN descripcion FORMAT A45
COLUMN memo_line   FORMAT A30
COLUMN impuesto    FORMAT A25
COLUMN cta         FORMAT A32

PROMPT >>> 1. Lineas de la ND OK X-9999-00002548 (descripcion, memo line, impuesto, cuenta)
SELECT l.customer_trx_line_id, l.line_number, l.line_type, l.description descripcion,
       l.extended_amount, l.link_to_cust_trx_line_id,
       (SELECT ml.name FROM ar_memo_lines_all_tl ml WHERE ml.memo_line_id = l.memo_line_id AND ml.language = USERENV('LANG') AND ROWNUM = 1) memo_line,
       l.vat_tax_id, l.tax_rate, l.global_attribute_category, l.interface_line_context,
       l.created_by, l.creation_date,
       (SELECT k.concatenated_segments FROM ra_cust_trx_line_gl_dist_all g, gl_code_combinations_kfv k
         WHERE g.customer_trx_line_id = l.customer_trx_line_id AND k.code_combination_id = g.code_combination_id AND ROWNUM = 1) cta
FROM   ra_customer_trx_all ct, ra_customer_trx_lines_all l
WHERE  ct.org_id = 824 AND ct.trx_number = 'X-9999-00002548'
AND    l.customer_trx_id = ct.customer_trx_id
ORDER  BY l.customer_trx_line_id;

PROMPT >>> 2. Cabecera de la ND OK (programa / usuario que la creo, contexto)
SELECT ct.trx_number, ct.created_by, u.user_name, ct.program_id, ct.request_id,
       ct.interface_header_context, ct.global_attribute_category, ct.attribute_category,
       ct.bill_to_site_use_id, ct.primary_salesrep_id
FROM   ra_customer_trx_all ct, fnd_user u
WHERE  ct.org_id = 824 AND ct.trx_number = 'X-9999-00002548'
AND    u.user_id = ct.created_by;

PROMPT >>> 3. Origen ND X-9999 IMP (numeracion, contexto, flags)
SELECT bs.batch_source_id, bs.name, bs.batch_source_type, bs.status, bs.auto_trx_numbering_flag,
       bs.last_batch_num, bs.global_attribute_category, bs.global_attribute1, bs.global_attribute2,
       bs.global_attribute3, bs.global_attribute4
FROM   ra_batch_sources_all bs
WHERE  bs.org_id = 824 AND bs.name = 'ND X-9999 IMP';

PROMPT >>> 4. Triggers no estandar sobre tablas que toca la reversion
SELECT t.owner, t.trigger_name, t.table_name, t.status, t.triggering_event
FROM   all_triggers t
WHERE  t.table_name IN ('AR_CASH_RECEIPTS_ALL','AR_CASH_RECEIPT_HISTORY_ALL','RA_CUSTOMER_TRX_ALL',
                        'RA_CUSTOMER_TRX_LINES_ALL','RA_CUST_TRX_LINE_GL_DIST_ALL','AR_RECEIVABLE_APPLICATIONS_ALL',
                        'AR_PAYMENT_SCHEDULES_ALL')
AND   (t.trigger_name LIKE 'XX%' OR t.owner NOT IN ('AR','APPS','JL','JG','ZX'))
ORDER  BY t.table_name, t.trigger_name;

PROMPT ===== FIN =====
SPOOL OFF
