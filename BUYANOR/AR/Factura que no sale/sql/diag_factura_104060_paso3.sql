-- =====================================================================
-- Diagnostico paso 3: historia de facturacion de DIMACOL (cuenta 73163)
-- y quien inactiva sites de clientes en org 824. Solo lectura. F5 en TOAD.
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

SPOOL "D:\soporte_ebs\BUYANOR\AR\Factura que no sale\salidas\diag_factura_104060_paso3.txt"

PROMPT >>> 1. Ultimas 15 facturas AR del cliente 2163955 en org 824
SELECT * FROM (
SELECT t.trx_number, t.trx_date, t.creation_date, fu.user_name creado_por, t.bill_to_site_use_id,
       t.ship_to_site_use_id, t.interface_header_attribute1 pedido, t.batch_source_id
  FROM ra_customer_trx_all t, fnd_user fu
 WHERE t.bill_to_customer_id = 2163955 AND t.org_id = 824
   AND fu.user_id (+) = t.created_by
 ORDER BY t.creation_date DESC)
 WHERE ROWNUM <= 15;

PROMPT >>> 2. Ultimos 15 pedidos del cliente en org 824 y si se facturaron
SELECT * FROM (
SELECT h.order_number, h.creation_date, fu.user_name creado_por, h.flow_status_code,
       h.invoice_to_org_id, h.ship_to_org_id,
       (SELECT COUNT(*) FROM ra_customer_trx_lines_all tl
         WHERE tl.interface_line_context = 'ORDER ENTRY'
           AND tl.interface_line_attribute1 = TO_CHAR(h.order_number) AND tl.org_id = 824) lineas_facturadas
  FROM oe_order_headers_all h, fnd_user fu
 WHERE h.sold_to_org_id = 2163955 AND h.org_id = 824
   AND fu.user_id (+) = h.created_by
 ORDER BY h.creation_date DESC)
 WHERE ROWNUM <= 15;

PROMPT >>> 3. Sites/usos de clientes org 824 modificados en el ultimo anio por usuario y estado (detecta procesos que inactivan)
SELECT fu.user_name modif_por, 'SITE' nivel, cas.status, TRUNC(cas.last_update_date) dia, COUNT(*) cant
  FROM hz_cust_acct_sites_all cas, fnd_user fu
 WHERE cas.org_id = 824 AND cas.last_update_date >= ADD_MONTHS(SYSDATE,-12)
   AND fu.user_id (+) = cas.last_updated_by
 GROUP BY fu.user_name, cas.status, TRUNC(cas.last_update_date)
HAVING COUNT(*) >= 5
UNION ALL
SELECT fu.user_name, 'USO', su.status, TRUNC(su.last_update_date), COUNT(*)
  FROM hz_cust_site_uses_all su, fnd_user fu
 WHERE su.org_id = 824 AND su.last_update_date >= ADD_MONTHS(SYSDATE,-12)
   AND fu.user_id (+) = su.last_updated_by
 GROUP BY fu.user_name, su.status, TRUNC(su.last_update_date)
HAVING COUNT(*) >= 5
 ORDER BY 4 DESC, 5 DESC;

PROMPT >>> 4. Cuenta y party de DIMACOL: estado y ultima modificacion
SELECT ca.account_number, ca.status est_cuenta, ca.last_update_date upd_cuenta, f1.user_name upd_cuenta_por,
       p.party_name, p.status est_party, p.last_update_date upd_party, f2.user_name upd_party_por
  FROM hz_cust_accounts ca, hz_parties p, fnd_user f1, fnd_user f2
 WHERE ca.cust_account_id = 2163955 AND p.party_id = ca.party_id
   AND f1.user_id (+) = ca.last_updated_by AND f2.user_id (+) = p.last_updated_by;

PROMPT >>> 5. Party sites de los dos sites (estado y modificacion)
SELECT ps.party_site_id, ps.party_site_number, ps.status, ps.last_update_date, fu.user_name modif_por
  FROM hz_party_sites ps, fnd_user fu
 WHERE ps.party_site_id IN (2179036, 3898501)
   AND fu.user_id (+) = ps.last_updated_by;

PROMPT ===== FIN =====
SPOOL OFF
