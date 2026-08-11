BEGIN
    dbms_session.set_nls ('NLS_TERRITORY', '"ARGENTINA"');
    dbms_session.set_nls ('NLS_LANGUAGE', '"LATIN AMERICAN SPANISH"');
    mo_global.set_policy_context ('S', 824);
--    fnd_global.apps_initialize(6545,56339,7004);  -- AR   
END;


/* Formatted on 24/7/2026 16:01:55 (QP5 v5.318) */
  SELECT SUM (vat_tax_amt) vat_tax_amt,
         customer_trx_id,
         vat_tax_id,
         tax_category,
         tax_code,
         TAX_CODE,
         TIPO_COMP
    FROM (  SELECT (  NVL (
                          SUM (
                              NVL (lines.gross_extended_amount,
                                   NVL (lines.extended_amount, 0))),
                          0)
                    * :exchange_rate)
                       vat_tax_amt,
                   lines.customer_trx_id,
                   vat.vat_tax_id,
                   catg.tax_category,
                   vat.tax_code,
                   NVL (ty.name, 'x')
                       AS tipo_comp
              FROM ra_customer_trx_lines lines,
                   ar_vat_tax         vat,
                   jl_zz_ar_tx_categ  catg,
                   ra_customer_trx_ALL rct,
                   ra_cust_trx_types_ALL ty
             WHERE     lines.customer_trx_id = :customer_trx_id
                   AND rct.customer_trx_id = lines.customer_trx_id
                   AND rct.cust_trx_type_id = ty.cust_trx_type_id
                   AND lines.vat_tax_id = vat.vat_tax_id
                   AND NVL (lines.tax_rate, 0) = :tax_rate
                   AND lines.line_type = 'TAX'
                   AND catg.tax_category_id =
                       DECODE (LTRIM (vat.global_attribute1, '0123456789 '),
                               NULL, TO_NUMBER (vat.global_attribute1),
                               NULL)
                   AND catg.tax_category = 'VAT'
                   AND (       NVL (lines.tax_rate, 0) = 0
                           AND lines.customer_trx_id NOT IN
                                   (SELECT l.customer_trx_id
                                      FROM ra_customer_trx_lines l
                                     WHERE     l.customer_trx_id =
                                               :customer_trx_id
                                           AND l.customer_trx_line_id <>
                                               lines.customer_trx_line_id
                                           AND NVL (l.gross_extended_amount,
                                                    NVL (l.extended_amount, 0)) <>
                                               0
                                           AND l.line_type = 'TAX')
                        OR NVL (lines.tax_rate, 0) <> 0)
                   AND NVL (lines.attribute14, ' ') <> 'EXPORTACION'
                   AND lines.customer_trx_id NOT IN
                           (SELECT e_trx.customer_trx_id
                              FROM ra_customer_trx e_trx, ra_cust_trx_types e_t
                             WHERE     e_trx.customer_trx_id = :customer_trx_id
                                   AND e_trx.cust_trx_type_id =
                                       e_t.cust_trx_type_id
                                   AND NVL (e_t.attribute2, 'No') = 'Ex')
                   AND lines.customer_trx_id NOT IN
                           (SELECT lines.customer_trx_id
                              FROM ra_customer_trx    trx,
                                   ra_customer_trx_lines lines,
                                   ra_cust_trx_types  t
                             WHERE     trx.customer_trx_id =
                                       lines.customer_trx_id
                                   AND trx.cust_trx_type_id = t.cust_trx_type_id
                                   AND lines.line_type = 'LINE'
                                   AND lines.customer_trx_id = :customer_trx_id
                                   AND NVL (lines.gross_extended_amount,
                                            NVL (lines.extended_amount, 0)) <>
                                       0
                                   AND trx.customer_trx_id NOT IN
                                           (SELECT l.customer_trx_id
                                              FROM ra_customer_trx_lines l
                                             WHERE     l.customer_trx_id =
                                                       :customer_trx_id
                                                   AND NVL (l.tax_rate, 0) <> 0
                                                   AND l.line_type = 'TAX')
                                   AND lines.customer_trx_line_id NOT IN
                                           (SELECT l.LINK_TO_CUST_TRX_LINE_ID
                                              FROM ra_customer_trx_lines l
                                             WHERE     l.customer_trx_id =
                                                       :customer_trx_id
                                                   AND NVL (l.tax_rate, 0) <> 0
                                                   AND l.line_type = 'TAX'
                                                   AND l.link_to_cust_trx_line_id =
                                                       lines.customer_trx_line_id)
                                   AND NVL (lines.attribute14, ' ') <>
                                       'EXPORTACION'
                                   AND lines.customer_trx_id NOT IN
                                           (SELECT e_trx.customer_trx_id
                                              FROM ra_customer_trx e_trx,
                                                   ra_cust_trx_types e_t
                                             WHERE     e_trx.customer_trx_id =
                                                       :customer_trx_id
                                                   AND e_trx.cust_trx_type_id =
                                                       e_t.cust_trx_type_id
                                                   AND NVL (e_t.attribute2, 'No') =
                                                       'Ex'))
          GROUP BY lines.customer_trx_id,
                   vat.vat_tax_id,
                   catg.tax_category,
                   vat.tax_code,
                   NVL (ty.name, 'x')
          UNION ALL
            SELECT (  NVL (
                          SUM (
                              NVL (lines.gross_extended_amount,
                                   NVL (lines.extended_amount, 0))),
                          0)
                    * :exchange_rate),
                   lines.customer_trx_id,
                   NULL,
                   NULL,
                   NULL,
                   'X'
              FROM ra_customer_trx_lines lines,
                   ar_vat_tax         vat,
                   jl_zz_ar_tx_categ  catg
             WHERE     lines.customer_trx_id = :customer_trx_id
                   AND lines.vat_tax_id = vat.vat_tax_id
                   AND NVL (vat.tax_class, 'O') = 'O'
                   AND NVL (vat.enabled_flag, 'Y') = 'Y'
                   AND lines.line_type = 'TAX'
                   AND catg.tax_category_id =
                       DECODE (LTRIM (vat.global_attribute1, '0123456789 '),
                               NULL, TO_NUMBER (vat.global_attribute1),
                               NULL)
                   AND catg.tax_category <> 'VAT'
                   AND (   NVL (vat.tax_rate, 0) <> 0
                        OR lines.customer_trx_id = 2755738)
                   AND lines.customer_trx_id NOT IN
                           (SELECT lines.customer_trx_id
                              FROM ra_customer_trx_lines lines,
                                   ar_vat_tax         vat,
                                   jl_zz_ar_tx_categ  catg
                             WHERE     lines.customer_trx_id = :customer_trx_id
                                   AND lines.vat_tax_id = vat.vat_tax_id
                                   AND NVL (vat.tax_class, 'O') = 'O'
                                   AND NVL (vat.enabled_flag, 'Y') = 'Y'
                                   AND lines.line_type = 'TAX'
                                   AND catg.tax_category_id =
                                       DECODE (
                                           LTRIM (vat.global_attribute1,
                                                  '0123456789 '),
                                           NULL, TO_NUMBER (
                                                     vat.global_attribute1),
                                           NULL)
                                   AND catg.tax_category = 'VAT'
                                   AND (       NVL (lines.tax_rate, 0) = 0
                                           AND lines.customer_trx_id NOT IN
                                                   (SELECT l.customer_trx_id
                                                      FROM ra_customer_trx_lines
                                                           l
                                                     WHERE     l.customer_trx_id =
                                                               :customer_trx_id
                                                           AND l.customer_trx_line_id <>
                                                               lines.customer_trx_line_id
                                                           AND NVL (
                                                                   l.gross_extended_amount,
                                                                   NVL (
                                                                       l.extended_amount,
                                                                       0)) <>
                                                               0
                                                           AND l.line_type =
                                                               'TAX')
                                        OR NVL (lines.tax_rate, 0) <> 0))
                   AND lines.customer_trx_id NOT IN
                           (SELECT l.customer_trx_id
                              FROM ra_customer_trx_lines l,
                                   ar_vat_tax         v,
                                   jl_zz_ar_tx_categ  c
                             WHERE     l.customer_trx_id = :customer_trx_id
                                   AND l.vat_tax_id = v.vat_tax_id
                                   AND NVL (v.tax_class, 'O') = 'O'
                                   AND NVL (v.enabled_flag, 'Y') = 'Y'
                                   AND l.line_type = 'TAX'
                                   AND c.tax_category_id =
                                       DECODE (
                                           LTRIM (v.global_attribute1,
                                                  '0123456789 '),
                                           NULL, TO_NUMBER (v.global_attribute1),
                                           NULL)
                                   AND c.tax_category = 'VAT'
                                   AND l.customer_trx_line_id <>
                                       lines.customer_trx_line_id
                                   AND NVL (l.tax_rate, 0) <> 0
                                   AND l.line_type = 'TAX')
          GROUP BY lines.customer_trx_id
          UNION ALL
            SELECT (  NVL (
                          SUM (
                              NVL (lines.gross_extended_amount,
                                   NVL (lines.extended_amount, 0))),
                          0)
                    * :exchange_rate),
                   lines.customer_trx_id,
                   NULL,
                   NULL,
                   NULL,
                   'X'
              FROM ra_customer_trx_lines lines
             WHERE     lines.customer_trx_id = :customer_trx_id
                   AND NVL (lines.tax_rate, 0) = :tax_rate
                   AND lines.line_type = 'LINE'
                   AND (   NVL (lines.attribute14, ' ') = 'EXPORTACION'
                        OR lines.customer_trx_id IN
                               (SELECT e_trx.customer_trx_id
                                  FROM ra_customer_trx e_trx,
                                       ra_cust_trx_types e_t
                                 WHERE     e_trx.customer_trx_id =
                                           :customer_trx_id
                                       AND e_trx.cust_trx_type_id =
                                           e_t.cust_trx_type_id
                                       AND NVL (e_t.attribute2, 'No') = 'Ex'))
          GROUP BY lines.customer_trx_id
          UNION ALL
            SELECT (  NVL (
                          SUM (
                              NVL (lines.gross_extended_amount,
                                   NVL (lines.extended_amount, 0))),
                          0)
                    * :exchange_rate),
                   lines.customer_trx_id,
                   NULL,
                   NULL,
                   NULL,
                   NVL (t.name, 'x')
                       AS tipo_comp
              FROM ra_customer_trx    trx,
                   ra_customer_trx_lines lines,
                   ra_cust_trx_types  t
             WHERE     trx.customer_trx_id = lines.customer_trx_id
                   AND trx.cust_trx_type_id = t.cust_trx_type_id
                   AND lines.line_type = 'LINE'
                   AND lines.customer_trx_id = :customer_trx_id
                   AND trx.customer_trx_id NOT IN
                           (SELECT l.customer_trx_id
                              FROM ra_customer_trx_lines l
                             WHERE     l.customer_trx_id = :customer_trx_id
                                   AND l.line_type = 'TAX')
                   AND lines.customer_trx_line_id NOT IN
                           (SELECT l.LINK_TO_CUST_TRX_LINE_ID
                              FROM ra_customer_trx_lines l
                             WHERE     l.customer_trx_id = :customer_trx_id
                                   AND l.line_type = 'TAX'
                                   AND l.link_to_cust_trx_line_id =
                                       lines.customer_trx_line_id)
                   AND NVL (lines.attribute14, ' ') <> 'EXPORTACION'
                   AND lines.customer_trx_id NOT IN
                           (SELECT e_trx.customer_trx_id
                              FROM ra_customer_trx e_trx, ra_cust_trx_types e_t
                             WHERE     e_trx.customer_trx_id = :customer_trx_id
                                   AND e_trx.cust_trx_type_id =
                                       e_t.cust_trx_type_id
                                   AND NVL (e_t.attribute2, 'No') = 'Ex')
          GROUP BY lines.customer_trx_id, NVL (t.name, 'x')
          UNION ALL
            SELECT (  NVL (
                          SUM (
                              NVL (lines.gross_extended_amount,
                                   NVL (lines.extended_amount, 0))),
                          0)
                    * :exchange_rate),
                   lines.customer_trx_id,
                   NULL,
                   NULL,
                   NULL,
                   NVL (t.name, 'x')
                       AS tipo_comp
              FROM ra_customer_trx    trx,
                   ra_customer_trx_lines lines,
                   ra_cust_trx_types  t
             WHERE     trx.customer_trx_id = lines.customer_trx_id
                   AND trx.cust_trx_type_id = t.cust_trx_type_id
                   AND lines.line_type = 'LINE'
                   AND lines.customer_trx_id = :customer_trx_id
                   AND NVL (lines.gross_extended_amount,
                            NVL (lines.extended_amount, 0)) <>
                       0
                   AND trx.customer_trx_id NOT IN
                           (SELECT l.customer_trx_id
                              FROM ra_customer_trx_lines l
                             WHERE     l.customer_trx_id = :customer_trx_id
                                   AND NVL (l.tax_rate, 0) <> 0
                                   AND l.line_type = 'TAX')
                   AND lines.customer_trx_line_id NOT IN
                           (SELECT l.LINK_TO_CUST_TRX_LINE_ID
                              FROM ra_customer_trx_lines l
                             WHERE     l.customer_trx_id = :customer_trx_id
                                   AND NVL (l.tax_rate, 0) <> 0
                                   AND l.line_type = 'TAX'
                                   AND l.link_to_cust_trx_line_id =
                                       lines.customer_trx_line_id)
                   AND NVL (lines.attribute14, ' ') <> 'EXPORTACION'
                   AND lines.customer_trx_id NOT IN
                           (SELECT e_trx.customer_trx_id
                              FROM ra_customer_trx e_trx, ra_cust_trx_types e_t
                             WHERE     e_trx.customer_trx_id = :customer_trx_id
                                   AND e_trx.cust_trx_type_id =
                                       e_t.cust_trx_type_id
                                   AND NVL (e_t.attribute2, 'No') = 'Ex')
          GROUP BY lines.customer_trx_id, NVL (t.name, 'x'))
