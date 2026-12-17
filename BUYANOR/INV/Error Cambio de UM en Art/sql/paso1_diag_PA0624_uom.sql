-- =====================================================================
-- Buyanor - Diagnostico articulo PA0624: UOM primaria / FRM-40654
-- Paso 1 (solo lectura). Ejecutar con F5 en TOAD (usuario APPS).
-- Salida: ..\salidas\paso1_diag_PA0624_uom.txt
-- =====================================================================
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
WHENEVER SQLERROR CONTINUE
SPOOL "D:\soporte_ebs\BUYANOR\INV\Error Cambio de UM en Art\salidas\paso1_diag_PA0624_uom.txt"

PROMPT >>> 1. Item por organizacion (UOM primaria / secundaria / ultima actualizacion)
SELECT mp.organization_code, msi.organization_id, msi.inventory_item_id, msi.segment1,
       msi.primary_uom_code, msi.primary_unit_of_measure,
       msi.secondary_uom_code, msi.tracking_quantity_ind, msi.ont_pricing_qty_source,
       msi.inventory_item_status_code, msi.enabled_flag,
       TO_CHAR(msi.last_update_date,'DD/MM/YYYY HH24:MI:SS') last_update, msi.last_updated_by,
       msi.request_id, msi.program_id,
       CASE WHEN mp.organization_id = mp.master_organization_id THEN 'MAESTRA' END es_maestra
FROM mtl_system_items_b msi, mtl_parameters mp
WHERE msi.segment1 = 'PA0624'
  AND mp.organization_id = msi.organization_id
ORDER BY es_maestra NULLS LAST, mp.organization_code;

PROMPT >>> 2. Consistencia codigo vs nombre de UOM primaria (deberian coincidir)
SELECT mp.organization_code, msi.primary_uom_code, msi.primary_unit_of_measure,
       uom.unit_of_measure uom_segun_codigo,
       CASE WHEN uom.unit_of_measure = msi.primary_unit_of_measure THEN 'OK' ELSE 'INCONSISTENTE' END chk
FROM mtl_system_items_b msi, mtl_parameters mp, mtl_units_of_measure_tl uom
WHERE msi.segment1 = 'PA0624'
  AND mp.organization_id = msi.organization_id
  AND uom.uom_code(+) = msi.primary_uom_code
  AND uom.language(+) = 'US'
ORDER BY mp.organization_code;

PROMPT >>> 3. Nivel de control de atributos UOM (1=Maestro, 2=Org)
SELECT attribute_name, user_attribute_name, control_level
FROM mtl_item_attributes
WHERE attribute_name IN ('MTL_SYSTEM_ITEMS.PRIMARY_UNIT_OF_MEASURE',
                         'MTL_SYSTEM_ITEMS.PRIMARY_UOM_CODE',
                         'MTL_SYSTEM_ITEMS.SECONDARY_UOM_CODE',
                         'MTL_SYSTEM_ITEMS.TRACKING_QUANTITY_IND');

PROMPT >>> 4. UOM UTF y Unidad en todos los idiomas
SELECT uom_code, unit_of_measure, unit_of_measure_tl, uom_class, language, source_lang,
       base_uom_flag, disable_date, TO_CHAR(creation_date,'DD/MM/YYYY HH24:MI') creada
FROM mtl_units_of_measure_tl
WHERE uom_code IN ('UTF','UN','UNI','UND')
   OR UPPER(unit_of_measure) LIKE '%TOALLITA%'
   OR UPPER(unit_of_measure) = 'UNIDAD'
ORDER BY uom_code, language;

PROMPT >>> 5. Idiomas instalados
SELECT language_code, installed_flag FROM fnd_languages WHERE installed_flag IN ('B','I');

PROMPT >>> 6. Conversiones de UTF (estandar e intra-clase del item)
SELECT c.inventory_item_id, c.uom_code, c.unit_of_measure, c.uom_class,
       c.conversion_rate, c.default_conversion_flag, c.disable_date
