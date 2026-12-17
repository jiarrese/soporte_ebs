

oe_order_pvt
QP_PREQ_GRP
QP_PREQ_PUB

select sysdate from dual


SELECT object_name, object_type, status, last_ddl_time
FROM all_objects
WHERE last_ddl_time >= TRUNC(SYSDATE)
  AND object_name IN ('OE_ORDER_PVT','OE_ORDER_LINES_ALL','QP_PREQ_GRP','OE_VALIDATE','OE_LINE_UTIL')
ORDER BY last_ddl_time;

SELECT * FROM oe_processing_attributes WHERE object_name = 'OE_ORDER_LINES_ALL' AND validation_template IS NOT NULL;


ALTER PACKAGE APPS.QP_PREQ_GRP COMPILE BODY;

SELECT line, position, text
FROM all_errors
WHERE name = 'QP_PREQ_GRP' AND type = 'PACKAGE BODY'
ORDER BY sequence;


-- ¿Hubo un patch de QP aplicado hoy?
SELECT bug_number, creation_date, last_update_date
FROM ad_bugs
WHERE creation_date >= TRUNC(SYSDATE)
ORDER BY creation_date DESC;

-- ¿Coincide el spec de QP_PREQ_PUB con el mismo patch level?
SELECT object_name, object_type, status, last_ddl_time
FROM all_objects
WHERE object_name = 'QP_PREQ_PUB';


SELECT object_name, object_type, status, last_ddl_time
FROM all_objects
where status = 'INVALID'
and last_ddl_time like sysdate
ORDER BY LAST_DDL_TIME DESC


QP_PREQ_PUB