GROUP BY customer_trx_id,
         vat_tax_id,
         tax_category,
         tax_code,
         tipo_comp
         
         
         
7xt226nz7aq38



XX_AP_AR_CTA_CTE_UNIF_V


select *
from BOLINF.XX_AP_AR_CTA_CTE_UNIF_V;

BOLINF.XX_AP_AR_SITE_PK.ES_FIDEICOMISO


  SELECT NVL (DOC.CUIT, ' ')
             AS CUIT,
         DOC.SITE_PAGO_CORREDOR
             AS SITE,
         NULL
             AS FIDEICOMISO_NAME,
         NVL (DOC.CURRENCY_CODE_APLIC, NVL (DOC.CURRENCY_CODE, 'PES'))
             AS CURRENCY_COD,
         MAX (DOC.TRX_DATE)
             AS ULT_MOV,
         SUM (
             DECODE (
                 NVL (DOC.CURRENCY_CODE_APLIC, NVL (DOC.CURRENCY_CODE, 'PES')),
                 'PES', DECODE (
                            NVL (DOC.CURRENCY_CODE_APLIC, 'PES'),
                            'PES',   NVL (DOC.AMOUNT, 0)
                                   * NVL (DOC.EXCHANGE_RATE_APLIC,
                                          NVL (DOC.EXCHANGE_RATE, 1)),
                            'P$U',   NVL (DOC.AMOUNT, 0)
                                   * NVL (DOC.EXCHANGE_RATE_APLIC,
                                          NVL (DOC.EXCHANGE_RATE, 1)),
                            0),
                 'P$U', DECODE (
                            NVL (DOC.CURRENCY_CODE_APLIC, 'PES'),
                            'PES',   NVL (DOC.AMOUNT, 0)
                                   * NVL (DOC.EXCHANGE_RATE_APLIC,
                                          NVL (DOC.EXCHANGE_RATE, 1)),
                            'P$U',   NVL (DOC.AMOUNT, 0)
                                   * NVL (DOC.EXCHANGE_RATE_APLIC,
                                          NVL (DOC.EXCHANGE_RATE, 1)),
                            0),
                 NVL (DOC.AMOUNT, 0) / NVL (DOC.EXCHANGE_RATE_APLIC, 1)))
             AS IMPORTE,
         SUM (
             DECODE (
                 NVL (DOC.CURRENCY_CODE, 'PES'),
                 'PES', NVL (DOC.AMOUNT, 0),
                 'P$U', NVL (DOC.AMOUNT, 0),
                   NVL (DOC.AMOUNT, 0)
                 * DECODE (NVL (DOC.EXCHANGE_RATE_APLIC, 1),
                           1, NVL (DOC.EXCHANGE_RATE, 1),
                           DOC.EXCHANGE_RATE_APLIC)))
             AS SALDO
    FROM XX_AP_AR_CTA_CTE_UNIF_V DOC
   WHERE     NVL (DOC.DOCUMENTO_INTERNO, ' ') <> 'Y'
         AND NOT (DOC.TRX_ID = 3688430 AND DOC.SITE_ID = 799868)
         AND DOC.TRX_DATE < :B4
         AND DOC.SITE_PAGO_CORREDOR >= NVL (:B3, 0)
         AND DOC.SITE_PAGO_CORREDOR <= NVL (:B2, 0)
         AND DOC.ORG_ID = :B1
         --AND BOLINF.XX_AP_AR_SITE_PK.ES_FIDEICOMISO (DOC.CUIT_ID) <> 'S'
         AND NOT EXISTS (SELECT 1
                   FROM AP.AP_SUPPLIERS vend
                  WHERE vend.vendor_id = DOC.CUIT_ID
                    AND vend.pay_group_lookup_code = 'DAT_FIDEICOMISO')
