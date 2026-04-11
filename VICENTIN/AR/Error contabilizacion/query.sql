BEGIN
    dbms_session.set_nls ('NLS_TERRITORY', '"ARGENTINA"');
    dbms_session.set_nls ('NLS_LANGUAGE', '"LATIN AMERICAN SPANISH"');
    mo_global.set_policy_context ('S', 83);
    fnd_global.apps_initialize(6545,56339,7004);  -- AR   
END;

-- Estado del evento en XLA
SELECT 
--       xe.event_id,
--       xe.event_type_code,
--       xe.event_status_code,      -- 'U'=Unprocessed, 'P'=Processed, 'I'=Invalid
--       xe.process_status_code,    -- 'U','R','P','E' (Error)
--       xe.on_hold_flag,
--       xte.entity_code,
--       xte.source_id_int_1        -- CUSTOMER_TRX_ID para AR Invoices
       xe.*
FROM   xla.xla_events            xe
JOIN   xla.xla_transaction_entities xte
       ON xte.entity_id      = xe.entity_id
      AND xte.application_id = xe.application_id
WHERE  xe.event_id       = 221460984
AND    xe.application_id = 222;  -- 222 = AR


-- Verificar si tiene header en XLA
SELECT ae_header_id,
       accounting_entry_status_code,  -- 'F'=Final, 'D'=Draft, 'I'=Invalid
       gl_transfer_status_code,
       event_id
FROM   xla.xla_ae_headers
WHERE  event_id       = 221460984
AND    application_id = 222;


-- Verificar líneas huérfanas
SELECT ae_line_num,
       accounting_class_code,
       entered_dr, entered_cr,
       accounted_dr, accounted_cr,
       ae_header_id
FROM   xla.xla_ae_lines
WHERE  ae_header_id IN (
    SELECT ae_header_id FROM xla.xla_ae_headers
    WHERE event_id in (221460984)
);


-- Encontrar la factura AR del evento
SELECT rct.trx_number,
       rct.trx_date,
       rct.customer_trx_id,
       rct.complete_flag,
       rct.status_trx,
       xte.source_id_int_1,
       xe.event_id
FROM   xla.xla_events             xe
JOIN   xla.xla_transaction_entities xte
       ON xte.entity_id = xe.entity_id AND xte.application_id = 222
JOIN   ar.ra_customer_trx_all     rct
       ON rct.customer_trx_id = xte.source_id_int_1
WHERE  xe.event_id = 221460984;




select x.*, x.rowid
from xla.xla_events x
where EVENT_ID = 221460984

select *
from xla.xla_transaction_entities
where source_id_int_1 = 4660657

select *
from fnd_concurrent_requests
where request_id = 132175233

Insert into APPS.XLA_EVENTS
   (EVENT_ID, APPLICATION_ID, EVENT_TYPE_CODE, EVENT_DATE, ENTITY_ID, 
    EVENT_STATUS_CODE, PROCESS_STATUS_CODE, EVENT_NUMBER, ON_HOLD_FLAG, CREATION_DATE, 
    CREATED_BY, LAST_UPDATE_DATE, LAST_UPDATED_BY, LAST_UPDATE_LOGIN, PROGRAM_UPDATE_DATE, 
    PROGRAM_APPLICATION_ID, PROGRAM_ID, TRANSACTION_DATE, BUDGETARY_CONTROL_FLAG)
 Values
   (221460984, 222, 'INV_CREATE', TO_DATE('13/3/2026', 'DD/MM/YYYY'), 214080211, 
    'U', 'U', 1, 'N', TO_DATE('13/3/2026 07:45:13', 'DD/MM/YYYY HH24:MI:SS'), 
    1119, TO_DATE('1/4/2026 14:34:52', 'DD/MM/YYYY HH24:MI:SS'), 1095, 140673429, TO_DATE('13/3/2026 07:51:21', 'DD/MM/YYYY HH24:MI:SS'), 
    -1, -1, TO_DATE('13/3/2026', 'DD/MM/YYYY'), 'N');


