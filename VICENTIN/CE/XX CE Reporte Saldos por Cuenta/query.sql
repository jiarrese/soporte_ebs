select *
from ce_bank_accounts
where bank_account_name like '%GUADA%'

SELECT *
FROM (
-- R E C I B O S 
SELECT --NVL(TO_CHAR(ab.name,999999999),' ') recibo,
             NVL(ab.name,' ') recibo,
              cob.receipt_number, --TO_CHAR(to_number(cob.receipt_number),9999999999) comp,
--              NVL(TO_CHAR(cob.pay_from_customer,'999999999'),' ') cliente_proveedor,       
              NVL(substr(cli.customer_name,1,26),'Miscelaneo') razon_social,
	cli.orig_system_reference cuit,
--              TO_CHAR(cob.amount,'999G999G990D00') importe,
--              TO_CHAR(decode(cob.currency_code, :CP_MONEDA_CTA, cob.amount, cob.amount*nvl(cob.exchange_rate,1)), '999G999G990D00') importe,
              TO_CHAR(decode(cob.currency_code, :CP_MONEDA_CTA, cob.amount,  (bolinf.xx_ap_ar_imp_cta_unif_pk.aplicar_o_no_exch_rate (nvl(cob.exchange_rate,1), nvl(cob.amount,0), trunc(cob.creation_date))))   , '999G999G990D00') importe,
              'AR' origen,
--              TRUNC(cob.creation_date) fecha,                                              31/08/2018
--              TO_CHAR(cob.creation_date,'DD/MM/RR') fecha_print,           31/08/2018
              TRUNC(cob.receipt_date) fecha,
              TO_CHAR(cob.receipt_date,'DD/MM/RR') fecha_print,
              'AR' || TO_CHAR(ab.batch_id) as origen_id,
              nvl(met.name,' ') as metodo_cobro
FROM ar_cash_receipts_ALL cob LEFT OUTER JOIN ar_receipt_methods met ON cob.receipt_method_id=met.receipt_method_id,
            XX_RA_CUSTOMERS cli,
            ar_cash_receipt_history_ALL acrh,
            ar_batches_ALL ab
WHERE cob.remit_bank_acct_use_id=:P_CUENTA_BANCARIA
              AND cob.receipt_date>=:P_FECHA_DESDE
              AND cob.receipt_date<=:P_FECHA_HASTA
              AND cob.pay_from_customer=cli.customer_id
              AND cob.cash_receipt_id = acrh.cash_receipt_id
              AND acrh.batch_id = ab.batch_id
              AND (acrh.status like '%CONFIRMED%' or acrh.status like '%CLEARED%' or acrh.status like '%REMITTED%')
              AND acrh.current_record_flag='Y'
              AND cob.cash_receipt_id <> 3797580 --Esto se pone asi por pedido expreso del cliente
UNION
-- P A G O S
SELECT TO_CHAR(nvl(pag.doc_sequence_value,0),999999999),
               TO_CHAR(pag.check_number,9999999999),
               --TO_CHAR(pag.vendor_id,'999999999'),
               substr(pro.vendor_name,1,26),
	pro.segment1 cuit,
--               TO_CHAR(pag.amount*(-1),'999G999G990D00'),
--               TO_CHAR(decode(pag.currency_code,:CP_MONEDA_CTA,(pag.amount*(-1)),(pag.amount*(-1)*nvl(pag.exchange_rate,1))),'999G999G990D00'),
               TO_CHAR(decode(pag.currency_code,:CP_MONEDA_CTA,(pag.amount*(-1)),   (bolinf.xx_ap_ar_imp_cta_unif_pk.aplicar_o_no_exch_rate (nvl(pag.exchange_rate,1), nvl(pag.amount*(-1),0), trunc(pag.creation_date))))    ,'999G999G990D00'),
               'AP' origen,
               TRUNC(pag.creation_date),
               TO_CHAR(pag.creation_date,'DD/MM/RR'),
               'AP' || TO_CHAR(pag.check_id) as origen_id,
               ' '
FROM ap_checks_ALL pag,
            po_vendors pro
WHERE pag.ce_bank_acct_use_id=:P_CUENTA_BANCARIA
               AND pag.check_date>=:P_FECHA_DESDE
               AND pag.check_date<=:P_FECHA_HASTA
               AND pag.vendor_id=pro.vendor_id
               AND pag.status_lookup_code NOT LIKE 'VOID%'  --cheques anulados
UNION
---- R E C I B O S     M I S C L A N E O S
SELECT ' ',          
              cob.receipt_number, 
              -- TO_CHAR(cob.pay_from_customer,'999999999999'),       
              'Miscelaneo',
	'cuit' cuit,
              --TO_CHAR(cob.amount,'999G999G990D00'),
              --TO_CHAR(decode(cob.currency_code, :CP_MONEDA_CTA, cob.amount, cob.amount*nvl(cob.exchange_rate,1)), '999G999G990D00') ,
              TO_CHAR(decode(cob.currency_code, :CP_MONEDA_CTA, cob.amount,  (bolinf.xx_ap_ar_imp_cta_unif_pk.aplicar_o_no_exch_rate (nvl(cob.exchange_rate,1), nvl(cob.amount,0), trunc(cob.creation_date))))   , '999G999G990D00'),
              'AR',
              cob.creation_date,
              TO_CHAR(cob.creation_date,'DD/MM/RR') ,
               NULL as origen_id,
               ' '
FROM ar_cash_receipts_ALL cob  
           ,ar_cash_receipt_history_ALL acrh
WHERE cob.receipt_date>=:P_FECHA_DESDE
               AND cob.receipt_date<=:P_FECHA_HASTA
               AND cob.type like 'MISC%'
               AND acrh.current_record_flag='Y'
               AND (acrh.status like '%CONFIRMED%' or acrh.status like '%CLEARED%' or acrh.status like '%REMITTED%')
               AND cob.remit_bank_acct_use_id=:P_CUENTA_BANCARIA
               AND cob.cash_receipt_id=acrh.cash_receipt_id
UNION
---- V A C I O
SELECT ' ',          
              ' ', 
              ' ',       
              ' ',
              ' ',
              ' ',
              TO_DATE('2006/01/01','YYYY/MM/DD'),
              ' ' ,
               NULL as origen_id,
              ' ' 
FROM DUAL
)
ORDER BY fecha, recibo



