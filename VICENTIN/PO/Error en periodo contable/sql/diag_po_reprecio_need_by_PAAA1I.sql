-- =====================================================================
-- diag_po_reprecio_need_by_PAAA1I.sql
-- Vicentin PAAA1I - Al cambiar la Fecha de Necesidad la OC repone el precio
-- Objetivo: ver si los parches cambiaron el codigo de precios de PO,
-- si hay hook de precio custom y que usa XX_EX_COMPONENTES_PRECIO_PK (invalido).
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

SPOOL "D:\soporte_ebs\VICENTIN\PO\Error en periodo contable\salidas\diag_po_reprecio_need_by_PAAA1I.txt"

PROMPT >>> 0. Base conectada (verificar que sea PAAA1I)
SELECT SYS_CONTEXT('USERPAAA1I','DB_NAME') db_name, TO_CHAR(SYSDATE,'DD/MM/YYYY HH24:MI') fecha FROM dual;

PROMPT >>> 1. Version ($Header) de paquetes de precio/sourcing de PO
SELECT s.name, s.type, SUBSTR(TRIM(s.text),1,200) header
  FROM all_source s
 WHERE s.owner = 'APPS'
   AND s.name IN ('PO_CUSTOM_PRICE_PUB','PO_PRICE_HELPER','PO_SOURCING2_SV','PO_SOURCING_SV',
                  'PO_ADVANCED_PRICE_PVT','PO_PRICE_ADJUSTMENTS_PKG','PO_PRICE_BREAK_GRP',
                  'PO_AUTOSOURCE_SV','PO_DEFAULT_PRICE_HOOK','PO_LINES_SV4','PO_SHIPMENTS_SV8')
   AND s.text LIKE '%$Header%'
 ORDER BY s.name, s.type;

PROMPT >>> 2. Estado y fechas de esos paquetes
SELECT o.object_name, o.object_type, o.status,
       TO_CHAR(o.created,'DD/MM/YYYY HH24:MI')       creado,
       TO_CHAR(o.last_ddl_time,'DD/MM/YYYY HH24:MI') last_ddl
  FROM all_objects o
 WHERE o.owner = 'APPS'
   AND o.object_name IN ('PO_CUSTOM_PRICE_PUB','PO_PRICE_HELPER','PO_SOURCING2_SV','PO_SOURCING_SV',
                         'PO_ADVANCED_PRICE_PVT','PO_PRICE_ADJUSTMENTS_PKG','PO_PRICE_BREAK_GRP',
                         'PO_AUTOSOURCE_SV','PO_DEFAULT_PRICE_HOOK','PO_LINES_SV4','PO_SHIPMENTS_SV8')
 ORDER BY o.object_name, o.object_type;

PROMPT >>> 3. Hook PO_CUSTOM_PRICE_PUB: lineas con codigo (si es custom, llama a algo XX/BOLINF)
SELECT s.line, RTRIM(s.text, CHR(10)) text
  FROM all_source s
 WHERE s.owner = 'APPS'
   AND s.name  = 'PO_CUSTOM_PRICE_PUB'
   AND s.type  = 'PACKAGE BODY'
   AND (UPPER(s.text) LIKE '%XX%' OR UPPER(s.text) LIKE '%BOLINF%'
     OR UPPER(s.text) LIKE '%X_RETURN_STATUS%' OR UPPER(s.text) LIKE '%X_NEW_PRICE%'
     OR UPPER(s.text) LIKE '%PROCEDURE%' OR UPPER(s.text) LIKE '%$HEADER%')
 ORDER BY s.line;

PROMPT >>> 4. Quien depende de XX_EX_COMPONENTES_PRECIO_PK y de que depende
SELECT 'LO USA' sentido, d.owner, d.name, d.type
  FROM all_dependencies d
 WHERE d.referenced_name = 'XX_EX_COMPONENTES_PRECIO_PK'
UNION ALL
SELECT 'USA A', d.referenced_owner, d.referenced_name, d.referenced_type
  FROM all_dependencies d
 WHERE d.name = 'XX_EX_COMPONENTES_PRECIO_PK'
   AND d.owner = 'BOLINF'
   AND d.referenced_owner NOT IN ('SYS','PUBLIC')
 ORDER BY 1, 2, 3;

PROMPT >>> 5. Errores de compilacion de XX_EX_COMPONENTES_PRECIO_PK
SELECT e.type, e.line, e.position, SUBSTR(e.text,1,200) text
  FROM all_errors e
 WHERE e.owner = 'BOLINF'
   AND e.name  = 'XX_EX_COMPONENTES_PRECIO_PK'
 ORDER BY e.sequence;

PROMPT >>> 6. Objetos XX/BOLINF que referencian paquetes de precio de PO
SELECT d.owner, d.name, d.type, d.referenced_name
  FROM all_dependencies d
 WHERE d.referenced_name IN ('PO_CUSTOM_PRICE_PUB','PO_PRICE_HELPER','PO_SOURCING2_SV',
                             'PO_ADVANCED_PRICE_PVT','QP_PREQ_PUB')
   AND (d.owner = 'BOLINF' OR d.name LIKE 'XX%')
 ORDER BY d.owner, d.name;

PROMPT >>> 7. Profiles de precio/Advanced Pricing de PO y QP
SELECT po.profile_option_name,
       DECODE(pov.level_id,10001,'SITE',10002,'APLIC',10003,'RESP',10004,'USUARIO',pov.level_id) nivel,
       pov.level_value,
       SUBSTR(pov.profile_option_value,1,60) valor,
       TO_CHAR(pov.last_update_date,'DD/MM/YYYY HH24:MI') ult_modif
  FROM fnd_profile_options po, fnd_profile_option_values pov
 WHERE po.profile_option_name IN ('PO_ADVANCED_PRICING_ENABLED','PO_USE_ADVANCED_PRICING','QP_LICENSED_FOR_PRODUCT',
                                  'PO_ALLOW_PRICE_OVERRIDE','PO_PRICE_UPDATE_TOLERANCE','PO_AUTOMATIC_DOCUMENT_SOURCING',
                                  'PO_MANUAL_PRICE_ADJUSTMENT_TO_PO','QP_PRICING_TRANSACTION_ENTITY','QP_SOURCE_SYSTEM_CODE')
   AND pov.application_id    = po.application_id
   AND pov.profile_option_id = po.profile_option_id
 ORDER BY po.profile_option_name, pov.level_id;

PROMPT ===== FIN =====
SPOOL OFF