SELECT x.*, x.rowid
FROM RA_CUSTOMER_TRX_ALL x
WHERE CUSTOMER_TRX_ID in (
 4660657,4655459)

SELECT x.*, x.rowid
FROM ar_payment_schedules_all x
WHERE CUSTOMER_TRX_ID in (
 4660657,4655459)


31/12/4712

SELECT X.*, X.ROWID
FROM RA_CUST_TRX_LINE_GL_DIST_ALL X
WHERE CUSTOMER_TRX_ID = 4660657

-- Ver gl_date directamente en la tabla base (no en la vista)
SELECT cust_trx_line_gl_dist_id,
       account_class,
       gl_date,
       original_gl_date,
       gl_posted_date,
--       period_name,
       set_of_books_id
FROM   ar.ra_cust_trx_line_gl_dist_all
WHERE  customer_trx_id = 4660657;

221460984

select ' ' "Unprocessed Events in XLA"
from dual
where exists
(select 'Y' 
FROM   xla_events xe, xla_transaction_entities_upg xlt
WHERE  xe.entity_id = xlt.entity_id
AND    xe.application_id =xlt.application_id
AND    xlt.source_application_id = 222
AND    xlt.ledger_id = 1001
AND    xe.event_date between to_date('01-MAR-2026','DD-MON-YYYY') and to_date('31-MAR-2026','DD-MON-YYYY')
AND    xe.process_status_code != 'P'
AND    xe.process_status_code != 'I'
AND    xe.event_status_code != 'P'
AND    xe.event_status_code != 'I'
AND    xlt.security_id_int_1 = 83
AND  rownum = 2)

SELECT xlt.transaction_number TRX_Number,
xlt.source_id_int_1 Customer_Trx_Id,
xe.EVENT_ID,
xe.event_date,
xlt.entity_code,
xe.EVENT_TYPE_CODE,
xe.event_status_code,
xe.process_status_code
FROM xla_events xe, xla_transaction_entities_upg xlt
WHERE xe.entity_id = xlt.entity_id
AND xe.application_id =xlt.application_id
AND xlt.source_application_id = 222
AND xlt.ledger_id = 1001
AND xe.event_date between to_date('01-MAR-2026','DD-MON-YYYY') and to_date('31-MAR-2026','DD-MON-YYYY')
AND xe.process_status_code != 'P'
AND xe.process_status_code != 'I'
AND xe.event_status_code != 'P'
AND xe.event_status_code != 'I'
AND xlt.security_id_int_1 = 83
AND xlt.entity_code = 'TRANSACTIONS'
order by xe.event_date asc




-- 1. ¿Existe la entidad en XLA?
SELECT xte.*
FROM   xla.xla_transaction_entities xte
WHERE  xte.application_id = 222
AND    xte.source_id_int_1 = (
    SELECT customer_trx_id 
    FROM   ar.ra_customer_trx_all
    WHERE  -- identificá la factura por número o por customer_trx_id
    CUSTOMER_TRX_ID = 4660657
);

-- 2. ¿Existe el evento?
SELECT * FROM xla.xla_events 
WHERE event_id = 221460984;

-- 3. Estado de la factura en AR
SELECT rct.customer_trx_id,
       rct.trx_number,
       rct.trx_date,
       rct.complete_flag,
       rctlgd.account_set_flag,
       rctlgd.posting_control_id,  -- -3=no contabilizado, -4=en proceso
       rctlgd.gl_date,
       rctlgd.cust_trx_line_gl_dist_id
FROM   ar.ra_customer_trx_all        rct
JOIN   ar.ra_cust_trx_line_gl_dist_all rctlgd
       ON rctlgd.customer_trx_id = rct.customer_trx_id
WHERE  rct.trx_number = 'B-0059-00005955';