SELECT *
FROM ar_cash_receipt_history_ALL
WHERE CASH_RECEIPT_ID   = 10311211


SELECT *
FROM FND_CONCURRENT_REQUESTS
WHERE REQUEST_ID  =132621213

SELECT *
FROM FND_RESPONSIBILITY
WHERE RESPONSIBILITY_ID = 50265



SELECT *
FROM (
-- R E C I B O S 
SELECT --NVL(TO_CHAR(ab.name,999999999),' ') recibo,
             NVL(ab.name,' ') recibo,
              cob.receipt_number, --TO_CHAR(to_number(cob.receipt_number),9999999999) comp,
--              NVL(TO_CHAR(cob.pay_from_customer,'999999999'),' ') cliente_proveedor,       
              NVL(substr(cli.customer_name,1,26),'Miscelaneo') razon_social,
	cli.orig_system_reference cuit,
--              TO_CHAR(cob.amount,'999G999G990D00') importe,
--              TO_CHAR(decode(cob.currency_code, :CP_MONEDA_CTA, cob.amount, cob.amount*nvl(cob.exchange_rate,1)), '999G999G990D00') importe,
              TO_CHAR(decode(cob.currency_code, :CP_MONEDA_CTA, cob.amount,  (bolinf.xx_ap_ar_imp_cta_unif_pk.aplicar_o_no_exch_rate (nvl(cob.exchange_rate,1), nvl(cob.amount,0), trunc(cob.creation_date))))   , '999G999G990D00') importe,
              'AR' origen,
--              TRUNC(cob.creation_date) fecha,                                              31/08/2018
--              TO_CHAR(cob.creation_date,'DD/MM/RR') fecha_print,           31/08/2018
              TRUNC(cob.receipt_date) fecha,
              TO_CHAR(cob.receipt_date,'DD/MM/RR') fecha_print,
              'AR' || TO_CHAR(ab.batch_id) as origen_id,
              nvl(met.name,' ') as metodo_cobro
FROM ar_cash_receipts_ALL cob LEFT OUTER JOIN ar_receipt_methods met ON cob.receipt_method_id=met.receipt_method_id,
            XX_RA_CUSTOMERS cli,
            ar_cash_receipt_history_ALL acrh,
            ar_batches_ALL ab
WHERE cob.remit_bank_acct_use_id=:P_CUENTA_BANCARIA
              AND cob.receipt_date>=:P_FECHA_DESDE
              AND cob.receipt_date<=:P_FECHA_HASTA
              AND cob.pay_from_customer=cli.customer_id
              AND cob.cash_receipt_id = acrh.cash_receipt_id
              AND acrh.batch_id = ab.batch_id
              AND (acrh.status like '%CONFIRMED%' or acrh.status like '%CLEARED%' or acrh.status like '%REMITTED%')
              AND acrh.current_record_flag='Y'
              AND cob.cash_receipt_id <> 3797580 --Esto se pone asi por pedido expreso del cliente
UNION
-- P A G O S
SELECT TO_CHAR(nvl(pag.doc_sequence_value,0),999999999),
               TO_CHAR(pag.check_number,9999999999),
               --TO_CHAR(pag.vendor_id,'999999999'),
               substr(pro.vendor_name,1,26),
	pro.segment1 cuit,
--               TO_CHAR(pag.amount*(-1),'999G999G990D00'),
--               TO_CHAR(decode(pag.currency_code,:CP_MONEDA_CTA,(pag.amount*(-1)),(pag.amount*(-1)*nvl(pag.exchange_rate,1))),'999G999G990D00'),
               TO_CHAR(decode(pag.currency_code,:CP_MONEDA_CTA,(pag.amount*(-1)),   (bolinf.xx_ap_ar_imp_cta_unif_pk.aplicar_o_no_exch_rate (nvl(pag.exchange_rate,1), nvl(pag.amount*(-1),0), trunc(pag.creation_date))))    ,'999G999G990D00'),
               'AP' origen,
               TRUNC(pag.creation_date),
               TO_CHAR(pag.creation_date,'DD/MM/RR'),
               'AP' || TO_CHAR(pag.check_id) as origen_id,
               ' '
FROM ap_checks_ALL pag,
            po_vendors pro
WHERE pag.ce_bank_acct_use_id=:P_CUENTA_BANCARIA
               AND pag.check_date>=:P_FECHA_DESDE
               AND pag.check_date<=:P_FECHA_HASTA
               AND pag.vendor_id=pro.vendor_id
               AND pag.status_lookup_code NOT LIKE 'VOID%'  --cheques anulados
UNION
---- R E C I B O S     M I S C L A N E O S
SELECT ' ',          
              cob.receipt_number, 
              -- TO_CHAR(cob.pay_from_customer,'999999999999'),       
              'Miscelaneo',
	'cuit' cuit,
              --TO_CHAR(cob.amount,'999G999G990D00'),
              --TO_CHAR(decode(cob.currency_code, :CP_MONEDA_CTA, cob.amount, cob.amount*nvl(cob.exchange_rate,1)), '999G999G990D00') ,
              TO_CHAR(decode(cob.currency_code, :CP_MONEDA_CTA, cob.amount,  (bolinf.xx_ap_ar_imp_cta_unif_pk.aplicar_o_no_exch_rate (nvl(cob.exchange_rate,1), nvl(cob.amount,0), trunc(cob.creation_date))))   , '999G999G990D00'),
              'AR',
              cob.creation_date,
              TO_CHAR(cob.creation_date,'DD/MM/RR') ,
               NULL as origen_id,
               ' '
FROM ar_cash_receipts_ALL cob  
           ,ar_cash_receipt_history_ALL acrh
WHERE cob.receipt_date>=:P_FECHA_DESDE
               AND cob.receipt_date<=:P_FECHA_HASTA
               AND cob.type like 'MISC%'
               AND acrh.current_record_flag='Y'
               AND (acrh.status like '%CONFIRMED%' or acrh.status like '%CLEARED%' or acrh.status like '%REMITTED%')
               AND cob.remit_bank_acct_use_id=:P_CUENTA_BANCARIA
               AND cob.cash_receipt_id=acrh.cash_receipt_id
UNION
---- V A C I O
SELECT ' ',          
              ' ', 
              ' ',       
              ' ',
              ' ',
              ' ',
              TO_DATE('2006/01/01','YYYY/MM/DD'),
              ' ' ,
               NULL as origen_id,
              ' ' 
FROM DUAL
)
ORDER BY fecha, recibo


