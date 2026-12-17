-- =====================================================================
-- 01 - DIAGNOSTICO: la factura no aparece en el LOV de "Aplicacion de
--      Recibos para el Lote" (XXARAPLIC, FRM-41830).
--
-- Causa conocida: el LOV de transacciones del form filtra
--      rct.bill_to_site_use_id = Direccion del lote (AR_BATCHES_ALL.ATTRIBUTE3)
--      rct.bill_to_customer_id = Cliente del lote  (AR_BATCHES_ALL.ATTRIBUTE1)
--      moneda de aplicacion   = moneda de la factura
--      saldo de la factura   <> 0
--   Si la factura salio contra otro BILL_TO (ej. un site inactivo), no aparece.
--
-- Uso: cambiar SOLO los valores del bloque PARAMS (org, factura, lotes).
--      Solo lectura. Ejecutar con F5 en TOAD.
-- =====================================================================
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
SPOOL "D:\soporte_ebs\BUYANOR\AR\Aplicar Recibo a Factura\salidas\01_diag_lote_vs_factura.txt"

PROMPT >>> 1. Factura: cliente, BILL_TO y estado del site
WITH params AS (SELECT 824 org_id, 'A-0013-00003871' trx_number FROM dual)
SELECT t.trx_number, t.customer_trx_id, ca.account_number, t.bill_to_customer_id,
       t.bill_to_site_use_id, su.location, su.status site_status, su.primary_flag,
       t.invoice_currency_code, ps.amount_due_remaining, t.trx_date
  FROM params p
  JOIN ra_customer_trx_all t      ON t.org_id = p.org_id AND t.trx_number = p.trx_number
  JOIN ar_payment_schedules_all ps ON ps.customer_trx_id = t.customer_trx_id
  JOIN hz_cust_site_uses_all su   ON su.site_use_id = t.bill_to_site_use_id
  JOIN hz_cust_accounts ca        ON ca.cust_account_id = t.bill_to_customer_id;

PROMPT >>> 2. Lotes: cliente y direccion cargados (ATTRIBUTE1 / ATTRIBUTE3) vs factura
WITH params AS (SELECT 824 org_id, 'A-0013-00003871' trx_number, ',862818,862819,' lotes FROM dual)
SELECT b.batch_id, b.name lote, b.status, b.attribute1 cliente_lote, b.attribute3 direccion_lote,
       su.location, su.status site_status,
       t.bill_to_site_use_id site_factura,
       CASE WHEN b.attribute3 = TO_CHAR(t.bill_to_site_use_id) THEN 'OK'
            ELSE '*** DIRECCION DISTINTA A LA FACTURA ***' END chk_direccion,
       CASE WHEN b.attribute1 = TO_CHAR(t.bill_to_customer_id) THEN 'OK'
            ELSE '*** CLIENTE DISTINTO ***' END chk_cliente
  FROM params p
  JOIN ar_batches_all b        ON b.org_id = p.org_id AND INSTR(p.lotes, ',' || b.name || ',') > 0
  JOIN ra_customer_trx_all t   ON t.org_id = p.org_id AND t.trx_number = p.trx_number
  LEFT JOIN hz_cust_site_uses_all su ON su.site_use_id = TO_NUMBER(b.attribute3);

PROMPT >>> 3. Todas las direcciones BILL_TO del cliente en la org
WITH params AS (SELECT 824 org_id, 'A-0013-00003871' trx_number FROM dual)
SELECT su.site_use_id, su.location, su.status, su.primary_flag, su.last_update_date
  FROM params p
  JOIN ra_customer_trx_all t      ON t.org_id = p.org_id AND t.trx_number = p.trx_number
  JOIN hz_cust_acct_sites_all cas ON cas.cust_account_id = t.bill_to_customer_id AND cas.org_id = p.org_id
  JOIN hz_cust_site_uses_all su   ON su.cust_acct_site_id = cas.cust_acct_site_id AND su.site_use_code = 'BILL_TO'
 ORDER BY su.location, su.site_use_id;

PROMPT >>> 4. Otras facturas abiertas de la org contra BILL_TO inactivos (ultimos 6 meses)
WITH params AS (SELECT 824 org_id FROM dual)
SELECT ca.account_number, t.trx_number, t.trx_date, t.bill_to_site_use_id, su.location,
       ps.amount_due_remaining
  FROM params p
  JOIN ra_customer_trx_all t       ON t.org_id = p.org_id
  JOIN ar_payment_schedules_all ps ON ps.customer_trx_id = t.customer_trx_id AND ps.status = 'OP'
  JOIN hz_cust_site_uses_all su    ON su.site_use_id = t.bill_to_site_use_id AND su.status = 'I'
  JOIN hz_cust_accounts ca         ON ca.cust_account_id = t.bill_to_customer_id
 WHERE t.trx_date >= ADD_MONTHS(TRUNC(SYSDATE), -6)
 ORDER BY t.trx_date DESC;

PROMPT ===== FIN =====
SPOOL OFF
