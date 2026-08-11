CREATE OR REPLACE FORCE VIEW BOLINF.XX_AP_AR_CTA_CTE_UNIF_BKP_V
(
    CUIT,
    CUIT_ID,
    CUIT_NAME,
    CUIT_TYPE,
    CUIT_TYPE_DSP,
    SITE_ID,
    SITE,
    SITE_PAGO_CORREDOR,
    PAYMENT_SCHEDULE_ID,
    AMOUNT,
    ACCTD_AMOUNT,
    AMOUNT_DUE_REMAINING,
    ACCTD_AMOUNT_DUE_REMAINING,
    TRX_DATE,
    TRX_TYPE_NAME,
    TRX_NUMBER,
    AGREEMENT,
    DUE_DATE,
    TRX_ID,
    TRX_TYPE,
    SOURCE,
    CURRENCY_CODE,
    CURRENCY_CODE_APLIC,
    EXCHANGE_RATE_TYPE,
    EXCHANGE_RATE,
    EXCHANGE_RATE_APLIC,
    EXCHANGE_DATE,
    PLANTA,
    DOCUMENTO_INTERNO,
    SALESREP_ID,
    ORG_ID
)
BEQUEATH DEFINER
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
               CURRENCY_CODE_APLIC, -- c_dfv.xx_ar_moneda_aplic            CURRENCY_CODE_APLIC,
           c.exchange_rate_type
               EXCHANGE_RATE_TYPE,
           c.exchange_rate
               EXCHANGE_RATE,
           c.exchange_rate
               EXCHANGE_RATE_APLIC, -- c_dfv.xx_ar_tipo_cambio_aplic       EXCHANGE_RATE_APLIC,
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
    -- AND rc.Customer_id = p_customer_id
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
          --   AND (actff.xx_ar_tipo_trx is null or actff.xx_ar_tipo_trx != 'DM')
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
          ai.invoice_amount * (-1) * NVL (ai.exchange_rate, 1) ACCTD_AMOUNT, -- esto se llena solo en ar.
          /*NULL                                AMOUNT_DUE_REMAINING,*/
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
   SELECT pv.segment1 CUIT,
          pv.vendor_id CUIT_ID,
          pv.vendor_name CUIT_NAME,
          pv.vendor_type_lookup_code CUIT_TYPE,
          plc.displayed_field CUIT_TYPE_DSP,
          ac.vendor_site_id SITE_ID,
          site.vendor_site_code SITE,
          -----------------------------------------------------------------------------
          --NVL (site.attribute3, site.vendor_site_code) SITE_PAGO_CORREDOR,                                                                                                  -- LEO 01/03/2019 en ENAV usaron el attribute3 para algo y se rompio la logica del pago productor/corredor
          decode(NVL( ac.org_id,-1),1285,site.vendor_site_code,        NVL(site.attribute3, site.vendor_site_code)) SITE_PAGO_CORREDOR,
          -----------------------------------------------------------------------------
          NULL PAYMENT_SCHEDULE_ID,
          ac.amount + (NVL (xadr.transaction_currency, 0) * (-1)) AMOUNT,
          (ac.amount + (NVL (xadr.transaction_currency, 0) * (-1)))
          * NVL (ac.exchange_rate, 1)
             ACCTD_AMOUNT,                        -- esto se llena solo en ar.
          0 AMOUNT_DUE_REMAINING,
          0 ACCTD_AMOUNT_DUE_REMAINING,
          ac.check_date TRX_DATE,
          /*to_char(ac.check_number)          TRX_NUMBER,*/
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
     FROM (  SELECT check_id, SUM (transaction_currency) transaction_currency
               FROM xx_ap_detalle_retenciones_v
           GROUP BY check_id) xadr,
          po_lookup_codes plc,
          ap_checks_all ac,
          ap_supplier_sites_all site,
          ap_suppliers pv
    WHERE     xadr.check_id(+) = ac.check_id
          AND plc.lookup_code = pv.vendor_type_lookup_code
          AND plc.lookup_type = 'VENDOR TYPE'
          AND ac.vendor_id = pv.vendor_id
          AND ac.vendor_site_id = site.vendor_site_id
          AND ac.status_lookup_code <> 'VOIDED';