SELECT 'AR' || TO_CHAR(hist.batch_id) as id_origen
              ,fact.trx_number AS factura
FROM ar_cash_receipts_ALL cob,
            XX_RA_CUSTOMERS cli,
            ar_cash_receipt_history_ALL acrh,
            ar_batches_ALL rec,
            ar_cash_receipt_history_ALL hist, 
            ar_receivable_applications_ALL apl,
            ra_customer_trx_ALL fact			
WHERE cob.remit_bank_acct_use_id=:P_CUENTA_BANCARIA
              AND cob.receipt_date>=:P_FECHA_DESDE
              AND cob.receipt_date<=:P_FECHA_HASTA
              AND cob.pay_from_customer=cli.customer_id
              AND cob.cash_receipt_id = acrh.cash_receipt_id
              AND acrh.batch_id = rec.batch_id
              AND (acrh.status like '%CONFIRMED%' or acrh.status like '%CLEARED%' or acrh.status like '%REMITTED%')
              AND acrh.current_record_flag='Y'
              AND rec.batch_id = hist.batch_id
              AND hist.first_posted_record_flag='Y' 
              AND hist.cash_receipt_id=apl.cash_receipt_id
              AND apl.applied_customer_trx_id=fact.customer_trx_id
              AND cob.cash_receipt_id <> 3797580 --Esto se pone asi por pedido expreso del cliente
