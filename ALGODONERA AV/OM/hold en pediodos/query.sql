BEGIN
    dbms_session.set_nls ('NLS_TERRITORY', '"ARGENTINA"');
    dbms_session.set_nls ('NLS_LANGUAGE', '"LATIN AMERICAN SPANISH"');
    mo_global.set_policy_context ('S', 84);   
END;


SELECT application_id, message_number, message_name, message_text, language_code
FROM   fnd_new_messages
WHERE  UPPER(message_text) LIKE '%APLIC%WAREHOUSE%'
   
   
SELECT hold_id, name, description, type_code, hold_entity_code, enabled_flag
FROM   oe_hold_definitions
WHERE  UPPER(name) LIKE '%WAREHOUSE%' OR UPPER(description) LIKE '%WAREHOUSE%';

-- fuentes/holds aplicados a este pedido (cambiá el header_id)
SELECT hs.hold_source_id, hs.hold_id, hd.name, hs.hold_entity_code,
       hs.hold_entity_id, hs.released_flag, hs.creation_date, hs.created_by
FROM   oe_hold_sources_all hs
JOIN   oe_hold_definitions hd ON hd.hold_id = hs.hold_id
WHERE  UPPER(hd.name) LIKE '%WAREHOUSE%';


SELECT hs.hold_source_id, hs.hold_id, hd.name, hs.hold_entity_code,
       hs.hold_entity_id, hs.released_flag, hs.creation_date, hs.created_by
FROM   oe_hold_sources_all hs
JOIN   oe_hold_definitions hd ON hd.hold_id = hs.hold_id
WHERE  UPPER(hd.name) LIKE '%WAREHOUSE%';



select *
from dba_source
where upper(text) like '%SE APLIC%'
AND NAME LIKE 'XX%'


select *
from OE_PC_CONSTRAINT_CNDS_V
where user_message like '%Warehouse%'

SELECT wap.process_name, --wac.activity_name, 
wac.function--, wac.activity_item_type
FROM   wf_activities_vl wac
JOIN   wf_process_activities wpa ON wpa.activity_name = wac.name
                                AND wpa.activity_item_type = wac.item_type
JOIN   wf_activities_vl wap ON wap.name = wpa.process_name
WHERE  wac.item_type = 'OEOL'
  AND (UPPER(wac.function) LIKE '%XX%'
    OR UPPER(wac.function) LIKE '%HOLD%'
    OR UPPER(wac.function) LIKE '%RETEN%');
    
    
SELECT hs.hold_source_id,
       hs.hold_id,
       hd.name              hold_name,
       hd.description,
       hs.hold_entity_code,            -- C=Cliente, O=Pedido, I=Item, W=Almacén, S=Ship-To, B=Bill-To, OT=Tipo Pedido
       hs.hold_entity_id,
       hs.hold_entity_id2,
       hs.released_flag,
       hs.hold_until_date,
       hs.creation_date,
       hs.created_by
FROM   oe_hold_sources_all hs
JOIN   oe_hold_definitions hd ON hd.hold_id = hs.hold_id
WHERE  hs.released_flag = 'N'
ORDER  BY hs.creation_date DESC;


SELECT oh.order_hold_id, oh.header_id, oh.line_id, oh.hold_source_id,
       hs.hold_id, hd.name hold_name, hs.hold_entity_code,
       oh.released_flag, oh.creation_date, oh.created_by
FROM   oe_order_holds_all  oh
JOIN   oe_hold_sources_all hs ON hs.hold_source_id = oh.hold_source_id
JOIN   oe_hold_definitions hd ON hd.hold_id        = hs.hold_id
WHERE  oh.header_id = (SELECT header_id FROM oe_order_headers WHERE order_number = '21200')
ORDER  BY oh.line_id;

SELECT *--hold_id, name, description, type_code, hold_entity_code
FROM   oe_hold_definitions
ORDER  BY hold_id;


-- Regla de crédito en el tipo de pedido
SELECT ott.name tipo_pedido, t.credit_check_rule_id, ccr.name regla_credito
FROM   oe_transaction_types_tl  ott
JOIN   oe_transaction_types_all t   ON t.transaction_type_id = ott.transaction_type_id
LEFT   JOIN oe_credit_check_rules ccr ON ccr.credit_check_rule_id = t.credit_check_rule_id
WHERE  ott.name = 'Venta Tejidos 0037'
  AND  ott.language = USERENV('LANG');

-- Flag de crédito en la condición de pago "4 Dias"
SELECT *
FROM   ra_terms_tl
WHERE  name LIKE '4 Dias%' AND language = USERENV('LANG');


SELECT hold_source_id, hold_id, hold_entity_code, hold_entity_id, hold_entity_id2,
       released_flag, hold_until_date, creation_date, created_by, last_update_date, last_updated_by
FROM   oe_hold_sources_all
WHERE  hold_source_id = 1041;

-- resolver el almacén (entity W = organization_id)
SELECT organization_id, organization_code, organization_name
FROM   org_organization_definitions
WHERE  organization_id = &hold_entity_id;   -- el de la fila de arriba

SELECT * FROM oe_hold_sources_all WHERE hold_source_id = 1041;