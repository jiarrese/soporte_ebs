BEGIN
    dbms_session.set_nls ('NLS_TERRITORY', '"ARGENTINA"');
    dbms_session.set_nls ('NLS_LANGUAGE', '"LATIN AMERICAN SPANISH"');
    mo_global.set_policy_context ('S', 1727);
END;


--# XLA ERRORS

SELECT * FROM XLA_ACCOUNTING_ERRORS
WHERE APPLICATION_ID=555 and message_number=95318
and request_id = 215512041

--# XE
SELECT * FROM XLA_EVENTS WHERE EVENT_ID IN
(SELECT EVENT_ID FROM XLA_ACCOUNTING_ERRORS
WHERE APPLICATION_ID=555 and message_number=95318 
and request_id = 215512041) AND APPLICATION_ID=555

--# XTE
SELECT * FROM XLA.XLA_TRANSACTION_ENTITIES
WHERE ENTITY_ID IN
(SELECT ENTITY_ID FROM XLA_ACCOUNTING_ERRORS
WHERE APPLICATION_ID=555 and message_number=95318 
and request_id = 215512041) AND APPLICATION_ID=555

--# XAH
SELECT * FROM XLA_AE_HEADERS
WHERE AE_HEADER_ID IN
(SELECT AE_HEADER_ID FROM XLA_ACCOUNTING_ERRORS WHERE APPLICATION_ID=555 and message_number=95318 ) AND APPLICATION_ID=555

--# XAL
SELECT * FROM XLA_AE_LINES
WHERE AE_HEADER_ID IN
(SELECT AE_HEADER_ID FROM XLA_ACCOUNTING_ERRORS
WHERE APPLICATION_ID=555 and message_number=95318 )AND APPLICATION_ID=555

--# XDL
SELECT * FROM XLA_DISTRIBUTION_LINKS
WHERE EVENT_ID IN
(SELECT EVENT_ID FROM XLA_ACCOUNTING_ERRORS
WHERE APPLICATION_ID=555 and message_number=95318 
and request_id = 215512041)AND APPLICATION_ID=555


--# MMT
SELECT distinct organization_id
FROM MTL_MATERIAL_TRANSACTIONS
WHERE TRANSACTION_ID IN
(SELECT SOURCE_ID_INT_1 FROM XLA.XLA_TRANSACTION_ENTITIES
WHERE ENTITY_ID IN
(SELECT ENTITY_ID FROM XLA_ACCOUNTING_ERRORS
WHERE APPLICATION_ID=555 and message_number=95318
AND request_id = 215512123 )AND APPLICATION_ID=555
 )