UNION
SELECT 'AP' || TO_CHAR(pag.check_id) as id_origen
               ,fact.invoice_num  AS factura
FROM ap_checks pag,
            po_vendors pro,
            ap_invoice_payments_v fact
WHERE pag.ce_bank_acct_use_id=:P_CUENTA_BANCARIA
               AND pag.check_date>=:P_FECHA_DESDE
               AND pag.check_date<=:P_FECHA_HASTA
               AND pag.vendor_id=pro.vendor_id
               AND pag.status_lookup_code NOT LIKE 'VOID%'  --cheques anulados
               AND pag.check_id=fact.check_id



SELECT TO_CHAR(NVL(SUM(imp_num),0),'999G999G990D00') saldo_inicial
FROM
(
SELECT importe imp_num
FROM (
-- R E C I B O S
SELECT 
             NVL(ab.name,' ') recibo,
--              cob.amount importe,
--              decode(cob.currency_code, :CP_MONEDA_CTA, cob.amount, cob.amount*nvl(cob.exchange_rate,1)) importe,
              decode(cob.currency_code, :CP_MONEDA_CTA, cob.amount,  (bolinf.xx_ap_ar_imp_cta_unif_pk.aplicar_o_no_exch_rate (nvl(cob.exchange_rate,1), nvl(cob.amount,0), trunc(cob.creation_date)))) importe,
              cob.creation_date as fecha
FROM ar_cash_receipts_ALL cob,
            XX_RA_CUSTOMERS cli,
            ar_cash_receipt_history_ALL acrh,
            ar_batches_ALL ab
WHERE cob.remit_bank_acct_use_id=:P_CUENTA_BANCARIA
              AND cob.receipt_date<:P_FECHA_DESDE
              AND cob.pay_from_customer=cli.customer_id
              AND cob.cash_receipt_id = acrh.cash_receipt_id
              AND acrh.batch_id = ab.batch_id
              AND (acrh.status like '%CONFIRMED%' or acrh.status like '%CLEARED%' or acrh.status like '%REMITTED%')
              AND acrh.current_record_flag='Y'
              AND cob.cash_receipt_id <> 3797580 --Esto se pone asi por pedido expreso del cliente
UNION
-- P A G O S
SELECT 
               TO_CHAR(nvl(pag.doc_sequence_value,0),999999),
--               (pag.amount*(-1)),
--               decode(pag.currency_code,:CP_MONEDA_CTA,(pag.amount*(-1)),(pag.amount*(-1)*nvl(pag.exchange_rate,1))),
               decode(pag.currency_code,:CP_MONEDA_CTA,(pag.amount*(-1)),   (bolinf.xx_ap_ar_imp_cta_unif_pk.aplicar_o_no_exch_rate (nvl(pag.exchange_rate,1), nvl(pag.amount*(-1),0), trunc(pag.creation_date)))),
               pag.creation_date
FROM ap_checks_ALL pag,
            po_vendors pro
WHERE pag.ce_bank_acct_use_id=:P_CUENTA_BANCARIA
               AND pag.check_date<:P_FECHA_DESDE
               AND pag.vendor_id=pro.vendor_id
               AND pag.status_lookup_code NOT LIKE 'VOID%'  --cheques anulados
UNION
---- R E C I B O S     M I S C L A N E O S
SELECT 
              ' ',
--              cob.amount,
--              decode(cob.currency_code, :CP_MONEDA_CTA, cob.amount, cob.amount*nvl(cob.exchange_rate,1)),
                decode(cob.currency_code, :CP_MONEDA_CTA, cob.amount,  (bolinf.xx_ap_ar_imp_cta_unif_pk.aplicar_o_no_exch_rate (nvl(cob.exchange_rate,1), nvl(cob.amount,0), trunc(cob.creation_date)))),
              cob.creation_date
FROM ar_cash_receipts_ALL cob  
           ,ar_cash_receipt_history_ALL acrh
WHERE cob.receipt_date<:P_FECHA_DESDE
               AND   cob.type like 'MISC%'
               AND   acrh.current_record_flag='Y'
               AND (acrh.status like '%CONFIRMED%' or acrh.status like '%CLEARED%' or acrh.status like '%REMITTED%')
               AND cob.remit_bank_acct_use_id=:P_CUENTA_BANCARIA
               AND cob.cash_receipt_id=acrh.cash_receipt_id
)
ORDER BY fecha, recibo
)



