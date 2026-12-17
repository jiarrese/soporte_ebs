-- =====================================================================
-- Diagnostico paso 2: origen del site_use_id del lote en XXARAPLIC
-- LOV RG_TRX_NUMBER filtra rct.bill_to_site_use_id = :XX_AR_BATCHES_TO_APPLY_V.site_use_id
-- Org: 824 BUYANOR UO  |  Solo lectura
-- Salida: D:\soporte_ebs\BUYANOR\AR\Aplicar Recibo a Factura\salidas\diag_zarza_paso2_site.txt
-- =====================================================================
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET LINESIZE 500
SET PAGESIZE 5000
SET LONG 200000
SET LONGCHUNKSIZE 200000
WHENEVER SQLERROR CONTINUE
SPOOL "D:\soporte_ebs\BUYANOR\AR\Aplicar Recibo a Factura\salidas\diag_zarza_paso2_site.txt"

BEGIN
  dbms_session.set_nls('NLS_TERRITORY','"ARGENTINA"');
  dbms_session.set_nls('NLS_LANGUAGE','"LATIN AMERICAN SPANISH"');
  mo_global.set_policy_context('S', 824);
  fnd_global.apps_initialize(6545,56339,7004);
END;
/

PROMPT >>> 1. Owner y texto de XX_AR_BATCHES_TO_APPLY_V
SELECT owner, view_name FROM all_views WHERE view_name = 'XX_AR_BATCHES_TO_APPLY_V';
SELECT text FROM all_views WHERE view_name = 'XX_AR_BATCHES_TO_APPLY_V' AND ROWNUM = 1;

PROMPT >>> 2. Fila del lote 862819 en la vista
SELECT * FROM xx_ar_batches_to_apply_v WHERE batch_id IN
  (SELECT batch_id FROM ar_batches_all WHERE name IN ('862818','862819') AND org_id = 824);

PROMPT >>> 3. Lotes 862818/862819 - DFF (direccion, moneda/tc aplic)
SELECT b.batch_id, b.name, b.status, b.batch_date, b.currency_code,
       dfv.xx_ar_direccion, dfv.xx_ar_moneda_aplic, dfv.xx_ar_tipo_cambio_aplic
  FROM ar_batches_all b, ar_batches_all_dfv dfv
 WHERE b.rowid = dfv.row_id
   AND b.org_id = 824
   AND b.name IN ('862818','862819');

PROMPT >>> 4. Transacciones abiertas de la cuenta 111986 por site (lo que veria el LOV segun site)
SELECT ps.customer_site_use_id, su.status su_status, su.primary_flag, ps.trx_number, ps.class,
       ps.trx_date, ps.invoice_currency_code, ps.amount_due_remaining,
       t.bill_to_site_use_id
  FROM ar_payment_schedules_all ps
  JOIN ra_customer_trx_all t ON t.customer_trx_id = ps.customer_trx_id
  JOIN hz_cust_site_uses_all su ON su.site_use_id = t.bill_to_site_use_id
 WHERE ps.org_id = 824
   AND ps.customer_id = 3827463
   AND ps.status = 'OP'
 ORDER BY ps.customer_site_use_id, ps.trx_date;

PROMPT >>> 5. Historia del site_use 274446 (cuando se inactivo)
SELECT su.site_use_id, su.site_use_code, su.location, su.status, su.primary_flag,
       su.creation_date, su.last_update_date, su.last_updated_by
  FROM hz_cust_site_uses_all su
 WHERE su.site_use_id IN (274446, 333195, 340383, 345372);

PROMPT >>> 6. Origen de la factura (interface / OM)
SELECT t.customer_trx_id, t.trx_number, t.batch_source_id, bs.name origen,
       t.interface_header_context, t.interface_header_attribute1, t.ct_reference,
       t.creation_date, t.created_by
  FROM ra_customer_trx_all t
  JOIN ra_batch_sources_all bs ON bs.batch_source_id = t.batch_source_id AND bs.org_id = t.org_id
 WHERE t.customer_trx_id = 10096073;

PROMPT >>> 7. Otras trx abiertas en org 824 contra BILL_TO inactivos (alcance del problema)
SELECT ca.account_number, t.trx_number, t.trx_date, t.bill_to_site_use_id, su.location,
       ps.amount_due_remaining
  FROM ra_customer_trx_all t
  JOIN ar_payment_schedules_all ps ON ps.customer_trx_id = t.customer_trx_id
  JOIN hz_cust_site_uses_all su ON su.site_use_id = t.bill_to_site_use_id
  JOIN hz_cust_accounts ca ON ca.cust_account_id = t.bill_to_customer_id
 WHERE t.org_id = 824
   AND ps.status = 'OP'
   AND su.status = 'I'
   AND t.trx_date >= ADD_MONTHS(TRUNC(SYSDATE), -6)
 ORDER BY t.trx_date DESC;

PROMPT ===== FIN =====
SPOOL OFF