GROUP BY NVL (DOC.CUIT, ' '),
         DOC.SITE_PAGO_CORREDOR,
         NVL (DOC.CURRENCY_CODE_APLIC, NVL (DOC.CURRENCY_CODE, 'PES'))
UNION ALL
  SELECT NVL (DOC.CUIT, ' ')
             AS CUIT,
         DOC.CUIT
             AS SITE,
         DOC.CUIT_NAME
             AS FIDEICOMISO_NAME,
         NVL (DOC.CURRENCY_CODE_APLIC, NVL (DOC.CURRENCY_CODE, 'PES'))
             AS CURRENCY_COD,
         MAX (DOC.TRX_DATE)
             AS ULT_MOV,
         SUM (
             DECODE (
                 NVL (DOC.CURRENCY_CODE_APLIC, NVL (DOC.CURRENCY_CODE, 'PES')),
                 'PES', DECODE (
                            NVL (DOC.CURRENCY_CODE_APLIC, 'PES'),
                            'PES',   NVL (DOC.AMOUNT, 0)
                                   * NVL (DOC.EXCHANGE_RATE_APLIC,
                                          NVL (DOC.EXCHANGE_RATE, 1)),
                            'P$U',   NVL (DOC.AMOUNT, 0)
                                   * NVL (DOC.EXCHANGE_RATE_APLIC,
                                          NVL (DOC.EXCHANGE_RATE, 1)),
                            0),
                 'P$U', DECODE (
                            NVL (DOC.CURRENCY_CODE_APLIC, 'PES'),
                            'PES',   NVL (DOC.AMOUNT, 0)
                                   * NVL (DOC.EXCHANGE_RATE_APLIC,
                                          NVL (DOC.EXCHANGE_RATE, 1)),
                            'P$U',   NVL (DOC.AMOUNT, 0)
                                   * NVL (DOC.EXCHANGE_RATE_APLIC,
                                          NVL (DOC.EXCHANGE_RATE, 1)),
                            0),
                 NVL (DOC.AMOUNT, 0) / NVL (DOC.EXCHANGE_RATE_APLIC, 1)))
             AS IMPORTE,
         SUM (NVL (DOC.AMOUNT, 0) * NVL (DOC.EXCHANGE_RATE, 1))
             AS SALDO
    FROM XX_AP_AR_CTA_CTE_UNIF_V DOC
   WHERE     NVL (DOC.DOCUMENTO_INTERNO, ' ') <> 'Y'
         AND DOC.TRX_DATE < :B4
         AND DOC.ORG_ID = :B1
         --AND BOLINF.XX_AP_AR_SITE_PK.ES_FIDEICOMISO (DOC.CUIT_ID) = 'S'
         AND EXISTS (SELECT 1
              FROM AP.AP_SUPPLIERS vend
             WHERE vend.vendor_id = DOC.CUIT_ID
               AND vend.pay_group_lookup_code = 'DAT_FIDEICOMISO')