SELECT TO_CHAR(NVL(SUM(imp_num),0),'999G999G990D00') saldo_final
FROM
(
SELECT importe imp_num
FROM (
-- R E C I B O S
SELECT
             NVL(ab.name,' ') recibo,
--              cob.amount importe,
--              decode(cob.currency_code, :CP_MONEDA_CTA, cob.amount, cob.amount*nvl(cob.exchange_rate,1)) importe,
              decode(cob.currency_code, :CP_MONEDA_CTA, cob.amount,  (bolinf.xx_ap_ar_imp_cta_unif_pk.aplicar_o_no_exch_rate (nvl(cob.exchange_rate,1), nvl(cob.amount,0), trunc(cob.creation_date)))) importe,
              cob.creation_date as fecha
FROM ar_cash_receipts_ALL cob,
            XX_RA_CUSTOMERS cli,
            ar_cash_receipt_history_ALL acrh,
            ar_batches_ALL ab
WHERE cob.remit_bank_acct_use_id=:P_CUENTA_BANCARIA
              AND cob.receipt_date<=:P_FECHA_HASTA
              AND cob.pay_from_customer=cli.customer_id
              AND cob.cash_receipt_id = acrh.cash_receipt_id
              AND acrh.batch_id = ab.batch_id
              AND (acrh.status like '%CONFIRMED%' or acrh.status like '%CLEARED%' or acrh.status like '%REMITTED%')
              AND acrh.current_record_flag='Y'
              AND cob.cash_receipt_id <> 3797580 --Esto se pone asi por pedido expreso del cliente
UNION
-- P A G O S
SELECT 
               TO_CHAR(nvl(pag.doc_sequence_value,0),999999),
--               (pag.amount*(-1)),
--               decode(pag.currency_code,:CP_MONEDA_CTA,(pag.amount*(-1)),(pag.amount*(-1)*nvl(pag.exchange_rate,1))),
               decode(pag.currency_code,:CP_MONEDA_CTA,(pag.amount*(-1)),   (bolinf.xx_ap_ar_imp_cta_unif_pk.aplicar_o_no_exch_rate (nvl(pag.exchange_rate,1), nvl(pag.amount*(-1),0), trunc(pag.creation_date)))),
               pag.creation_date
FROM ap_checks_ALL pag,
            po_vendors pro
WHERE pag.ce_bank_acct_use_id=:P_CUENTA_BANCARIA
               AND pag.check_date<=:P_FECHA_HASTA
               AND pag.vendor_id=pro.vendor_id
               AND pag.status_lookup_code NOT LIKE 'VOID%'  --cheques anulados
UNION
---- R E C I B O S     M I S C L A N E O S
SELECT 
              ' ',          
--              cob.amount,
--              decode(cob.currency_code, :CP_MONEDA_CTA, cob.amount, cob.amount*nvl(cob.exchange_rate,1)),
                decode(cob.currency_code, :CP_MONEDA_CTA, cob.amount,  (bolinf.xx_ap_ar_imp_cta_unif_pk.aplicar_o_no_exch_rate (nvl(cob.exchange_rate,1), nvl(cob.amount,0), trunc(cob.creation_date)))),
              cob.creation_date
FROM ar_cash_receipts_ALL cob  
           ,ar_cash_receipt_history_ALL acrh
WHERE cob.receipt_date<=:P_FECHA_HASTA
               AND   cob.type like 'MISC%'
               AND   acrh.current_record_flag='Y'
               AND (acrh.status like '%CONFIRMED%' or acrh.status like '%CLEARED%' or acrh.status like '%REMITTED%')
               AND cob.remit_bank_acct_use_id=:P_CUENTA_BANCARIA
               AND cob.cash_receipt_id=acrh.cash_receipt_id
)
ORDER BY fecha, recibo
)



