

SELECT COUNT(*) FROM XX_AP_VENDOR_HIST_AFIP_ALL WHERE ORG_ID = 83 AND ATTRIBUTE_CATEGORY = 'RG1394'

SELECT COUNT(*) FROM XX_AP_VENDOR_HIST_AFIP_ALL WHERE ORG_ID <> 83 AND org_id <> 162 and org_id <> 1839 and org_id <> 2164


SELECT COUNT(*) FROM XX_AP_VENDOR_HIST_AFIP_ALL
 WHERE (org_id IN (162, 1839, 2164))
    OR (org_id = 83 AND NVL(attribute_category,'#') <> 'RG1394')
    OR  org_id IS NULL;   -- sacá esta línea si los NULL también se borran
    
    
-- FKs que apunten a la tabla (si devuelve filas, el TRUNCATE falla)
SELECT owner, constraint_name, table_name
  FROM dba_constraints
 WHERE r_owner = 'XX'
   AND r_constraint_name IN (SELECT constraint_name FROM dba_constraints
                              WHERE owner = 'XX'
                                AND table_name = 'XX_AP_VENDOR_HIST_AFIP_ALL'
                                AND constraint_type IN ('P','U'));

-- Triggers a deshabilitar durante el INSERT
SELECT trigger_name, status FROM dba_triggers
 WHERE table_owner = 'XX' AND table_name = 'XX_AP_VENDOR_HIST_AFIP_ALL';    
 


SELECT index_name FROM dba_indexes
 WHERE table_owner = 'XX' AND table_name = 'XX_AP_VENDOR_HIST_AFIP_ALL';