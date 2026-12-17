/* =====================================================================
   BUYANOR (org_id 824) - Pedido 103239 - PASO 4b: REMITO (WSH)
   Ejecutar DESPUES de haber hecho COMMIT del paso 4 (factura).
   Remito R-0039-00072025  delivery_id 12033943  detalle 24859810
   PH10166 48,9 Un / 244,5 Kg -> 48 Un / 240 Kg ; peso entrega 78,9 -> 78
   Los backups bkp_wdd / bkp_wnd del paso 4 quedaron vacios: aca se cargan.
   El script NO hace COMMIT.
   Salida: D:\soporte_ebs\BUYANOR\OM\Bultos con decimales\salidas\fix_bultos_103239_paso4b.txt
   ===================================================================== */
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET LINESIZE 4000
SET PAGESIZE 50000
SET SERVEROUTPUT ON SIZE UNLIMITED
WHENEVER SQLERROR CONTINUE

SPOOL "D:\soporte_ebs\BUYANOR\OM\Bultos con decimales\salidas\fix_bultos_103239_paso4b.txt"

BEGIN
  dbms_session.set_nls('NLS_TERRITORY','"ARGENTINA"');
  dbms_session.set_nls('NLS_LANGUAGE','"LATIN AMERICAN SPANISH"');
  mo_global.set_policy_context('S', 824);
  fnd_global.apps_initialize(6545,56339,7004);
END;
/

PROMPT >>> 0. Control: factura del paso 4 ya commiteada (esperado 48 / 30107.04)
SELECT customer_trx_line_id, quantity_invoiced, unit_selling_price, extended_amount
  FROM ra_customer_trx_lines_all WHERE customer_trx_line_id = 270132304;

PROMPT >>> 1. Backups (carga en tablas BOLINF del paso 4)
BEGIN
  INSERT INTO bolinf.bkp_wdd_103239_20261126
  SELECT * FROM wsh_delivery_details
   WHERE delivery_detail_id = 24859810
     AND NOT EXISTS (SELECT 1 FROM bolinf.bkp_wdd_103239_20261126);
  dbms_output.put_line('BKP WDD insertadas: '||SQL%ROWCOUNT||' (esperado 1)');
  INSERT INTO bolinf.bkp_wnd_103239_20261126
  SELECT * FROM wsh_new_deliveries
   WHERE delivery_id = 12033943
     AND NOT EXISTS (SELECT 1 FROM bolinf.bkp_wnd_103239_20261126);
  dbms_output.put_line('BKP WND insertadas: '||SQL%ROWCOUNT||' (esperado 1)');
END;
/
SELECT 'WDD' t, COUNT(*) filas FROM bolinf.bkp_wdd_103239_20261126 UNION ALL
SELECT 'WND'  , COUNT(*) FROM bolinf.bkp_wnd_103239_20261126;

PROMPT >>> 2. PRE
SELECT delivery_detail_id, requested_quantity, shipped_quantity, picked_quantity,
       requested_quantity2, shipped_quantity2, picked_quantity2, net_weight, gross_weight
  FROM wsh_delivery_details WHERE delivery_detail_id = 24859810;
SELECT delivery_id, waybill, net_weight, gross_weight FROM wsh_new_deliveries WHERE delivery_id = 12033943;

PROMPT >>> 3. Updates
BEGIN
  UPDATE wsh_delivery_details
     SET requested_quantity  = 48,
         shipped_quantity    = 48,
         picked_quantity     = 48,
         requested_quantity2 = 240,
         shipped_quantity2   = 240,
         picked_quantity2    = 240,
         net_weight          = 48,
         gross_weight        = 48,
         last_update_date    = SYSDATE
   WHERE delivery_detail_id = 24859810
     AND shipped_quantity = 48.9;
  dbms_output.put_line('WSH_DELIVERY_DETAILS : '||SQL%ROWCOUNT||' (esperado 1)');

  UPDATE wsh_new_deliveries
     SET net_weight       = 78,
         gross_weight     = 78,
         last_update_date = SYSDATE
   WHERE delivery_id = 12033943
     AND gross_weight = 78.9;
  dbms_output.put_line('WSH_NEW_DELIVERIES   : '||SQL%ROWCOUNT||' (esperado 1)');
END;
/

PROMPT >>> 4. POST
SELECT delivery_detail_id, requested_quantity, shipped_quantity, picked_quantity,
       requested_quantity2, shipped_quantity2, picked_quantity2, net_weight, gross_weight
  FROM wsh_delivery_details WHERE delivery_detail_id = 24859810;
SELECT delivery_id, waybill, net_weight, gross_weight FROM wsh_new_deliveries WHERE delivery_id = 12033943;

PROMPT >>> 5. Fuente de impresion FE (dba_source)
SELECT owner, line, TRIM(text) text
  FROM dba_source
 WHERE name = 'XX_FE_PROCEDURES_PK'
   AND type = 'PACKAGE BODY'
   AND (UPPER(text) LIKE '%QUANTITY%' OR UPPER(text) LIKE '%UNIT_SELLING_PRICE%')
 ORDER BY owner, line;

PROMPT >>> *** SIN COMMIT: revisar y ejecutar COMMIT o ROLLBACK en esta sesion ***
PROMPT ===== FIN =====
SPOOL OFF
