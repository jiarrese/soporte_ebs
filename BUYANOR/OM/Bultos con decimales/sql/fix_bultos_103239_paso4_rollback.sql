/* =====================================================================
   BUYANOR - Pedido 103239 - ROLLBACK del paso 4 (restaura desde backups BOLINF)
   Usar solo si hay que volver atras despues del COMMIT del paso 4.
   Salida: D:\soporte_ebs\BUYANOR\OM\Bultos con decimales\salidas\fix_bultos_103239_paso4_rollback.txt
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

SPOOL "D:\soporte_ebs\BUYANOR\OM\Bultos con decimales\salidas\fix_bultos_103239_paso4_rollback.txt"

BEGIN
  dbms_session.set_nls('NLS_TERRITORY','"ARGENTINA"');
  dbms_session.set_nls('NLS_LANGUAGE','"LATIN AMERICAN SPANISH"');
  mo_global.set_policy_context('S', 824);
  fnd_global.apps_initialize(6545,56339,7004);
END;
/

PROMPT >>> 1. Restauracion
BEGIN
  UPDATE ra_customer_trx_lines_all t
     SET (quantity_invoiced, quantity_ordered, unit_selling_price, last_update_date) =
         (SELECT b.quantity_invoiced, b.quantity_ordered, b.unit_selling_price, b.last_update_date
            FROM bolinf.bkp_ractl_103239_20261126 b WHERE b.customer_trx_line_id = t.customer_trx_line_id)
   WHERE t.customer_trx_line_id = 270132304;
  dbms_output.put_line('RA_CUSTOMER_TRX_LINES_ALL : '||SQL%ROWCOUNT);

  -- WSH: valores originales fijos (los backups bkp_wdd/bkp_wnd quedaron con valores ya corregidos)
  UPDATE wsh_delivery_details
     SET requested_quantity = 48.9, shipped_quantity = 48.9, picked_quantity = 48.9,
         requested_quantity2 = 244.5, shipped_quantity2 = 244.5, picked_quantity2 = 244.5,
         net_weight = 48.9, gross_weight = 48.9, last_update_date = SYSDATE
   WHERE delivery_detail_id = 24859810
     AND shipped_quantity = 48;
  dbms_output.put_line('WSH_DELIVERY_DETAILS      : '||SQL%ROWCOUNT);

  UPDATE wsh_new_deliveries
     SET net_weight = 78.9, gross_weight = 78.9, last_update_date = SYSDATE
   WHERE delivery_id = 12033943
     AND gross_weight = 78;
  dbms_output.put_line('WSH_NEW_DELIVERIES        : '||SQL%ROWCOUNT);

  UPDATE zx_lines t
     SET (trx_line_quantity, unit_price) =
         (SELECT b.trx_line_quantity, b.unit_price FROM bolinf.bkp_zxl_103239_20261126 b WHERE b.tax_line_id = t.tax_line_id)
   WHERE t.tax_line_id IN (SELECT tax_line_id FROM bolinf.bkp_zxl_103239_20261126);
  dbms_output.put_line('ZX_LINES                  : '||SQL%ROWCOUNT);

  UPDATE zx_lines_det_factors t
     SET (trx_line_quantity, unit_price) =
         (SELECT b.trx_line_quantity, b.unit_price FROM bolinf.bkp_zxdf_103239_20261126 b
           WHERE b.application_id = t.application_id AND b.trx_id = t.trx_id AND b.trx_line_id = t.trx_line_id
             AND b.trx_level_type = t.trx_level_type AND b.entity_code = t.entity_code AND b.event_class_code = t.event_class_code)
   WHERE t.application_id = 222 AND t.trx_id = 10100089 AND t.trx_line_id = 270132304
     AND EXISTS (SELECT 1 FROM bolinf.bkp_zxdf_103239_20261126);
  dbms_output.put_line('ZX_LINES_DET_FACTORS      : '||SQL%ROWCOUNT);
END;
/

PROMPT >>> 2. Verificacion (debe volver a 48,9)
SELECT customer_trx_line_id, quantity_invoiced, unit_selling_price, extended_amount
  FROM ra_customer_trx_lines_all WHERE customer_trx_line_id = 270132304;
SELECT delivery_detail_id, shipped_quantity, shipped_quantity2, gross_weight
  FROM wsh_delivery_details WHERE delivery_detail_id = 24859810;

PROMPT >>> *** SIN COMMIT: revisar y ejecutar COMMIT en esta sesion ***
PROMPT ===== FIN =====
SPOOL OFF