select *
from fnd_user
where user_name = 'ORACLE'

SELECT *
FROM FND_RESPONSIBILITY_TL
WHERE RESPONSIBILITY_NAME LIKE 'VIC AR Super Usuario%'


UPDATE ar.ra_customer_trx_all
SET    complete_flag = 'Y'
WHERE  customer_trx_id = 4660657;


-- Ver la firma exacta de ARP_ACCT_MAIN en tu instancia
SELECT argument_name,
       position,
       data_type,
       in_out,
       default_value
FROM   all_arguments
WHERE  object_name   = 'CREATE_ACCT_ENTRY'
AND    package_name  = 'ARP_ACCT_MAIN'
ORDER  BY position;

-- Ver el spec del package completo
SELECT text
FROM   all_source
WHERE  name  = 'ARP_ACCT_MAIN'
AND    type  = 'PACKAGE'
ORDER  BY line;

-- 1. Estado exacto de la factura y sus distribuciones GL
SELECT rct.customer_trx_id,
       rct.trx_number,
       rct.complete_flag,
       rctlgd.cust_trx_line_gl_dist_id,
       rctlgd.account_class,
       rctlgd.posting_control_id,   -- clave: -3=sin contabilizar, >0=contabilizado
       rctlgd.gl_posted_date,
       rctlgd.account_set_flag,
       rctlgd.acctd_amount
FROM   ar.ra_customer_trx_all          rct
JOIN   ar.ra_cust_trx_line_gl_dist_all rctlgd
       ON rctlgd.customer_trx_id = rct.customer_trx_id
WHERE  rct.customer_trx_id = 4660657;

-- 2. ¿Existe la entidad XLA?
SELECT entity_id, entity_code, source_id_int_1
FROM   xla.xla_transaction_entities
WHERE  application_id    = 222
AND    source_id_int_1   = 4660657;  -- customer_trx_id

-- 3. ¿Existen eventos XLA aunque sea?
SELECT event_id, event_type_code, event_status_code, process_status_code
FROM   xla.xla_events
WHERE  application_id = 222
AND    entity_id IN (
    SELECT entity_id FROM xla.xla_transaction_entities
    WHERE  application_id  = 222
    AND    source_id_int_1 = 4660657
);


-- Buscar procedures relacionados con complete en packages de AR
SELECT object_name, procedure_name
FROM   all_procedures
WHERE  object_name LIKE 'AR%INVOICE%'
AND    procedure_name LIKE '%COMPLET%'
ORDER  BY 1, 2;

-- También buscar más amplio
SELECT object_name, procedure_name
FROM   all_procedures
WHERE  object_name LIKE 'AR%'
AND    procedure_name LIKE '%COMPLET%'
ORDER  BY 1, 2;


-- Ver qué packages AR tienen algo relacionado con invoice complete
SELECT DISTINCT object_name
FROM   all_procedures
WHERE  object_name LIKE 'ARP%'
AND    procedure_name LIKE '%INVOIC%'
ORDER  BY 1;


SELECT argument_name, position, data_type, in_out, default_value
FROM   all_arguments
WHERE  package_name = 'AR_TRANSACTION_GRP'
AND    object_name  = 'COMPLETE_TRANSACTION'
ORDER  BY position;


SELECT argument_name, position, data_type, in_out, default_value
FROM   all_arguments
WHERE  package_name = 'AR_BUS_EVENT_SUB_PVT'
AND    object_name  = 'INV_COMPLETE'
ORDER  BY position;


-- Ver el term asignado y su vigencia
SELECT rct.trx_number,
       rct.trx_date,
       rct.term_id,
       rt.name          term_name,
       rt.start_date_active,
       rt.end_date_active
FROM   ar.ra_customer_trx_all rct
JOIN   ra_terms_vl            rt ON rt.term_id = rct.term_id
WHERE  rct.customer_trx_id = 4660657;