/*
--# MTA
SELECT * FROM MTL_TRANSACTION_ACCOUNTS
WHERE TRANSACTION_ID IN
(SELECT SOURCE_ID_INT_1 FROM XLA.XLA_TRANSACTION_ENTITIES
WHERE ENTITY_ID IN
(SELECT ENTITY_ID FROM XLA_ACCOUNTING_ERRORS
WHERE APPLICATION_ID=555 and message_number=95318
AND request_id = 215510273 ) AND APPLICATION_ID=555
AND ENTITY_CODE='INVENTORY' )



--# WT
SELECT * FROM WIP_TRANSACTIONS
WHERE TRANSACTION_ID IN
(SELECT SOURCE_ID_INT_1 FROM XLA.XLA_TRANSACTION_ENTITIES
WHERE ENTITY_ID IN
(SELECT ENTITY_ID FROM XLA_ACCOUNTING_ERRORS
WHERE APPLICATION_ID=707 and message_number=95318 ) AND APPLICATION_ID=707
AND ENTITY_CODE='WIP_ACCOUNTING_EVENTS' )


--# WTA
SELECT * FROM WIP_TRANSACTION_ACCOUNTS
WHERE TRANSACTION_ID IN
(SELECT SOURCE_ID_INT_1 FROM XLA.XLA_TRANSACTION_ENTITIES
WHERE ENTITY_ID IN
(SELECT ENTITY_ID FROM XLA_ACCOUNTING_ERRORS
WHERE APPLICATION_ID=707 and message_number=95318 ) AND APPLICATION_ID=707
AND ENTITY_CODE='WIP_ACCOUNTING_EVENTS' )


--# RT
SELECT * FROM RCV_TRANSACTIONS
WHERE TRANSACTION_ID IN
(SELECT SOURCE_ID_INT_1 FROM XLA.XLA_TRANSACTION_ENTITIES
WHERE ENTITY_ID IN
(SELECT ENTITY_ID FROM XLA_ACCOUNTING_ERRORS
WHERE APPLICATION_ID=707 and message_number=95318 ) AND APPLICATION_ID=707
AND ENTITY_CODE='RCV_ACCOUNTING_EVENTS' )

--# RRSL
SELECT * FROM RCV_RECEIVING_SUB_LEDGER
WHERE RCV_TRANSACTION_ID IN
(SELECT SOURCE_ID_INT_1 FROM XLA.XLA_TRANSACTION_ENTITIES
WHERE ENTITY_ID IN
(SELECT ENTITY_ID FROM XLA_ACCOUNTING_ERRORS
WHERE APPLICATION_ID=707 and message_number=95318 ) AND APPLICATION_ID=707
AND ENTITY_CODE='RCV_ACCOUNTING_EVENTS' )

--# RAE
SELECT * FROM RCV_ACCOUNTING_EVENTS
WHERE RCV_TRANSACTION_ID IN
(SELECT SOURCE_ID_INT_1 FROM XLA.XLA_TRANSACTION_ENTITIES
WHERE ENTITY_ID IN
(SELECT ENTITY_ID FROM XLA_ACCOUNTING_ERRORS
WHERE APPLICATION_ID=707 and message_number=95318 )AND APPLICATION_ID=707
AND ENTITY_CODE='RCV_ACCOUNTING_EVENTS' )

*/

select *
from mtl_material_transactions
where 1=1
and transaction_source_id  is not null
--and transaction_id = 169068246
and creation_date >= to_date('01072025', 'ddmmyyyy')
and transfer_subinventory = 'BWM'

select *
from mtl_transaction_types
where transaction_type_id in (
SELECT transaction_type_id
FROM MTL_MATERIAL_TRANSACTIONS
WHERE TRANSACTION_ID IN
(SELECT SOURCE_ID_INT_1 FROM XLA.XLA_TRANSACTION_ENTITIES
WHERE ENTITY_ID IN
(SELECT ENTITY_ID FROM XLA_ACCOUNTING_ERRORS
WHERE APPLICATION_ID=555 and message_number=95318
AND request_id = 215512041 )AND APPLICATION_ID=555
 )
)


select *
from mtl_parameters
where organization_id in (
1772,
1748,
2060
)

SELECT distinct transaction_type_id
FROM MTL_MATERIAL_TRANSACTIONS
WHERE TRANSACTION_ID IN
(SELECT SOURCE_ID_INT_1 FROM XLA.XLA_TRANSACTION_ENTITIES
WHERE ENTITY_ID IN
(SELECT ENTITY_ID FROM XLA_ACCOUNTING_ERRORS
WHERE APPLICATION_ID=555 and message_number=95318
AND request_id = 215512041 )AND APPLICATION_ID=555
 )

Internal Order Pick
Sales Order Pick

07.10501001.23.00000.0000.00

select *
from mtl_system_items
where inventory_item_id = 502191

https://support.oracle.com/epmos/faces/DocumentDisplay?_afrLoop=472117448602372&id=1367223.1&_afrWindowMode=0&_adf.ctrl-state=154ale45cz_239

select * from xla_seg_rules_b


SELECT *
FROM HR_OPERATING_UNITS
WHERE ORGANIZATION_ID = 824

select * from gmf_xla_extract_headers


where entity_code = 'XX_SUBINV_XFER';