SELECT 'AR' || TO_CHAR(hist.batch_id) as id_origen
              ,fact.trx_number AS factura
FROM ar_cash_receipts_ALL cob,
            XX_RA_CUSTOMERS cli,
            ar_cash_receipt_history_ALL acrh,
            ar_batches_ALL rec,
            ar_cash_receipt_history_ALL hist, 
            ar_receivable_applications_ALL apl,
            ra_customer_trx_ALL fact			
WHERE cob.remit_bank_acct_use_id=:P_CUENTA_BANCARIA
              AND cob.receipt_date>=:P_FECHA_DESDE
              AND cob.receipt_date<=:P_FECHA_HASTA
              AND cob.pay_from_customer=cli.customer_id
              AND cob.cash_receipt_id = acrh.cash_receipt_id
              AND acrh.batch_id = rec.batch_id
              AND (acrh.status like '%CONFIRMED%' or acrh.status like '%CLEARED%' or acrh.status like '%REMITTED%')
              AND acrh.current_record_flag='Y'
              AND rec.batch_id = hist.batch_id
              AND hist.first_posted_record_flag='Y' 
              AND hist.cash_receipt_id=apl.cash_receipt_id
              AND apl.applied_customer_trx_id=fact.customer_trx_id
              AND cob.cash_receipt_id <> 3797580 --Esto se pone asi por pedido expreso del cliente
UNION
SELECT 'AP' || TO_CHAR(pag.check_id) as id_origen
               ,fact.invoice_num  AS factura
FROM ap_checks pag,
            po_vendors pro,
            ap_invoice_payments_v fact
WHERE pag.ce_bank_acct_use_id=:P_CUENTA_BANCARIA
               AND pag.check_date>=:P_FECHA_DESDE
               AND pag.check_date<=:P_FECHA_HASTA
               AND pag.vendor_id=pro.vendor_id
               AND pag.status_lookup_code NOT LIKE 'VOID%'  --cheques anulados
               AND pag.check_id=fact.check_id



SELECT 'AR' || TO_CHAR(hist.batch_id) as id_origen
              ,fact.trx_number AS factura
FROM ar_cash_receipts_ALL cob
INNER JOIN XX_RA_CUSTOMERS cli
              ON cob.pay_from_customer = cli.customer_id
INNER JOIN ar_cash_receipt_history_ALL acrh
              ON cob.cash_receipt_id = acrh.cash_receipt_id
             AND acrh.current_record_flag = 'Y'
             AND (acrh.status like '%CONFIRMED%' or acrh.status like '%CLEARED%' or acrh.status like '%REMITTED%')
INNER JOIN ar_batches_ALL rec
              ON acrh.batch_id = rec.batch_id
INNER JOIN ar_cash_receipt_history_ALL hist
              ON rec.batch_id = hist.batch_id
             AND hist.first_posted_record_flag = 'Y'
LEFT JOIN ar_receivable_applications_ALL apl
              ON hist.cash_receipt_id = apl.cash_receipt_id
LEFT JOIN ra_customer_trx_ALL fact
              ON apl.applied_customer_trx_id = fact.customer_trx_id
WHERE cob.remit_bank_acct_use_id = :P_CUENTA_BANCARIA
              AND cob.receipt_date >= :P_FECHA_DESDE
              AND cob.receipt_date <= :P_FECHA_HASTA
              AND cob.cash_receipt_id <> 3797580 --Esto se pone asi por pedido expreso del cliente
              
              
              
