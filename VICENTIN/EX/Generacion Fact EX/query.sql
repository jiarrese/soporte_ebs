BEGIN
    dbms_session.set_nls ('NLS_TERRITORY', '"ARGENTINA"');
    dbms_session.set_nls ('NLS_LANGUAGE', '"LATIN AMERICAN SPANISH"');
    mo_global.set_policy_context ('S', 83);
    fnd_global.apps_initialize(6545,56339,7004);  -- AR   
END;


XX_EX_FACTURACION_PUB_PK


select *
from ra_interface_lines_all
where org_id = 83
and interface_line_attribute1 = '191'

where creation_date like sysdate

3588
PRE_FAC

XX_EX_FACT_LINES_PK.Check_Fact_Lines

3588
XX_EX_FACTURACION_PUB_PK.GenTrx


SELECT  DISTINCT header_attribute10 group_id
FROM    ra_interface_lines ril
-- ADR 12/02/07
--WHERE   ril.header_attribute1 = facturacion_id
WHERE   ril.header_attribute8 = :facturacion_id
AND     interface_status in ('S','E')

3330


select *
from xx_debug_messages
where creation_date like sysdate
and debug_sequence <= 1673868416


xx_ex_error_pk


SELECT unit_of_measure, uom_code, unit_of_measure_tl
FROM mtl_units_of_measure_vl
WHERE uom_code = '&TU_CODIGO'  -- o UPPER(uom_code) = UPPER('&TU_CODIGO')

select *
from mtl_parameters
where organization_code = 'VRF'


SELECT msi.segment1 item_code,
       msi.primary_uom_code,
       msi.inventory_item_id,
       mu.uom_class,
       muc.uom_code conversion_uom_exists,
       muc.conversion_rate
FROM   mtl_system_items_b msi
       LEFT JOIN mtl_units_of_measure mu 
              ON mu.uom_code = msi.primary_uom_code
       LEFT JOIN mtl_uom_conversions muc 
              ON muc.inventory_item_id = msi.inventory_item_id
             AND muc.uom_code = 'Un'
WHERE  msi.organization_id = 1818
AND    msi.inventory_item_id = 4050662;


select *
from ar_trx_errors_gt

SELECT  ril.interface_line_id,
        ril.inventory_item_id,
        ril.memo_line_id,
        ril.uom_code,
        ril.attribute3          concepto_id,
        ec.concepto,
        ec.utiliza_memo_line_flag,
        ril.unit_selling_price,
        ril.quantity,
        ril.interface_status,
        ril.header_attribute8   facturacion_id,
        ril.header_attribute10  group_id
FROM    ra_interface_lines ril,
        xx_ex_conceptos_all ec
WHERE   ril.header_attribute8 = 3588
AND     ril.attribute3 = ec.concepto_id (+)
ORDER BY ril.interface_line_id;


SELECT  ril.interface_line_id,
        ril.warehouse_id,
        ril.interface_line_attribute10,
        rctt.attribute6  cust_trx_type_warehouse
FROM    ra_interface_lines ril,
        ra_cust_trx_types rctt
WHERE   ril.interface_line_id = 195913151
AND     rctt.cust_trx_type_id = ril.cust_trx_type_id;


SELECT  msi.segment1 item_code,
        msi.primary_uom_code,
        msi.inventory_item_id,
        msi.organization_id,
        mu.uom_class,
        muc.uom_code conversion_uom_exists,
        muc.conversion_rate
FROM    mtl_system_items_b msi
        LEFT JOIN mtl_units_of_measure mu 
               ON mu.uom_code = msi.primary_uom_code
        LEFT JOIN mtl_uom_conversions muc 
               ON muc.inventory_item_id = msi.inventory_item_id
              AND muc.uom_code = 'Un'
WHERE   msi.organization_id = 1790
AND     msi.inventory_item_id = 4050662;


select *
from mtl_parameters
where organization_id = 1790

SELECT cust_trx_type_id, name, attribute6
FROM   ra_cust_trx_types
WHERE  cust_trx_type_id = (
    SELECT cust_trx_type_id FROM ra_interface_lines WHERE interface_line_id = 195913151
);