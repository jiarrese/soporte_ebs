-- Cambiar el numero de remito de una entrega (y de su factura, si ya esta facturada)
-- Reemplazar en las 3 sentencias:
--   3796714          -> numero de entrega
--   T-9999-00000154  -> remito actual
--   R-0003-00006603  -> remito nuevo

UPDATE wsh.wsh_new_deliveries
   SET waybill          = 'R-0003-00006603',
       last_update_date = SYSDATE
 WHERE name    = '3796714'
   AND waybill = 'T-9999-00000154';

UPDATE ar.ra_customer_trx_all
   SET waybill_number   = 'R-0003-00006603',
       last_update_date = SYSDATE
 WHERE waybill_number = 'T-9999-00000154'
   AND customer_trx_id IN (SELECT customer_trx_id
                             FROM ar.ra_customer_trx_lines_all
                            WHERE interface_line_context    = 'ORDER ENTRY'
                              AND interface_line_attribute3 = '3796714');

-- Control
SELECT delivery_id, name, waybill
  FROM wsh.wsh_new_deliveries
 WHERE delivery_id = 3796714;

SELECT customer_trx_id, trx_number, waybill_number
  FROM ar.ra_customer_trx_all
 WHERE customer_trx_id = 4675753;

COMMIT;
