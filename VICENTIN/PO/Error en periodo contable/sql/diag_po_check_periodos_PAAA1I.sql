-- =====================================================================
-- diag_po_check_periodos_PAAA1I.sql
-- Vicentin PAAA1I - Validacion de fechas vs periodo abierto en aprobacion de OC
-- Caso Gaston: Fecha de Necesidad en periodo cerrado + Pactada en abierto
-- Objetivo: ver si los parches cambiaron/rompieron PO_DOCUMENT_CHECKS_PVT
-- Correr el mismo script en TAAA1I y PAAA1I y comparar las salidas.
-- Solo SELECTs. Ejecutar con F5 en TOAD.
-- =====================================================================
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET LINESIZE 400
SET PAGESIZE 50000
WHENEVER SQLERROR CONTINUE

SPOOL "D:\soporte_ebs\VICENTIN\PO\Error en periodo contable\salidas\diag_po_check_periodos_PAAA1I.txt"

PROMPT >>> 0. Base conectada (verificar que sea PAAA1I)
SELECT SYS_CONTEXT('USERPAAA1I','DB_NAME') db_name,
       TO_CHAR(SYSDATE,'DD/MM/YYYY HH24:MI') fecha
  FROM dual;

PROMPT >>> 1. Version ($Header) de los paquetes de submission check
SELECT s.name, s.type, SUBSTR(TRIM(s.text),1,200) header
  FROM all_source s
 WHERE s.owner = 'APPS'
   AND s.name IN ('PO_DOCUMENT_CHECKS_PVT','PO_DOCUMENT_CHECKS_GRP',
                  'PO_CUSTOM_SUBMISSION_CHECK_PVT','PO_DOCUMENT_ACTION_PVT',
                  'PO_REQAPPROVAL_ACTION','PO_PERIODS_SV')
   AND s.text LIKE '%$Header%'
 ORDER BY s.name, s.type;

PROMPT >>> 2. Estado y ultima compilacion de esos paquetes
SELECT o.object_name, o.object_type, o.status,
       TO_CHAR(o.created,'DD/MM/YYYY HH24:MI')       creado,
       TO_CHAR(o.last_ddl_time,'DD/MM/YYYY HH24:MI') last_ddl
  FROM all_objects o
 WHERE o.owner = 'APPS'
   AND o.object_name IN ('PO_DOCUMENT_CHECKS_PVT','PO_DOCUMENT_CHECKS_GRP',
                         'PO_CUSTOM_SUBMISSION_CHECK_PVT','PO_DOCUMENT_ACTION_PVT',
                         'PO_REQAPPROVAL_ACTION','PO_PERIODS_SV')
 ORDER BY o.object_name, o.object_type;

PROMPT >>> 3. Objetos INVALIDOS PO% / RCV% / PO custom en APPS y BOLINF
SELECT o.owner, o.object_name, o.object_type,
       TO_CHAR(o.last_ddl_time,'DD/MM/YYYY HH24:MI') last_ddl
  FROM all_objects o
 WHERE o.owner IN ('APPS','BOLINF')
   AND o.status = 'INVALID'
   AND (o.object_name LIKE 'PO%' OR o.object_name LIKE 'RCV%' OR o.object_name LIKE 'XX%PO%')
 ORDER BY o.owner, o.object_name, o.object_type;

PROMPT >>> 4. Total de objetos invalidos por owner
SELECT o.owner, COUNT(*) cant
  FROM all_objects o
 WHERE o.status = 'INVALID'
   AND o.owner IN ('APPS','BOLINF','PO','AP','GL','INV')
 GROUP BY o.owner
 ORDER BY o.owner;

PROMPT >>> 5. Parches aplicados ultimos 60 dias
SELECT ap.patch_name,
       TO_CHAR(ap.creation_date,'DD/MM/YYYY HH24:MI') aplicado,
       ap.patch_type
  FROM ad_applied_patches ap
 WHERE ap.creation_date >= SYSDATE - 60
 ORDER BY ap.creation_date;

PROMPT >>> 6. Mensaje del error (texto con Fecha de Necesidad / Pactada)
SELECT m.application_id, m.message_name, m.language_code,
       SUBSTR(m.message_text,1,250) message_text
  FROM fnd_new_messages m
 WHERE m.application_id = 201
   AND (UPPER(m.message_text) LIKE '%FECHA DE NECESIDAD%PACTADA%'
     OR UPPER(m.message_text) LIKE '%NEED-BY%PROMISED%OPEN%'
     OR UPPER(m.message_text) LIKE '%NEED BY%PROMISED%OPEN%')
 ORDER BY m.message_name, m.language_code;

PROMPT >>> 7. Profile PO: Check Open Periods
SELECT DECODE(pov.level_id,10001,'SITE',10002,'APLIC',10003,'RESP',10004,'USUARIO',pov.level_id) nivel,
       pov.level_value,
       pov.profile_option_value
  FROM fnd_profile_options po, fnd_profile_option_values pov
 WHERE po.profile_option_name = 'PO_CHECK_OPEN_PERIODS'
   AND pov.application_id = po.application_id
   AND pov.profile_option_id = po.profile_option_id;

PROMPT >>> 8. PO_DOCUMENT_CHECKS_PVT body - lineas de la validacion de periodos abiertos
SELECT s.line, RTRIM(s.text, CHR(10)) text
  FROM all_source s
 WHERE s.owner = 'APPS'
   AND s.name  = 'PO_DOCUMENT_CHECKS_PVT'
   AND s.type  = 'PACKAGE BODY'
   AND (UPPER(s.text) LIKE '%OPEN_PERIOD%'
     OR UPPER(s.text) LIKE '%GL_PERIOD_STATUSES%'
     OR UPPER(s.text) LIKE '%NEED_BY_DATE%'
     OR UPPER(s.text) LIKE '%PROMISED_DATE%'
     OR UPPER(s.text) LIKE '%CLOSING_STATUS%'
     OR UPPER(s.text) LIKE '%PO_SUB_%DATE%'
     OR UPPER(s.text) LIKE '%PO_SUB_%PERIOD%')
 ORDER BY s.line;

PROMPT ===== FIN =====
SPOOL OFF
