BEGIN
    dbms_session.set_nls ('NLS_TERRITORY', '"ARGENTINA"');
    dbms_session.set_nls ('NLS_LANGUAGE', '"LATIN AMERICAN SPANISH"');
    mo_global.set_policy_context ('S', 83);
    fnd_global.apps_initialize(6545,56339,7004);  -- AR   
END;

97545.38


/* Formatted on 21/10/2025 14:51:00 (QP5 v5.318) */

  SELECT --RCV_TRANSACTIONS_V.*
         primary_uom as "UDM",
         sys.segment1 as "Artículo",
         item_description as "Descripción Artículo",
         ((SELECT QUANTITY FROM RCV_SUPPLY WHERE RCV_TRANSACTION_ID = RCV_TRANSACTIONS_V.RCV_TRANSACTION_ID)) as "Cantidad",   
         po_unit_price as "Precio Unitario",
         currency_code as "Moneda",
         currency_conversion_rate as "Tipo de Cambio",
         current_location as "Dirección",
         source as "Proveedor",
         order_type as "Tipo Pedido",
         order_number as "Pedido",
         po_release_number as "Despacho" ,
         line_number as "Línea",
         po_shipment_number as "Envio"
    FROM RCV_TRANSACTIONS_V RCV_TRANSACTIONS_V,
         mtl_system_items sys
   WHERE     receipt_source_code IN ('INVENTORY', 'INTERNAL ORDER', 'VENDOR')
         AND (RCV_TRANSACTIONS_V.TO_ORGANIZATION_ID = 104)
         and RCV_TRANSACTIONS_V.item_id = sys.inventory_item_id (+)
         and RCV_TRANSACTIONS_V.TO_ORGANIZATION_ID = sys.organization_id (+)
--         and order_number  IN (
--         49003,
--47135,
--48193,
--51903,
--51903,
--50637,
--49258,
--49258,
--54376,
--54376,
--55293,
--87975,
--58871)
ORDER BY transaction_date DESC, order_number, line_number


select *
from mtl_parameters
where organization_code = 'PAV'


select *
from hr_operating_units


--UPDATE (
select *
from rcv_supply
where rcv_transaction_id in (
SELECT RCV_TRANSACTIONS_V.RCV_TRANSACTION_ID         
    FROM RCV_TRANSACTIONS_V RCV_TRANSACTIONS_V,
         mtl_system_items sys
   WHERE     receipt_source_code IN ('INVENTORY', 'INTERNAL ORDER', 'VENDOR')
         AND (RCV_TRANSACTIONS_V.TO_ORGANIZATION_ID = 104)
         and RCV_TRANSACTIONS_V.item_id = sys.inventory_item_id (+)
         and RCV_TRANSACTIONS_V.TO_ORGANIZATION_ID = sys.organization_id (+)
         and order_number  in (
87975,
55293,
58871,
49003        
)
)
--) SET QUANTITY = 0, TO_ORG_PRIMARY_QUANTITY = 0;