SELECT 'AR' || TO_CHAR(hist.batch_id) as id_origen
              ,fact.trx_number AS factura
FROM ar_cash_receipts_ALL cob
INNER JOIN XX_RA_CUSTOMERS cli
              ON cob.pay_from_customer = cli.customer_id
INNER JOIN ar_cash_receipt_history_ALL acrh
              ON cob.cash_receipt_id = acrh.cash_receipt_id
             AND acrh.current_record_flag = 'Y'
             AND (acrh.status like '%CONFIRMED%' or acrh.status like '%CLEARED%' or acrh.status like '%REMITTED%')
INNER JOIN ar_batches_ALL rec
              ON acrh.batch_id = rec.batch_id
INNER JOIN ar_cash_receipt_history_ALL hist
              ON rec.batch_id = hist.batch_id
             AND hist.first_posted_record_flag = 'Y'
LEFT JOIN ar_receivable_applications_ALL apl
              ON hist.cash_receipt_id = apl.cash_receipt_id
LEFT JOIN ra_customer_trx_ALL fact
              ON apl.applied_customer_trx_id = fact.customer_trx_id
WHERE cob.remit_bank_acct_use_id = :P_CUENTA_BANCARIA
              AND cob.receipt_date >= :P_FECHA_DESDE
              AND cob.receipt_date <= :P_FECHA_HASTA
              AND cob.cash_receipt_id <> 3797580 --Esto se pone asi por pedido expreso del cliente
UNION
SELECT 'AP' || TO_CHAR(pag.check_id) as id_origen
               ,fact.invoice_num  AS factura
FROM ap_checks pag,
            po_vendors pro,
            ap_invoice_payments_v fact
WHERE pag.ce_bank_acct_use_id=:P_CUENTA_BANCARIA
               AND pag.check_date>=:P_FECHA_DESDE
               AND pag.check_date<=:P_FECHA_HASTA
               AND pag.vendor_id=pro.vendor_id
               AND pag.status_lookup_code NOT LIKE 'VOID%'  --cheques anulados
               AND pag.check_id=fact.check_id              
               
               