GROUP BY NVL (DOC.CUIT, ' '),
         DOC.CUIT,
         DOC.CUIT_NAME,
         NVL (DOC.CURRENCY_CODE_APLIC, NVL (DOC.CURRENCY_CODE, 'PES'))
         
         
         
bolinf.xx_ap_ar_imp_cta_unif_pk.cargar_tabla_temp_PAIS         


SELECT trx_id, cuit_id, amount, acctd_amount, org_id, trx_date
 FROM   bolinf.xx_ap_ar_cta_cte_unif_v
 WHERE  trx_type = 'OP'
 AND    org_id = :ORG_ID_DE_PRUEBA   -- reemplazar por un org real de test
 AND    trx_date >= TRUNC(SYSDATE) - 90;
 
 
 SELECT trx_id, cuit_id, amount, acctd_amount, org_id, trx_date
 FROM   bolinf.xx_ap_ar_cta_cte_unif_new_v
 WHERE  trx_type = 'OP'
 AND    org_id = :ORG_ID_DE_PRUEBA   -- reemplazar por un org real de test
 AND    trx_date >= TRUNC(SYSDATE) - 90;
 
 
 CREATE OR REPLACE VIEW bolinf.xx_ap_ar_cta_cte_unif_v
AS
SELECT hca.orig_system_reference
                 CUIT,
             hca.cust_account_id
                 CUIT_ID,
             hp.party_name
                 CUIT_NAME,
             hca.customer_class_code
                 CUIT_TYPE,
             flv.meaning
                 CUIT_TYPE_DSP,
             aps.customer_site_use_id
                 SITE_ID,
             site.location
                 SITE,
             site.location
                 SITE_PAGO_CORREDOR,
             NULL
                 PAYMENT_SCHEDULE_ID,
             SUM (amount_due_original)
                 AMOUNT,
             SUM (amount_due_original * NVL (c.exchange_rate, 1))
                 ACCTD_AMOUNT,
             SUM (amount_due_remaining)
                 AMOUNT_DUE_REMAINING,
             SUM (acctd_amount_due_remaining)
                 ACCTD_AMOUNT_DUE_REMAINING,
             c.batch_date
                 TRX_DATE,
             d.name
                 TRX_TYPE_NAME,
             c.name
                 TRX_NUMBER,
             NULL
                 AGREEMENT,
             c.batch_date
                 DUE_DATE,
             C.batch_id
                 TRX_ID,
             'LOTE'
                 TRX_TYPE,
             'AR'
                 SOURCE,
             c.currency_code
                 CURRENCY_CODE,
             c_dfv.xx_ar_moneda_aplic
                 CURRENCY_CODE_APLIC,
             c.exchange_rate_type
                 EXCHANGE_RATE_TYPE,
             NVL (c.exchange_rate, 1)
                 EXCHANGE_RATE,
             c_dfv.xx_ar_tipo_cambio_aplic
                 EXCHANGE_RATE_APLIC,
             c.exchange_date
                 EXCHANGE_DATE,
             c.attribute6
                 PLANTA,
             'N'
                 DOCUMENTO_INTERNO,
             NULL
                 SALESREP_ID,
             aps.org_id
                 ORG_ID
        FROM fnd_lookup_values_vl       flv,
             hz_parties                 hp,
             hz_cust_accounts           hca,
             hz_cust_site_uses_all      site,
             ar_payment_schedules_all   aps,
             ar_cash_Receipts_all       rec,
             ar_cash_receipt_history_all b,
             ar_batches_all_dfv         c_dfv,
             ar_batches_all             c,
             ar_batch_sources_all       d
       WHERE     c_dfv.row_id = c.ROWID
             AND hca.party_id = hp.party_id
             AND flv.lookup_type = 'CUSTOMER CLASS'
             AND CLASS LIKE 'PMT'
             AND rec.cash_Receipt_id NOT IN
                     (SELECT hist.cash_Receipt_id
                        FROM ar_cash_receipt_history_all hist
                       WHERE     HIST.CASH_rECEIPT_ID = REC.CASH_RECEIPT_ID
                             AND HIST.STATUS = 'REVERSED'
                             AND CURRENT_RECORD_FLAG = 'Y')
             AND flv.lookup_code = hca.customer_class_code
             AND hca.cust_account_id = aps.customer_id
             AND aps.customer_site_use_id = site.site_use_id
             AND b.first_posted_record_flag = 'Y'
             AND rec.cash_receipt_id = aps.cash_receipt_id
             AND d.BATCH_SOURCE_ID = c.BATCH_SOURCE_ID
             AND b.cash_receipt_id = aps.cash_receipt_id
             AND b.batch_id = c.batch_id
             AND c.TYPE LIKE 'MANUAL%'
    GROUP BY hca.orig_system_reference,
             hca.cust_account_id,
             hp.party_name,
             aps.customer_site_use_id,
             site.location,
             hca.customer_class_code,
             flv.meaning,
             c.batch_date,
             d.name,
             c.name,
             c.attribute6,
             c.batch_date,
             c.batch_id,
             'REC',
             'AR',
             c.currency_code,
             c_dfv.xx_ar_moneda_aplic,
             c.EXCHANGE_RATE_TYPE,
             NVL (c.exchange_rate, 1),
             c_dfv.xx_ar_tipo_cambio_aplic,
             c.EXCHANGE_date,
             aps.org_id
    UNION ALL
    SELECT hca.orig_system_reference
               CUIT,
           hca.cust_account_id
               CUIT_ID,
           hp.party_name
               CUIT_NAME,
           hca.customer_class_code
               CUIT_TYPE,
           flv.meaning
               CUIT_TYPE_DSP,
           aps.customer_site_use_id
               SITE_ID,
           site.location
               SITE,
           site.location
               SITE_PAGO_CORREDOR,
           NULL
               PAYMENT_SCHEDULE_ID,
           apl.amount_applied
               AMOUNT,
           apl.amount_applied * NVL (c.exchange_rate, 1)
               ACCTD_AMOUNT,
           0
               AMOUNT_DUE_REMAINING,
           0
               ACCTD_AMOUNT_DUE_REMAINING,
           apl.apply_date
               TRX_DATE,
           'AJ. RECIBO'
               TRX_TYPE_NAME,
           c.name || ' - AJ'
               TRX_NUMBER,
           NULL
               AGREEMENT,
           apl.apply_date
               DUE_DATE,
           NULL
               TRX_ID,
           'AJ. RECIBO'
               TRX_TYPE,
           'AR'
               SOURCE,
           DECODE (c.currency_code,
                   'P$U', XX_AP_CTACTE_PK.get_moneda_funcional,
                   c.currency_code)
               CURRENCY_CODE,
           DECODE (c.currency_code,
                   'P$U', XX_AP_CTACTE_PK.get_moneda_funcional,
                   c.currency_code)
               CURRENCY_CODE_APLIC,
           c.exchange_rate_type
               EXCHANGE_RATE_TYPE,
           c.exchange_rate
               EXCHANGE_RATE,
           c.exchange_rate
               EXCHANGE_RATE_APLIC,
           c.exchange_date
               EXCHANGE_DATE,
           c.attribute6
               PLANTA,
           'N'
               DOCUMENTO_INTERNO,
           NULL
               SALESREP_ID,
           aps.org_id
               ORG_ID
      FROM ar_receivable_applications_ALL  apl,
           ar_payment_schedules_ALL        aps,
           ar_cash_receipts_ALL            cheq,
           hz_parties                      hp,
           hz_cust_accounts                hca,
           hz_cust_site_uses_all           site,
           ar_cash_receipt_history_ALL     hist,
           ar_batches_ALL                  c,
           fnd_lookup_values_vl            flv
     WHERE     apl.payment_schedule_id = aps.payment_schedule_id
           AND hca.party_id = hp.party_id
           AND aps.cash_receipt_id = cheq.cash_receipt_id
           AND hist.cash_receipt_id = cheq.cash_receipt_id
           AND c.batch_id = hist.batch_id
           AND hca.cust_account_id = aps.customer_id
           AND aps.customer_site_use_id = site.site_use_id
           AND flv.lookup_code = hca.customer_class_code
           AND flv.lookup_type = 'CUSTOMER CLASS'
           AND hist.first_posted_record_flag = 'Y'
           AND apl.display = 'Y'
           AND apl.status = 'ACTIVITY'
    UNION ALL
    SELECT hca.orig_system_reference
               CUIT,
           hca.cust_account_id
               CUIT_ID,
           hp.party_name
               CUIT_NAME,
           hca.customer_class_code
               CUIT_TYPE,
           flv.meaning
               CUIT_TYPE_DSP,
           aps.customer_site_use_id
               SITE_ID,
           site.location
               SITE,
           site.location
               SITE_PAGO_CORREDOR,
           aps.payment_schedule_id
               PAYMENT_SCHEDULE_ID,
           amount_due_original
               AMOUNT,
           amount_due_original * NVL (aps.exchange_rate, 1)
               ACCTD_AMOUNT,
           amount_due_remaining
               AMOUNT_DUE_REMAINING,
           acctd_amount_due_remaining
               ACCDT_AMOUNT_DUE_REMAINING,
           aps.trx_date
               TRX_DATE,
           TYPE.name
               TRX_TYPE_NAME,
           aps.trx_number
               TRX_NUMBER,
           TRX.attribute3
               AGREEMENT,
           due_date
               DUE_DATE,
           aps.customer_trx_id
               TRX_ID,
           DECODE (class,  'PMT', 'REC',  'CM', 'NC',  'DM', 'ND',  'INV')
               TRX_TYPE,
           'AR'
               SOURCE,
           aps.invoice_currency_code
               CURRENCY_CODE,
           NULL
               CURRENCY_CODE_APLIC,
           aps.exchange_rate_type
               EXCHANGE_RATE_TYPE,
           aps.exchange_rate
               EXCHANGE_RATE,
           NULL
               EXCHANGE_RATE_APLIC,
           aps.exchange_date
               EXCHANGE_DATE,
           trx.attribute1
               PLANTA,
           'N'
               DOCUMENTO_INTERNO,
           trx.primary_Salesrep_id
               SALESREP_ID,
           aps.org_id
               ORG_ID
      FROM fnd_lookup_values_vl   flv,
           hz_parties             hp,
           hz_cust_accounts       hca,
           hz_cust_site_uses_all  site,
           ra_cust_trx_types_all
 TYPE,
          ra_customer_trx_all trx,
          ar_payment_schedules_all aps
    WHERE     flv.lookup_type = 'CUSTOMER CLASS'
          AND hca.party_id = hp.party_id
          AND flv.lookup_code = hca.customer_class_code
          AND aps.customer_trx_id = trx.customer_trx_id
          AND trx.cust_trx_type_id = TYPE.cust_trx_type_id
          AND aps.customer_site_use_id = site.site_use_id
          AND class != 'PMT'
          AND hca.cust_account_id = aps.customer_id
   UNION ALL
   SELECT hca.orig_system_reference CUIT,
          hca.cust_account_id CUIT_ID,
          hp.party_name CUIT_NAME,
          hca.customer_class_code CUIT_TYPE,
          flv.meaning CUIT_TYPE_DSP,
          aps.customer_site_use_id SITE_ID,
          site.location SITE,
          site.location SITE_PAGO_CORREDOR,
          aps.payment_schedule_id PAYMENT_SCHEDULE_ID,
          amount AMOUNT,
          amount * NVL (exchange_rate, 1) ACCTD_AMOUNT,
          NULL AMOUNT_DUE_REMAINING,
          NULL ACCTD_AMOUNT_DUE_REMAINING,
          apply_date TRX_DATE,
          act.name TRX_TYPE_NAME,
          adjustment_number TRX_NUMBER,
          NULL AGREEMENT,
          apply_date DUE_DATE,
          adjustment_id TRX_ID,
          'ADJ' TRX_TYPE,
          'AR' SOURCE,
          invoice_currency_code CURRENCY_CODE,
          NULL CURRENCY_CODE_APLIC,
          exchange_rate_type EXCHANGE_RATE_TYPE,
          exchange_rate EXCHANGE_RATE,
          NULL EXCHANGE_RATE_APLIC,
          exchange_date EXCHANGE_DATE,
          aa.attribute1 PLANTA,
          'N' DOCUMENTO_INTERNO,
          NULL SALESREP_ID,
          aps.org_id ORG_ID
     FROM fnd_lookup_values_vl flv,
          hz_parties hp,
          hz_cust_accounts hca,
          ar_adjustments_all aa,
          hz_cust_site_uses_all site,
          ar_payment_schedules_all aps,
          ar_receivables_trx_all act,
          ar_receivables_trx_all_dfv actff
    WHERE     flv.lookup_type = 'CUSTOMER CLASS'
          AND hca.party_id = hp.party_id
          AND flv.lookup_code = hca.customer_class_code
          AND hca.cust_account_id = aps.customer_id
          AND aps.customer_site_use_id = site.site_use_id
          AND aps.payment_schedule_id = aa.payment_schedule_id
          AND aa.receivables_trx_id = act.receivables_trx_id
          AND actff.ROWID = act.ROWID
          AND NVL (act.attribute4, 'N') = 'S'
   UNION ALL
   SELECT pv.segment1 CUIT,
          pv.vendor_id CUIT_ID,
          pv.vendor_name CUIT_NAME,
          pv.vendor_type_lookup_code CUIT_TYPE,
          plc.displayed_field CUIT_TYPE_DSP,
          ai.vendor_site_id SITE_ID,
          site.vendor_site_code SITE,
          site.vendor_site_code SITE_PAGO_CORREDOR,
          NULL PAYMENT_SCHEDULE_ID,
          ai.invoice_amount * (-1) AMOUNT,
          ai.invoice_amount * (-1) * NVL (ai.exchange_rate, 1) ACCTD_AMOUNT,
          XX_AP_CTACTE_PK.get_ap_amount_remaining (ai.invoice_id) * (-1)
             AMOUNT_DUE_REMAINING,
          (XX_AP_CTACTE_PK.get_ap_amount_remaining (ai.invoice_id) * (-1))
          * NVL (ai.exchange_rate, 1)
             ACCTD_AMOUNT_DUE_REMAINING,
          ai.invoice_date TRX_DATE,
          fnd.meaning TRX_TYPE_NAME,
          ai.invoice_num TRX_NUMBER,
          ai.attribute11 AGREEMENT,
          ai.terms_date DUE_DATE,
          ai.invoice_id TRX_ID,
          ai.global_attribute11 TRX_TYPE,
          'AP' SOURCE,
          ai.invoice_currency_code CURRENCY_CODE,
          NULL CURRENCY_CODE_APLIC,
          ai.exchange_rate_type EXCHANGE_RATE_TYPE,
          ai.exchange_rate EXCHANGE_RATE,
          NULL EXCHANGE_RATE_APLIC,
          ai.exchange_date EXCHANGE_DATE,
          'ALL' PLANTA,
          DECODE (ai.source, 'XX_CORREDORES', 'Y', 'N') DOCUMENTO_INTERNO,
          NULL SALESREP_ID,
          ai.org_id ORG_ID
     FROM po_lookup_codes plc,
          ap_invoices_all ai,
          fnd_lookup_values_vl fnd,
          ap_supplier_sites_all site,
          ap_suppliers pv
    WHERE     plc.lookup_code = pv.vendor_type_lookup_code
          AND plc.lookup_type = 'VENDOR TYPE'
          AND fnd.lookup_type = 'JLAR_LEGAL_TRX_CATEGORY'
          AND fnd.lookup_code = ai.global_Attribute11
          AND ai.vendor_site_id = site.vendor_site_id
          AND ai.vendor_id = pv.vendor_id
   UNION ALL
   -- =================================================================
   -- RAMA 6 (Pagos / OP) - PATCHEADA
   -- Antes: inline view 'xadr' con GROUP BY sobre TODOS los checks,
   --        outer join xadr.check_id(+) = ac.check_id
   -- Ahora: subquery escalar correlacionada por ac.check_id, permite
   --        que el filtro de ac (ya indexado por AP_CHECKS_N6) acote
   --        cuantas veces se ejecuta la subquery de retenciones.
   -- =================================================================
   SELECT pv.segment1 CUIT,
          pv.vendor_id CUIT_ID,
          pv.vendor_name CUIT_NAME,
          pv.vendor_type_lookup_code CUIT_TYPE,
          plc.displayed_field CUIT_TYPE_DSP,
          ac.vendor_site_id SITE_ID,
          site.vendor_site_code SITE,
          decode(NVL( ac.org_id,-1),1285,site.vendor_site_code,        NVL(site.attribute3, site.vendor_site_code)) SITE_PAGO_CORREDOR,
          NULL PAYMENT_SCHEDULE_ID,
          ac.amount
          - NVL ((SELECT SUM (r.transaction_currency)
                    FROM xx_ap_detalle_retenciones_v r
                   WHERE r.check_id = ac.check_id), 0)
             AMOUNT,
          (ac.amount
           - NVL ((SELECT SUM (r2.transaction_currency)
                     FROM xx_ap_detalle_retenciones_v r2
                    WHERE r2.check_id = ac.check_id), 0))
          * NVL (ac.exchange_rate, 1)
             ACCTD_AMOUNT,
          0 AMOUNT_DUE_REMAINING,
          0 ACCTD_AMOUNT_DUE_REMAINING,
          ac.check_date TRX_DATE,
          'Pago' TRX_TYPE_NAME,
          TO_CHAR (ac.doc_sequence_value) TRX_NUMBER,
          NULL AGREEMENT,
          ac.check_date DUE_DATE,
          ac.check_id TRX_ID,
          'OP' TRX_TYPE,
          'AP' SOURCE,
          ac.currency_code CURRENCY_CODE,
          NULL CURRENCY_CODE_APLIC,
          ac.exchange_rate_type EXCHANGE_RATE_TYPE,
          ac.exchange_rate EXCHANGE_RATE,
          NULL EXCHANGE_RATE_APLIC,
          ac.exchange_date EXCHANGE_DATE,
          'ALL' PLANTA,
          XX_AP_CTACTE_PK.Es_Documento_Interno (ac.check_id)
             DOCUMENTO_INTERNO,
          NULL SALESREP_ID,
          ac.org_id ORG_ID
     FROM po_lookup_codes plc,
          ap_checks_all ac,
          ap_supplier_sites_all site,
          ap_suppliers pv
    WHERE     plc.lookup_code = pv.vendor_type_lookup_code
          AND plc.lookup_type = 'VENDOR TYPE'
          AND ac.vendor_id = pv.vendor_id
          AND ac.vendor_site_id = site.vendor_site_id
          AND ac.status_lookup_code <> 'VOIDED';
          
          
select *
from all_source
where upper(text) like '%XX_AP_AR_CTA_CTE_UNIF_V%'          


XX_AP_AR_CIRCULARIZA_PK


select sysdate from dual

CREATE OR REPLACE PUBLIC SYNONYM XX_AP_AR_CTA_CTE_UNIF_V FOR BOLINF.XX_AP_AR_CTA_CTE_UNIF_V;