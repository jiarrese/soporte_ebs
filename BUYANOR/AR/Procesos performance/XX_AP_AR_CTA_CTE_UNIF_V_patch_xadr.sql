/* =====================================================================
   PATCH: XX_AP_AR_CTA_CTE_UNIF_V
   Objetivo: eliminar la agregacion completa de XX_AP_DETALLE_RETENCIONES_V
             (rama 6, pagos AP) reemplazando la inline view agregada 'xadr'
             por una subquery escalar correlacionada por check_id.
   Motivo:  la inline view con GROUP BY no permite pushdown de filtros del
             caller (ORG_ID, TRX_DATE) y fuerza a Oracle a agregar
             retenciones para TODOS los checks del sistema (~150K de costo,
             ejecutado 2 veces en reportes con UNION ALL externo).
   Ambiente: TAAA1I (validar antes de aplicar en PAAA1I)
   Usuario patch: 6545
   ===================================================================== */

-- =====================================================================
-- PASO 1: BACKUP de la definicion actual de la vista
-- =====================================================================
-- Guardar el texto de la vista actual en BOLINF antes de tocar nada.

CREATE TABLE bolinf.bkp_xx_ap_ar_cta_cte_unif_v_ddl
(
    backup_date   DATE DEFAULT SYSDATE,
    view_name     VARCHAR2(100),
    text_vc       CLOB
);

INSERT INTO bolinf.bkp_xx_ap_ar_cta_cte_unif_v_ddl (view_name, text_vc)
SELECT view_name, text
FROM   dba_views
WHERE  owner = 'BOLINF'
AND    view_name = 'XX_AP_AR_CTA_CTE_UNIF_V';

COMMIT;

-- Verificar que el backup quedo grabado:
-- SELECT backup_date, view_name, DBMS_LOB.GETLENGTH(text_vc) FROM bolinf.bkp_xx_ap_ar_cta_cte_unif_v_ddl;


-- =====================================================================
-- PASO 2: CREATE OR REPLACE VIEW con el fix aplicado
--         (unicamente cambia la rama 6 - AP_CHECKS_ALL / xadr)
-- =====================================================================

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


-- =====================================================================
-- PASO 3: VALIDACION - comparar AMOUNT de la rama 'OP' antes/despues
-- =====================================================================
-- IMPORTANTE: correr esto ANTES del CREATE OR REPLACE (guardar resultado
-- en tabla bkp) y de nuevo DESPUES, y comparar. Ejemplo de captura previa:
--
-- CREATE TABLE bolinf.bkp_ctacte_op_pre_patch AS
-- SELECT trx_id, cuit_id, amount, acctd_amount, org_id, trx_date
-- FROM   bolinf.xx_ap_ar_cta_cte_unif_v
-- WHERE  trx_type = 'OP'
-- AND    org_id = :ORG_ID_DE_PRUEBA   -- reemplazar por un org real de test
-- AND    trx_date >= TRUNC(SYSDATE) - 90;
--
-- Despues del CREATE OR REPLACE, correr la misma consulta y comparar:
--
-- SELECT a.trx_id, a.amount pre_amount, b.amount post_amount,
--        a.amount - b.amount diff
-- FROM   bolinf.bkp_ctacte_op_pre_patch a
-- FULL OUTER JOIN
--        (SELECT trx_id, amount
--         FROM   bolinf.xx_ap_ar_cta_cte_unif_v
--         WHERE  trx_type = 'OP'
--         AND    org_id = :ORG_ID_DE_PRUEBA
--         AND    trx_date >= TRUNC(SYSDATE) - 90) b
--   ON a.trx_id = b.trx_id
-- WHERE  NVL(a.amount,0) != NVL(b.amount,0)
--    OR  a.trx_id IS NULL OR b.trx_id IS NULL;
--
-- Resultado esperado: 0 filas (ningun diferencial).


-- =====================================================================
-- PASO 4 (opcional): ROLLBACK si algo sale mal
-- =====================================================================
-- Recuperar el texto original desde el backup y re-ejecutarlo manualmente:
--
-- SELECT text_vc FROM bolinf.bkp_xx_ap_ar_cta_cte_unif_v_ddl
-- ORDER BY backup_date DESC FETCH FIRST 1 ROW ONLY;
--
-- (copiar el CLOB resultante y ejecutarlo como CREATE OR REPLACE VIEW)
