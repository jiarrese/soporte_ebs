-- =====================================================================
-- diag_profile_auto_sourcing_PAAA1I_VIC.sql
-- Profile PO: Automatic Document Sourcing (y otros de sourcing/precio de PO)
-- en todos los niveles. Correr en TPR y en Vicentin y comparar.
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
SET PAGESIZE 5000
WHENEVER SQLERROR CONTINUE

SPOOL "D:\soporte_ebs\VICENTIN\PO\Error en periodo contable\salidas\diag_profile_auto_sourcing_PAAA1I_VIC.txt"

PROMPT >>> 0. Base conectada
SELECT SYS_CONTEXT('USERPAAA1I_VIC','DB_NAME') db_name, TO_CHAR(SYSDATE,'DD/MM/YYYY HH24:MI') fecha FROM dual;

PROMPT >>> 1. Profiles de sourcing / precio de PO con valor por nivel
SELECT po.profile_option_name, pot.user_profile_option_name,
       DECODE(pov.level_id,10001,'SITE',10002,'APLIC',10003,'RESP',10004,'USUARIO',10006,'ORG',pov.level_id) nivel,
       pov.level_value,
       DECODE(pov.level_id,10003,(SELECT r.responsibility_name FROM fnd_responsibility_vl r
                                   WHERE r.responsibility_id = pov.level_value
                                     AND r.application_id = pov.level_value_application_id),
                           10004,(SELECT u.user_name FROM fnd_user u WHERE u.user_id = pov.level_value)) detalle_nivel,
       pov.profile_option_value valor,
       TO_CHAR(pov.last_update_date,'DD/MM/YYYY HH24:MI') ult_modif
  FROM fnd_profile_options po, fnd_profile_options_tl pot, fnd_profile_option_values pov
 WHERE pot.profile_option_name = po.profile_option_name
   AND pot.language = 'US'
   AND (UPPER(pot.user_profile_option_name) LIKE 'PO:%SOURC%'
     OR UPPER(pot.user_profile_option_name) LIKE 'PO:%PRICE%'
     OR UPPER(pot.user_profile_option_name) LIKE 'PO:%PRICING%')
   AND pov.application_id (+) = po.application_id
   AND pov.profile_option_id (+) = po.profile_option_id
 ORDER BY pot.user_profile_option_name, pov.level_id;

PROMPT >>> 2. ASL de los articulos de prueba (SERVOF_08_0002 en TPR / articulos de las OC de Vicentin)
SELECT msi.segment1 articulo, pasl.using_organization_id, pv.vendor_name, pasl.vendor_site_id,
       pasl.disable_flag, pasd.sequence_num, dh.segment1 doc_asl, dh.type_lookup_code tipo
  FROM po_approved_supplier_list pasl, po_vendors pv, po_asl_documents pasd, po_headers_all dh,
       mtl_system_items_b msi
 WHERE msi.segment1 IN ('SERVOF_08_0002','VALVUL_11_0901','VALVUL_11_0795','PUPITR_02_0001')
   AND pasl.item_id = msi.inventory_item_id
   AND msi.organization_id = (SELECT MIN(mp.organization_id) FROM mtl_parameters mp
                               WHERE mp.organization_id = mp.master_organization_id)
   AND pv.vendor_id (+) = pasl.vendor_id
   AND pasd.asl_id (+) = pasl.asl_id
   AND dh.po_header_id (+) = pasd.document_header_id
 ORDER BY msi.segment1, pasd.sequence_num;

PROMPT ===== FIN =====
SPOOL OFF
