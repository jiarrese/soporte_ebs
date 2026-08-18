xx_wms_intergrations_pk.subinv_transfer

SELECT 
    temp.subinv_orig               subinv_orig_e
  , temp.locator_orig               locator_orig_e 
  , temp.subinv_dest              subinv_dest_e
  , temp.locator_dest              locator_dest_e
  , temp.item_code                 item_code_e
  , temp.item_lot                     item_lot_e 
  , temp.parent_lot_number    parent_lot_number_e
  , temp.quantity                     quantity_e 
  , temp.uom                           uom_e
  , temp.errormsg                   error_message_e 

select distinct errormsg
FROM XX_INV_SUBINV_TRANSFER_WMS temp
 WHERE temp.status    = 'ERROR'
   AND     temp.request_id          = :p_conc_request_id
   AND     temp.errormsg   IS NOT NULL
 ORDER BY 
    temp.subinv_orig
  , temp.locator_orig
  , temp.item_code
  
  
  
SELECT count(1)
--    temp.subinv_orig               subinv_orig_p
--  , temp.locator_orig               locator_orig_p 
--  , temp.subinv_dest              subinv_dest_p
--  , temp.locator_dest              locator_dest_p
--  , temp.item_code                 item_code_p
--  , temp.item_lot                     item_lot_p 
--  , temp.parent_lot_number    parent_lot_number_p
--  , temp.quantity                     quantity_p 
--  , temp.uom                           uom_p
--  , temp.errormsg                   error_message_p 
FROM XX_INV_SUBINV_TRANSFER_WMS temp
 WHERE temp.status    = 'PROCESSED'
   AND     temp.request_id          = :p_conc_request_id
   AND     temp.errormsg   IS NULL
 ORDER BY 
    temp.subinv_orig
  , temp.locator_orig
  , temp.item_code




SELECT 
    temp.subinv_orig               subinv_orig_p
  , temp.locator_orig               locator_orig_p 
  , temp.subinv_dest              subinv_dest_p
  , temp.locator_dest              locator_dest_p
  , temp.item_code                 item_code_p
  , temp.item_lot                     item_lot_p 
  , temp.parent_lot_number    parent_lot_number_p
  , temp.quantity                     quantity_p 
  , temp.uom                           uom_p
  , temp.errormsg                   error_message_p 
FROM XX_INV_SUBINV_TRANSFER_WMS temp
 WHERE temp.status    = 'PROCESSED'
   AND     temp.request_id          = :p_conc_request_id
   AND     temp.errormsg   IS NULL
 ORDER BY 
    temp.subinv_orig
  , temp.locator_orig
  , temp.item_code



truncate table bolinf.XX_INV_SUBINV_TRANSFER_WMS;


select * 
from bolinf.XX_INV_SUBINV_TRANSFER_WMS

select sysdate from dual;

select *
from XX_INV_SUBINV_TRANSFER_WMS;