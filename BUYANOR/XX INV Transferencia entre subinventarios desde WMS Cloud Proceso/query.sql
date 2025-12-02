

select *
from fnd_concurrent_requests
where request_id = 215692668

/u01/install/APPS/inst/apps/PAAA1I_ebsappbuy/logs/appl/conc/log/PAAA1I_ebsappbuy/l215692668.req
/u01/install/APPS/inst/apps/PAAA1I_ebsappbuy/logs/appl/conc/out/PAAA1I_ebsappbuy/o215692668.xml


 XX_WMS_INTERGRATIONS_PK.SUBINV_TRANSFER
 
 select *
 FROM xx_inv_subinv_transfer_wms 
  WHERE request_id = :p_request_id
  and item_code = 'PA0408'
 

select *
FROM xx_inv_subinv_transfer_wms
  
  WHERE request_id = :p_request_id



    SELECT msi.child_lot_flag
              ,msi.lot_control_code
              ,msi.parent_child_generation_flag
			  ,msi.inventory_item_id
              ,msi.primary_uom_code
--        INTO l_child_lot_flag
--            ,l_lot_control_code
--            ,l_parent_child_generation_flag
--			,l_inventory_item_id
--            ,l_primary_uom
        FROM mtl_system_items  msi
        WHERE msi.segment1 = :item_code
        AND   msi.organization_id = :l_organization_id

 SELECT ORGANIZ_INV, status, item_code, ERRORMSG, trunc(creation_Date), count(1)
  FROM xx_inv_subinv_transfer_wms 
  WHERE request_id = :p_request_id
--  and item_code = 'PA0408'
group by   ORGANIZ_INV, status, item_code, ERRORMSG, trunc(creation_Date)
  
  AND   status = 'PROCESSING'
  
  
  select *
  from mtl_parameters
  where organization_id = 1643
  
--  BPA

select *
from mtl_system_items
where inventory_item_id  =4088756