SELECT *
FROM (
-- R E C I B O S 
SELECT --NVL(TO_CHAR(ab.name,999999999),' ') recibo,
             NVL(ab.name,' ') recibo,
              cob.receipt_number, --TO_CHAR(to_number(cob.receipt_number),9999999999) comp,
--              NVL(TO_CHAR(cob.pay_from_customer,'999999999'),' ') cliente_proveedor,       
              NVL(substr(cli.customer_name,1,26),'Miscelaneo') razon_social,
	cli.orig_system_reference cuit,
--              TO_CHAR(cob.amount,'999G999G990D00') importe,
--              TO_CHAR(decode(cob.currency_code, :CP_MONEDA_CTA, cob.amount, cob.amount*nvl(cob.exchange_rate,1)), '999G999G990D00') importe,
              TO_CHAR(decode(cob.currency_code, :CP_MONEDA_CTA, cob.amount,  (bolinf.xx_ap_ar_imp_cta_unif_pk.aplicar_o_no_exch_rate (nvl(cob.exchange_rate,1), nvl(cob.amount,0), trunc(cob.creation_date))))   , '999G999G990D00') importe,
              'AR' origen,
--              TRUNC(cob.creation_date) fecha,                                              31/08/2018
--              TO_CHAR(cob.creation_date,'DD/MM/RR') fecha_print,           31/08/2018
              TRUNC(cob.receipt_date) fecha,
              TO_CHAR(cob.receipt_date,'DD/MM/RR') fecha_print,
              'AR' || TO_CHAR(ab.batch_id) as origen_id,
              nvl(met.name,' ') as metodo_cobro
FROM ar_cash_receipts_ALL cob LEFT OUTER JOIN ar_receipt_methods met ON cob.receipt_method_id=met.receipt_method_id,
            XX_RA_CUSTOMERS cli,
            ar_cash_receipt_history_ALL acrh,
            ar_batches_ALL ab
WHERE cob.remit_bank_acct_use_id=:P_CUENTA_BANCARIA
              AND cob.receipt_date>=:P_FECHA_DESDE
              AND cob.receipt_date<=:P_FECHA_HASTA
              AND cob.pay_from_customer=cli.customer_id
              AND cob.cash_receipt_id = acrh.cash_receipt_id
              AND acrh.batch_id = ab.batch_id
              AND (acrh.status like '%CONFIRMED%' or acrh.status like '%CLEARED%' or acrh.status like '%REMITTED%')
              AND acrh.current_record_flag='Y'
              AND cob.cash_receipt_id <> 3797580 --Esto se pone asi por pedido expreso del cliente
UNION
-- P A G O S
SELECT TO_CHAR(nvl(pag.doc_sequence_value,0),999999999),
               TO_CHAR(pag.check_number,9999999999),
               --TO_CHAR(pag.vendor_id,'999999999'),
               substr(pro.vendor_name,1,26),
	pro.segment1 cuit,
--               TO_CHAR(pag.amount*(-1),'999G999G990D00'),
--               TO_CHAR(decode(pag.currency_code,:CP_MONEDA_CTA,(pag.amount*(-1)),(pag.amount*(-1)*nvl(pag.exchange_rate,1))),'999G999G990D00'),
               TO_CHAR(decode(pag.currency_code,:CP_MONEDA_CTA,(pag.amount*(-1)),   (bolinf.xx_ap_ar_imp_cta_unif_pk.aplicar_o_no_exch_rate (nvl(pag.exchange_rate,1), nvl(pag.amount*(-1),0), trunc(pag.creation_date))))    ,'999G999G990D00'),
               'AP' origen,
               TRUNC(pag.creation_date),
               TO_CHAR(pag.creation_date,'DD/MM/RR'),
               'AP' || TO_CHAR(pag.check_id) as origen_id,
               ' '
FROM ap_checks_ALL pag,
            po_vendors pro
WHERE pag.ce_bank_acct_use_id=:P_CUENTA_BANCARIA
               AND pag.check_date>=:P_FECHA_DESDE
               AND pag.check_date<=:P_FECHA_HASTA
               AND pag.vendor_id=pro.vendor_id
               AND pag.status_lookup_code NOT LIKE 'VOID%'  --cheques anulados
UNION
---- R E C I B O S     M I S C L A N E O S
SELECT ' ',          
              cob.receipt_number, 
              -- TO_CHAR(cob.pay_from_customer,'999999999999'),       
              'Miscelaneo',
	'cuit' cuit,
              --TO_CHAR(cob.amount,'999G999G990D00'),
              --TO_CHAR(decode(cob.currency_code, :CP_MONEDA_CTA, cob.amount, cob.amount*nvl(cob.exchange_rate,1)), '999G999G990D00') ,
              TO_CHAR(decode(cob.currency_code, :CP_MONEDA_CTA, cob.amount,  (bolinf.xx_ap_ar_imp_cta_unif_pk.aplicar_o_no_exch_rate (nvl(cob.exchange_rate,1), nvl(cob.amount,0), trunc(cob.creation_date))))   , '999G999G990D00'),
              'AR',
              cob.creation_date,
              TO_CHAR(cob.creation_date,'DD/MM/RR') ,
               NULL as origen_id,
               ' '
FROM ar_cash_receipts_ALL cob  
           ,ar_cash_receipt_history_ALL acrh
WHERE cob.receipt_date>=:P_FECHA_DESDE
               AND cob.receipt_date<=:P_FECHA_HASTA
               AND cob.type like 'MISC%'
               AND acrh.current_record_flag='Y'
               AND (acrh.status like '%CONFIRMED%' or acrh.status like '%CLEARED%' or acrh.status like '%REMITTED%')
               AND cob.remit_bank_acct_use_id=:P_CUENTA_BANCARIA
               AND cob.cash_receipt_id=acrh.cash_receipt_id
UNION
---- V A C I O
SELECT ' ',          
              ' ', 
              ' ',       
              ' ',
              ' ',
              ' ',
              TO_DATE('2006/01/01','YYYY/MM/DD'),
              ' ' ,
               NULL as origen_id,
              ' ' 
FROM DUAL
)
ORDER BY fecha, recibo               


AR1464806
AR1464807
AR1464808
AR1464813
AR1464816
AR1464867


AR1464806
AR1464807
AR1464808
AR1464813
AR1464816
AR1464867
