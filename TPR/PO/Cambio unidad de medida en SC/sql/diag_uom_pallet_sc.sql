-- =====================================================================
-- TPR (ORG_ID 896) - SC: la UDM cambia a "Pallet" al entrar a Organizacion
-- Form POXRQERQ - LINES.DEST_ORGANIZATION / WHEN-NEW-ITEM-INSTANCE
-- Diagnostico (solo SELECTs). Correr con F5 en TOAD.
-- Salida: salidas\diag_uom_pallet_sc.txt
-- =====================================================================
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET LINESIZE 4000
SET PAGESIZE 50000
SET LONG 4000
WHENEVER SQLERROR CONTINUE
SPOOL "D:\soporte_ebs\TPR\PO\Cambio unidad de medida en SC\salidas\diag_uom_pallet_sc.txt"

PROMPT >>> 1. Reglas de personalizacion del form POXRQERQ (todas, activas e inactivas)
SELECT r.id                                   rule_id
     , r.form_name
     , r.function_name
     , r.sequence                             seq
     , r.enabled
     , r.rule_type
     , r.trigger_event
     , r.trigger_object
     , r.description
     , r.condition
     , (SELECT user_name FROM fnd_user u WHERE u.user_id = r.created_by)      creado_por
     , TO_CHAR(r.creation_date,'DD/MM/YYYY')                                    f_creacion
     , (SELECT user_name FROM fnd_user u WHERE u.user_id = r.last_updated_by) modif_por
     , TO_CHAR(r.last_update_date,'DD/MM/YYYY')                                 f_modif
  FROM fnd_form_custom_rules r
 WHERE r.form_name = 'POXRQERQ'
    OR r.function_name LIKE 'PO%RQERQ%'
    OR r.function_name LIKE 'PO_POXRQERQ%'
 ORDER BY r.function_name, r.sequence;

PROMPT >>> 2. Alcance (scope) de esas reglas  [20=Sitio 30=Resp 40=Usuario 10=Industria]
SELECT s.rule_id
     , s.level_id
     , s.level_value
     , DECODE(s.level_id
              ,30,(SELECT rt.responsibility_name FROM fnd_responsibility_tl rt
                    WHERE rt.responsibility_id = TO_NUMBER(s.level_value)
                      AND rt.application_id    = s.level_value_application_id
                      AND rt.language          = USERENV('LANG'))
              ,40,(SELECT u.user_name FROM fnd_user u WHERE u.user_id = TO_NUMBER(s.level_value))
              ,s.level_value)                 nivel_desc
  FROM fnd_form_custom_scopes s
 WHERE s.rule_id IN (SELECT r.id FROM fnd_form_custom_rules r
                      WHERE r.form_name = 'POXRQERQ'
                         OR r.function_name LIKE 'PO%RQERQ%')
 ORDER BY s.rule_id, s.level_id;

PROMPT >>> 3. Acciones de esas reglas
SELECT a.rule_id
     , a.action_id
     , a.sequence                             seq
     , a.enabled
     , a.action_type
     , a.object_type
     , a.target_object
     , a.property_name
     , a.property_value
     , a.builtin_type
     , a.builtin_arguments
     , a.message_text
     , a.description
     , a.language
  FROM fnd_form_custom_actions a
 WHERE a.rule_id IN (SELECT r.id FROM fnd_form_custom_rules r
                      WHERE r.form_name = 'POXRQERQ'
                         OR r.function_name LIKE 'PO%RQERQ%')
 ORDER BY a.rule_id, a.sequence;

PROMPT >>> 4. Cualquier personalizacion (cualquier form) que toque UDM / DEST_ORGANIZATION / Pallet
SELECT r.form_name
     , r.function_name
     , r.id                                   rule_id
     , r.enabled                              regla_activa
     , r.trigger_event
     , r.trigger_object
     , a.action_id
     , a.enabled                              accion_activa
     , a.action_type
     , a.target_object
     , a.property_name
     , a.property_value
     , a.builtin_type
     , a.builtin_arguments
  FROM fnd_form_custom_rules   r
     , fnd_form_custom_actions a
 WHERE a.rule_id = r.id
   AND (   UPPER(a.target_object)     LIKE '%UNIT_MEAS%'
        OR UPPER(a.target_object)     LIKE '%UOM%'
        OR UPPER(a.target_object)     LIKE '%DEST_ORGANIZATION%'
        OR UPPER(a.property_value)    LIKE '%UNIT_MEAS%'
        OR UPPER(a.property_value)    LIKE '%PALLET%'
        OR UPPER(a.builtin_arguments) LIKE '%UNIT_MEAS%'
        OR UPPER(r.trigger_object)    LIKE '%DEST_ORGANIZATION%'
        OR UPPER(r.condition)         LIKE '%UNIT_MEAS%')
 ORDER BY r.form_name, r.id, a.sequence;

PROMPT >>> 5. UDM que empiezan con P (para ver por que "PA" resuelve a Pallet)
SELECT u.uom_code
     , u.unit_of_measure
     , u.unit_of_measure_tl
     , u.uom_class
     , TO_CHAR(u.disable_date,'DD/MM/YYYY')   f_baja
     , TO_CHAR(u.creation_date,'DD/MM/YYYY')  f_creacion
  FROM mtl_units_of_measure_tl u
 WHERE u.language = USERENV('LANG')
   AND (   UPPER(u.unit_of_measure)    LIKE 'P%'
        OR UPPER(u.unit_of_measure_tl) LIKE 'P%'
        OR UPPER(u.uom_code)           LIKE 'P%')
 ORDER BY u.unit_of_measure;

PROMPT >>> 6. Articulos del ejemplo en las organizaciones de TPR UO (896)
SELECT ood.organization_code
     , msi.organization_id
     , msi.segment1                           articulo
     , msi.primary_uom_code
     , msi.primary_unit_of_measure
     , msi.purchasing_enabled_flag
     , msi.unit_of_issue
  FROM mtl_system_items_b         msi
     , org_organization_definitions ood
 WHERE ood.organization_id = msi.organization_id
   AND ood.operating_unit  = 896
   AND msi.segment1 IN ('PANTAL_11_0100','PANTAL_11_0102')
 ORDER BY msi.segment1, ood.organization_code;

PROMPT ===== FIN =====
SPOOL OFF