FROM mtl_uom_conversions c
WHERE c.uom_code = 'UTF'
   OR c.inventory_item_id IN (SELECT inventory_item_id FROM mtl_system_items_b WHERE segment1 = 'PA0624')
ORDER BY c.inventory_item_id, c.uom_code;

PROMPT >>> 7. Conversiones inter-clase del item
SELECT ic.inventory_item_id, ic.from_uom_code, ic.from_uom_class, ic.to_uom_code, ic.to_uom_class,
       ic.conversion_rate, ic.disable_date
FROM mtl_uom_class_conversions ic
WHERE ic.inventory_item_id IN (SELECT inventory_item_id FROM mtl_system_items_b WHERE segment1 = 'PA0624');

PROMPT >>> 8. Filas TL del item por org e idioma (faltantes rompen la vista del form)
SELECT mp.organization_code, t.language, t.source_lang, t.description
FROM mtl_system_items_b msi, mtl_system_items_tl t, mtl_parameters mp
WHERE msi.segment1 = 'PA0624'
  AND t.inventory_item_id = msi.inventory_item_id
  AND t.organization_id = msi.organization_id
  AND mp.organization_id = msi.organization_id
ORDER BY mp.organization_code, t.language;

PROMPT >>> 9. Orgs del item SIN fila TL en algun idioma instalado
SELECT mp.organization_code, l.language_code idioma_faltante
FROM mtl_system_items_b msi, mtl_parameters mp, fnd_languages l
WHERE msi.segment1 = 'PA0624'
  AND mp.organization_id = msi.organization_id
  AND l.installed_flag IN ('B','I')
  AND NOT EXISTS (SELECT 1 FROM mtl_system_items_tl t
                  WHERE t.inventory_item_id = msi.inventory_item_id
                    AND t.organization_id = msi.organization_id
                    AND t.language = l.language_code);

PROMPT >>> 10. Vista que usa el form de asignacion
SELECT * FROM mtl_item_org_assign_v
WHERE inventory_item_id IN (SELECT inventory_item_id FROM mtl_system_items_b WHERE segment1 = 'PA0624');

PROMPT >>> 11. Transacciones / onhand por org (define si se podia cambiar la UOM)
SELECT mp.organization_code,
       (SELECT COUNT(*) FROM mtl_material_transactions mmt
         WHERE mmt.inventory_item_id = msi.inventory_item_id AND mmt.organization_id = msi.organization_id) trx,
       (SELECT NVL(SUM(moq.primary_transaction_quantity),0) FROM mtl_onhand_quantities_detail moq
         WHERE moq.inventory_item_id = msi.inventory_item_id AND moq.organization_id = msi.organization_id) onhand,
       (SELECT COUNT(*) FROM mtl_material_transactions_temp t
         WHERE t.inventory_item_id = msi.inventory_item_id AND t.organization_id = msi.organization_id) mmtt
FROM mtl_system_items_b msi, mtl_parameters mp
WHERE msi.segment1 = 'PA0624'
  AND mp.organization_id = msi.organization_id
ORDER BY mp.organization_code;

PROMPT >>> 12. Restos en interfaz de items (Item Import)
SELECT organization_id, organization_code, transaction_type, process_flag, set_process_id,
       primary_uom_code, TO_CHAR(creation_date,'DD/MM/YYYY HH24:MI') creada, request_id
FROM mtl_system_items_interface
WHERE segment1 = 'PA0624' OR item_number = 'PA0624';

PROMPT >>> 13. Errores de interfaz asociados
SELECT e.organization_id, e.column_name, e.error_message, e.message_name, e.request_id
FROM mtl_interface_errors e
WHERE e.transaction_id IN (SELECT transaction_id FROM mtl_system_items_interface
                           WHERE segment1 = 'PA0624' OR item_number = 'PA0624');

PROMPT ===== FIN =====
SPOOL OFF