select * from gmf_xla_extract_headers
--WHERE ACCOUNTED_FLAG = 'N'
WHERE 1=1 
--AND transaction_id = &TXN_ID
--AND ACCOUNTED_FLAG = 'N'
AND EVENT_CLASS_CODE = 'SUBINV_XFER'
AND EVENT_TYPE_CODE = 'SO_STAGING_XFER'
AND OPERATING_UNIT = 824
AND ENTITY_CODE = 'INVENTORY'
ORDER BY CREATION_DATE DESC;

SELECT * FROM gmf_xla_extract_lines
WHERE header_id IN
(SELECT header_id
FROM gmf_xla_extract_headers geh
WHERE geh.transaction_id =&TXN_ID);


SELECT *
FROM MTL_MATERIAL_TRANSACTIONS
WHERE TRANSACTION_ID = 392535

select *
from gmf_xla_extract_headers
where event_class_code = 'SUBINV_XFER'
and event_type_code = 'SO_STAGING_XFER'
and operating_unit = 824
order by last_update_date desc


select *
from gmf_xla_extract_headers
where header_id  =18773272



/* CURSOR CON LOS QUE HAY QUE ARREGLAR */ 

update (
SELECT x.*,
       x.ROWID,
       (SELECT DISTINCT TRANSACTION_ACCOUNT_ID
          FROM apps.gmf_xla_extract_lines y
         WHERE y.header_id = x.header_id AND y.TRANSACTION_ACCOUNT_ID != 0)
           ccid
  FROM apps.gmf_xla_extract_lines x
 WHERE     x.TRANSACTION_ACCOUNT_ID = 0
       AND header_id IN
               (SELECT header_id
                  FROM apps.gmf_xla_extract_headers geh
                 WHERE geh.transaction_id IN
                           (SELECT TRANSACTION_ID
                              FROM MTL_MATERIAL_TRANSACTIONS
                             WHERE TRANSACTION_ID IN
                                       (SELECT SOURCE_ID_INT_1
                                          FROM XLA.XLA_TRANSACTION_ENTITIES
                                         WHERE     ENTITY_ID IN
                                                       (SELECT ENTITY_ID
                                                          FROM XLA_ACCOUNTING_ERRORS
                                                         WHERE     APPLICATION_ID =
                                                                   555
                                                               AND message_number =
                                                                   95318
                                                               AND request_id =
                                                                   215512182) -- REEMPLAZAR CON EL REQUEST_ID DEL ULTIMO Programa Contable EJECUTADO
                                               AND APPLICATION_ID = 555)))
) set TRANSACTION_ACCOUNT_ID = ccid;


SELECT x.*,
       x.ROWID       
  FROM apps.gmf_xla_extract_lines x
 WHERE 1=1
       AND header_id IN
               (SELECT header_id
                  FROM apps.gmf_xla_extract_headers geh
                 WHERE geh.transaction_id IN
                           (SELECT TRANSACTION_ID
                              FROM MTL_MATERIAL_TRANSACTIONS
                             WHERE TRANSACTION_ID IN
                                       (SELECT SOURCE_ID_INT_1
                                          FROM XLA.XLA_TRANSACTION_ENTITIES
                                         WHERE     ENTITY_ID IN
                                                       (SELECT ENTITY_ID
                                                          FROM XLA_ACCOUNTING_ERRORS
                                                         WHERE     APPLICATION_ID =
                                                                   555
                                                               AND message_number =
                                                                   95318
                                                               AND request_id =
                                                                   215512182) -- REEMPLAZAR CON EL REQUEST_ID DEL ULTIMO Programa Contable EJECUTADO
                                               AND APPLICATION_ID = 555)));

select * from gl_code_combinations_kfv
WHERE code_combination_id IN (
42387,
1770612,
1513433
)

07.10501001.22.00000.0000.00

select transaction_type_id
from mtl_material_transactions
where transaction_id in (13245540,  169112387)


select *
from mtl_transaction_types
where transaction_type_id in (
53,
52
)

select *
from mtl_parameters
where organization_id in (
1772,
1748,
2060
)