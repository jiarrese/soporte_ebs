/* =====================================================================
   BUYANOR (org_id 824) - Pedido 103239 - PH10166 48,9 Un -> 48 Un
   PASO 4: correccion de cantidades en factura y remito (SIN tocar importes)
     Factura A-0041-00014314  customer_trx_id 10100089  linea 270132304
     Remito  R-0039-00072025  delivery_id 12033943      detalle 24859810
   - Importe de linea 1.445.137,79 NO se modifica.
   - Precio unitario se recalcula: 1.445.137,79 / 48 = 30.107,04
   - Kg: 48 x 5 = 240 ; pesos de entrega 78,9 -> 78
   - NO modifica pedido OM, inventario ni contabilidad.
   El script NO hace COMMIT. Revisar la salida y despues ejecutar COMMIT
   (o ROLLBACK) en la misma sesion de TOAD.
   Rollback posterior al COMMIT: fix_bultos_103239_paso4_rollback.sql
   Salida: D:\soporte_ebs\BUYANOR\OM\Bultos con decimales\salidas\fix_bultos_103239_paso4.txt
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

SPOOL "D:\soporte_ebs\BUYANOR\OM\Bultos con decimales\salidas\fix_bultos_103239_paso4.txt"

PROMPT >>> 0. Fuente de impresion FE: referencias a cantidad/precio en xx_fe_procedures_pk
SELECT owner, type, line, TRIM(text) text
  FROM all_source
 WHERE name = 'XX_FE_PROCEDURES_PK'
   AND type = 'PACKAGE BODY'
   AND (UPPER(text) LIKE '%QUANTITY%' OR UPPER(text) LIKE '%UNIT_SELLING_PRICE%')
 ORDER BY line;

PROMPT >>> 1. Backups en BOLINF
CREATE TABLE bolinf.bkp_ractl_103239_20261126 AS
SELECT * FROM ra_customer_trx_lines_all WHERE customer_trx_line_id = 270132304;

CREATE TABLE bolinf.bkp_wdd_103239_20261126 AS
SELECT * FROM wsh_delivery_details WHERE delivery_detail_id = 24859810;

CREATE TABLE bolinf.bkp_wnd_103239_20261126 AS
SELECT * FROM wsh_new_deliveries WHERE delivery_id = 12033943;

CREATE TABLE bolinf.bkp_zxl_103239_20261126 AS
SELECT * FROM zx_lines WHERE application_id = 222 AND trx_id = 10100089 AND trx_line_id = 270132304;

CREATE TABLE bolinf.bkp_zxdf_103239_20261126 AS
SELECT * FROM zx_lines_det_factors WHERE application_id = 222 AND trx_id = 10100089 AND trx_line_id = 270132304;

SELECT 'RACTL' t, COUNT(*) filas FROM bolinf.bkp_ractl_103239_20261126 UNION ALL
SELECT 'WDD'   , COUNT(*) FROM bolinf.bkp_wdd_103239_20261126 UNION ALL
SELECT 'WND'   , COUNT(*) FROM bolinf.bkp_wnd_103239_20261126 UNION ALL
SELECT 'ZXL'   , COUNT(*) FROM bolinf.bkp_zxl_103239_20261126 UNION ALL
SELECT 'ZXDF'  , COUNT(*) FROM bolinf.bkp_zxdf_103239_20261126;

PROMPT >>> 2. PRE - valores actuales
SELECT customer_trx_line_id, quantity_invoiced, quantity_ordered, unit_selling_price, extended_amount, revenue_amount
  FROM ra_customer_trx_lines_all WHERE customer_trx_line_id = 270132304;
SELECT delivery_detail_id, requested_quantity, shipped_quantity, picked_quantity,
       requested_quantity2, shipped_quantity2, picked_quantity2, net_weight, gross_weight
  FROM wsh_delivery_details WHERE delivery_detail_id = 24859810;
SELECT delivery_id, waybill, net_weight, gross_weight FROM wsh_new_deliveries WHERE delivery_id = 12033943;
SELECT tax_line_id, trx_line_quantity, unit_price, line_amt, tax_amt
  FROM zx_lines WHERE application_id = 222 AND trx_id = 10100089 AND trx_line_id = 270132304;
SELECT trx_line_quantity, unit_price, line_amt
  FROM zx_lines_det_factors WHERE application_id = 222 AND trx_id = 10100089 AND trx_line_id = 270132304;

PROMPT >>> 3. Updates (con guarda sobre valor original)
BEGIN
  UPDATE ra_customer_trx_lines_all
     SET quantity_invoiced  = 48,
         quantity_ordered   = 48,
         unit_selling_price = 30107.04,
         last_update_date   = SYSDATE
   WHERE customer_trx_line_id = 270132304
     AND quantity_invoiced = 48.9;
  dbms_output.put_line('RA_CUSTOMER_TRX_LINES_ALL : '||SQL%ROWCOUNT||' (esperado 1)');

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
  dbms_output.put_line('WSH_DELIVERY_DETAILS      : '||SQL%ROWCOUNT||' (esperado 1)');

  UPDATE wsh_new_deliveries
     SET net_weight       = 78,
         gross_weight     = 78,
         last_update_date = SYSDATE
   WHERE delivery_id = 12033943
     AND gross_weight = 78.9;
  dbms_output.put_line('WSH_NEW_DELIVERIES        : '||SQL%ROWCOUNT||' (esperado 1)');

  UPDATE zx_lines
     SET trx_line_quantity = 48,
         unit_price        = 30107.04
   WHERE application_id = 222
     AND trx_id = 10100089
     AND trx_line_id = 270132304
     AND trx_line_quantity = 48.9;
  dbms_output.put_line('ZX_LINES                  : '||SQL%ROWCOUNT||' (0 si no usa eBTax)');

  UPDATE zx_lines_det_factors
     SET trx_line_quantity = 48,
         unit_price        = 30107.04
   WHERE application_id = 222
     AND trx_id = 10100089
     AND trx_line_id = 270132304
     AND trx_line_quantity = 48.9;
  dbms_output.put_line('ZX_LINES_DET_FACTORS      : '||SQL%ROWCOUNT||' (0 si no usa eBTax)');
END;
/

PROMPT >>> 4. POST - valores nuevos (importes deben quedar iguales)
SELECT customer_trx_line_id, quantity_invoiced, quantity_ordered, unit_selling_price, extended_amount, revenue_amount
  FROM ra_customer_trx_lines_all WHERE customer_trx_line_id = 270132304;
SELECT delivery_detail_id, requested_quantity, shipped_quantity, picked_quantity,
       requested_quantity2, shipped_quantity2, picked_quantity2, net_weight, gross_weight
  FROM wsh_delivery_details WHERE delivery_detail_id = 24859810;
SELECT delivery_id, waybill, net_weight, gross_weight FROM wsh_new_deliveries WHERE delivery_id = 12033943;
SELECT tax_line_id, trx_line_quantity, unit_price, line_amt, tax_amt
  FROM zx_lines WHERE application_id = 222 AND trx_id = 10100089 AND trx_line_id = 270132304;
SELECT trx_line_quantity, unit_price, line_amt
  FROM zx_lines_det_factors WHERE application_id = 222 AND trx_id = 10100089 AND trx_line_id = 270132304;

PROMPT >>> 5. Control: total factura sin cambios (esperado 15.528.213,59 en lineas LINE)
SELECT SUM(extended_amount) total_lineas, COUNT(*) lineas
  FROM ra_customer_trx_lines_all WHERE customer_trx_id = 10100089 AND line_type = 'LINE';

PROMPT >>> *** SIN COMMIT: revisar y ejecutar COMMIT o ROLLBACK en esta sesion ***
PROMPT ===== FIN =====
SPOOL OFF
