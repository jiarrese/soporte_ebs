-- =====================================================================
-- Diagnostico paso 2: pedido 104060 (org 824) - usos de site duplicados
-- y error de fecha contra el origen 129235. Solo lectura. F5 en TOAD.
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
WHENEVER SQLERROR CONTINUE

BEGIN
  dbms_session.set_nls('NLS_TERRITORY','"ARGENTINA"');
  dbms_session.set_nls('NLS_LANGUAGE','"LATIN AMERICAN SPANISH"');
  mo_global.set_policy_context('S', 824);
  fnd_global.apps_initialize(6545,56339,7004);
END;
/
ALTER SESSION SET NLS_DATE_FORMAT = 'DD/MM/YYYY HH24:MI:SS';

SPOOL "D:\soporte_ebs\BUYANOR\AR\Factura que no sale\salidas\diag_factura_104060_paso2.txt"

PROMPT >>> 1. Usos del cliente 73163: alta, ultima modificacion, uso en pedidos
SELECT su.site_use_id, su.cust_acct_site_id, su.site_use_code, su.location, su.status, su.primary_flag,
       su.org_id, su.creation_date, fc.user_name creado_por, su.last_update_date, fu.user_name modif_por,
       (SELECT COUNT(*) FROM oe_order_headers_all h WHERE h.invoice_to_org_id = su.site_use_id) ped_fact,
       (SELECT MAX(h.creation_date) FROM oe_order_headers_all h WHERE h.invoice_to_org_id = su.site_use_id) ult_ped_fact,
       (SELECT COUNT(*) FROM oe_order_headers_all h WHERE h.ship_to_org_id = su.site_use_id) ped_env,
       (SELECT MAX(h.creation_date) FROM oe_order_headers_all h WHERE h.ship_to_org_id = su.site_use_id) ult_ped_env,
       (SELECT COUNT(*) FROM oe_order_headers_all h WHERE (h.invoice_to_org_id = su.site_use_id OR h.ship_to_org_id = su.site_use_id) AND h.open_flag = 'Y') ped_abiertos
  FROM hz_cust_site_uses_all su, hz_cust_acct_sites_all cas, hz_cust_accounts ca, fnd_user fc, fnd_user fu
 WHERE ca.account_number = '73163'
   AND cas.cust_account_id = ca.cust_account_id
   AND su.cust_acct_site_id = cas.cust_acct_site_id
   AND fc.user_id (+) = su.created_by
   AND fu.user_id (+) = su.last_updated_by
 ORDER BY su.cust_acct_site_id, su.site_use_code, su.site_use_id;

PROMPT >>> 2. Sites del cliente 73163 (org, estado, alta y modificacion)
SELECT cas.cust_acct_site_id, cas.org_id, cas.status, cas.party_site_id, cas.creation_date,
       fc.user_name creado_por, cas.last_update_date, fu.user_name modif_por
  FROM hz_cust_acct_sites_all cas, hz_cust_accounts ca, fnd_user fc, fnd_user fu
 WHERE ca.account_number = '73163'
   AND cas.cust_account_id = ca.cust_account_id
   AND fc.user_id (+) = cas.created_by
   AND fu.user_id (+) = cas.last_updated_by
 ORDER BY cas.cust_acct_site_id;

PROMPT >>> 3. Fechas en la interfaz del pedido 104060
SELECT il.interface_line_id, il.trx_date, il.gl_date, il.ship_date_actual, il.batch_source_name,
       il.orig_system_bill_address_id, il.orig_system_ship_address_id
  FROM ra_interface_lines_all il
 WHERE il.interface_line_context = 'ORDER ENTRY' AND il.interface_line_attribute1 = '104060' AND il.org_id = 824;

PROMPT >>> 4. Origen de transaccion 129235 (todas las columnas)
SELECT * FROM ra_batch_sources_all WHERE batch_source_id = 129235;

PROMPT >>> 5. Ultimas facturas emitidas con el origen 129235
SELECT * FROM (
SELECT t.trx_number, t.trx_date, t.creation_date, t.bill_to_customer_id
  FROM ra_customer_trx_all t
 WHERE t.batch_source_id = 129235 AND t.org_id = 824
 ORDER BY t.trx_date DESC, t.creation_date DESC)
 WHERE ROWNUM <= 10;

PROMPT >>> 6. Otras lineas en interfaz org 824 con el mismo error de duplicados (alcance)
SELECT SUBSTR(e.message_text,1,60) mensaje, il.orig_system_bill_customer_id, COUNT(*) cant,
       MIN(il.creation_date) desde, MAX(il.creation_date) hasta
  FROM ra_interface_errors_all e, ra_interface_lines_all il
 WHERE il.interface_line_id = e.interface_line_id AND il.org_id = 824
 GROUP BY SUBSTR(e.message_text,1,60), il.orig_system_bill_customer_id
 ORDER BY 3 DESC;

PROMPT >>> 7. Sites org 824 con mas de un uso BILL_TO o SHIP_TO activo (todo el maestro)
SELECT ca.account_number, cas.cust_acct_site_id, su.site_use_code, COUNT(*) usos_activos,
       MAX(su.last_update_date) ult_modif
  FROM hz_cust_site_uses_all su, hz_cust_acct_sites_all cas, hz_cust_accounts ca
 WHERE su.cust_acct_site_id = cas.cust_acct_site_id AND cas.org_id = 824
   AND ca.cust_account_id = cas.cust_account_id
   AND su.status = 'A' AND cas.status = 'A' AND su.site_use_code IN ('BILL_TO','SHIP_TO')
 GROUP BY ca.account_number, cas.cust_acct_site_id, su.site_use_code
HAVING COUNT(*) > 1
 ORDER BY 5 DESC;

PROMPT ===== FIN =====
SPOOL OFF
