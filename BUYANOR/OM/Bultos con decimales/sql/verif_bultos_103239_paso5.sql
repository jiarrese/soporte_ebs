/* BUYANOR - Pedido 103239 - PASO 5: verificacion final (solo SELECT, sesion nueva)
   Salida: D:\soporte_ebs\BUYANOR\OM\Bultos con decimales\salidas\verif_bultos_103239_paso5.txt */
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET LINESIZE 4000
SET PAGESIZE 50000
WHENEVER SQLERROR CONTINUE

SPOOL "D:\soporte_ebs\BUYANOR\OM\Bultos con decimales\salidas\verif_bultos_103239_paso5.txt"

BEGIN
  dbms_session.set_nls('NLS_TERRITORY','"ARGENTINA"');
  dbms_session.set_nls('NLS_LANGUAGE','"LATIN AMERICAN SPANISH"');
  mo_global.set_policy_context('S', 824);
  fnd_global.apps_initialize(6545,56339,7004);
END;
/

PROMPT >>> 1. Factura
SELECT customer_trx_line_id, quantity_invoiced, unit_selling_price, extended_amount
  FROM ra_customer_trx_lines_all WHERE customer_trx_line_id = 270132304;
SELECT COUNT(*) zx_lineas, MIN(trx_line_quantity) qty_min, MAX(trx_line_quantity) qty_max
  FROM zx_lines WHERE application_id = 222 AND trx_id = 10100089 AND trx_line_id = 270132304;

PROMPT >>> 2. Remito
SELECT delivery_detail_id, shipped_quantity, shipped_quantity2, net_weight, gross_weight, last_update_date
  FROM wsh_delivery_details WHERE delivery_detail_id = 24859810;
SELECT delivery_id, waybill, net_weight, gross_weight, last_update_date
  FROM wsh_new_deliveries WHERE delivery_id = 12033943;

PROMPT ===== FIN =====
SPOOL OFF