select *
from ra_terms

-- AR valida contra ra_terms_b, no solo ra_terms
-- Verificar en la tabla base
SELECT t.*
FROM   ra_terms_b t
WHERE  t.term_id = 39873;

-- Ver exactamente qué chequea ARP_TRX_COMPLETE_CHK para el term
-- Buscar el source del error APP-AR-11393
SELECT text
FROM   all_source
WHERE  name = 'ARP_TRX_COMPLETE_CHK'
AND    type = 'PACKAGE BODY'
AND    text LIKE '%11393%';

-- También verificar si el chequeo usa la GL_DATE en vez de TRX_DATE
SELECT rct.trx_number,
       rct.trx_date,
       rct.term_id,
       rctlgd.gl_date,        -- esta fecha también se valida
       rctlgd.account_class
FROM   ar.ra_customer_trx_all          rct
JOIN   ar.ra_cust_trx_line_gl_dist_all rctlgd
       ON rctlgd.customer_trx_id = rct.customer_trx_id
WHERE  rct.customer_trx_id = 4660657;


SELECT line, text
FROM   all_source
WHERE  name = 'ARP_TRX_COMPLETE_CHK'
AND    type = 'PACKAGE BODY'
AND    text LIKE '%11393%'
ORDER  BY line;

-- Ver el contexto alrededor de esa línea
SELECT line, text
FROM   all_source
WHERE  name = 'ARP_TRX_COMPLETE_CHK'
AND    type = 'PACKAGE BODY'
AND    line BETWEEN (
    SELECT MIN(line) - 20 
    FROM   all_source 
    WHERE  name = 'ARP_TRX_COMPLETE_CHK' 
    AND    type = 'PACKAGE BODY' 
    AND    text LIKE '%11393%'
) AND (
    SELECT MIN(line) + 10
    FROM   all_source 
    WHERE  name = 'ARP_TRX_COMPLETE_CHK' 
    AND    type = 'PACKAGE BODY' 
    AND    text LIKE '%11393%'
)
ORDER  BY line;

-- Buscar el mensaje en todos los packages AR
SELECT name, type, line, text
FROM   all_source
WHERE  text LIKE '%11393%'
--AND    name LIKE 'AR%'
ORDER  BY name, line;

-- También buscar por el texto del mensaje
SELECT name, type, line, text
FROM   all_source
WHERE  text LIKE '%Term is invalid%'
ORDER  BY name, line;


-- Ver el mensaje exacto registrado en FND
SELECT message_name,
       message_text
FROM   fnd_new_messages
WHERE  message_name = 'AR-11393'
AND    application_id = 222;

 select rtl2.*, rtl2.rowid
		from ra_terms_lines rtl2
		where term_id =39873
		
		
		group by rtl2.term_id
		
		having count(rtl2.term_id) > max(rtl2.sequence_num)
		
		
		
BEGIN
  FND_PROFILE.SAVE(
    x_name       => 'XLA_ENABLE_DIAGNOSTICS',
    x_value      => 'Y',
    x_level_name => 'SITE'
  );
  COMMIT;
END;
/		


SELECT text FROM all_views WHERE view_name = 'AR_TRANSACTIONS_S_V';

-- Más directo: ver qué event_class_code mapea al cust_trx_type_id 1560
SELECT *
FROM   ar.ar_system_parameters_all
WHERE  org_id = 83;


-- ¿El cust_trx_type_id 1560 está mapeado como INVOICE en XLA?
SELECT *
FROM   xla.xla_event_class_attrs
WHERE  application_id = 222
AND    event_class_code = 'INVOICE';

-- Buscar el package que puebla AR_XLA_LINES_EXTRACT
SELECT DISTINCT name, type
FROM   all_source
WHERE  text LIKE '%AR_XLA_LINES_EXTRACT%'
AND    type IN ('PACKAGE BODY', 'PROCEDURE')
ORDER  BY 1;