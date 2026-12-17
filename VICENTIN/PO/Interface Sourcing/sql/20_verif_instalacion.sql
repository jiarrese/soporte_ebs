-- =====================================================================
-- 20_verif_instalacion.sql   (APPS, PAAA1I o TAAA1I)  -- F5 en Toad
-- Verifica la instalación de la integración Sourced -> EBS (solo lectura).
-- Salida: D:\soporte_ebs\VICENTIN\PO\Interface Sourcing\salidas\20_verif_instalacion.txt
-- =====================================================================
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET LINESIZE 300
SET PAGESIZE 50000
COLUMN owner        FORMAT A10
COLUMN object_name  FORMAT A30
COLUMN object_type  FORMAT A15
COLUMN synonym_name FORMAT A25
COLUMN table_owner  FORMAT A10
COLUMN table_name   FORMAT A25
COLUMN grantee      FORMAT A10
COLUMN privilege    FORMAT A10
COLUMN control      FORMAT A40
COLUMN instancia    FORMAT A15
WHENEVER SQLERROR CONTINUE
SPOOL "D:\soporte_ebs\VICENTIN\PO\Interface Sourcing\salidas\20_verif_instalacion.txt"

PROMPT >>> 1. Instancia y usuario
SELECT SYS_CONTEXT('USERENV', 'DB_NAME') instancia, USER usuario, SYSDATE fecha FROM dual;

PROMPT >>> 2. Objetos XX_SRC (esperado: BOLINF 3 TABLE, 2 VIEW, 1 SEQUENCE, 7 INDEX, PACKAGE + BODY IN_PKG, APPS PACKAGE + BODY IMP_PKG y 6 SYNONYM, BOLINF 2 VIEW)
SELECT owner, object_type, object_name, status
  FROM dba_objects
 WHERE object_name LIKE 'XX_SRC%'
 ORDER BY owner, object_type, object_name;

PROMPT >>> 3. Objetos XX_SRC no válidos (debe volver vacío)
SELECT owner, object_type, object_name, status
  FROM dba_objects
 WHERE object_name LIKE 'XX_SRC%' AND status <> 'VALID';

PROMPT >>> 4. Sinónimos en APPS (deben ser 6)
SELECT synonym_name, table_owner, table_name
  FROM dba_synonyms
 WHERE owner = 'APPS' AND synonym_name LIKE 'XX_SRC%'
 ORDER BY 1;

PROMPT >>> 5. Grants de BOLINF a APPS (3 tablas SELECT/INSERT/UPDATE/DELETE, vista SELECT, el paquete no lo necesita si se creó desde APPS)
SELECT table_name, grantee, privilege
  FROM dba_tab_privs
 WHERE owner = 'BOLINF' AND table_name LIKE 'XX_SRC%' AND grantee = 'APPS'
 ORDER BY table_name, privilege;

PROMPT >>> 6. Acceso real de APPS a las tablas (debe dar 0 filas en cada una y sin error)
SELECT 'XX_SRC_PO_IN' tabla, COUNT(*) filas FROM xx_src_po_in
UNION ALL SELECT 'XX_SRC_PO_HEADERS', COUNT(*) FROM xx_src_po_headers
UNION ALL SELECT 'XX_SRC_PO_LINES',   COUNT(*) FROM xx_src_po_lines
UNION ALL SELECT 'XX_SRC_PO_RESULT_V', COUNT(*) FROM xx_src_po_result_v;

PROMPT >>> 7. Lookups (esperado: COMPRADORES 0, MONEDAS 1, PARAMETROS 10, SITIOS 0, TERMINOS 12)
SELECT t.lookup_type,
       (SELECT COUNT(*) FROM fnd_lookup_values v
         WHERE v.lookup_type = t.lookup_type AND v.view_application_id = 3
           AND v.security_group_id = 0
           AND v.language = (SELECT language_code FROM fnd_languages WHERE installed_flag = 'B')) valores
  FROM fnd_lookup_types t
 WHERE t.lookup_type LIKE 'XX_SRC%'
 ORDER BY 1;

PROMPT >>> 8. Parámetros clave (APROBAR debe ser N, FECHA_DESDE vacío hasta la puesta en marcha)
SELECT lookup_code, tag
  FROM fnd_lookup_values
 WHERE lookup_type = 'XX_SRC_PARAMETROS'
   AND language = (SELECT language_code FROM fnd_languages WHERE installed_flag = 'B')
 ORDER BY 1;

PROMPT >>> 9. Concurrente registrado (debe salir XX_SRC_PO_IMP)
SELECT concurrent_program_name
  FROM fnd_concurrent_programs
 WHERE concurrent_program_name LIKE 'XX_SRC%';

PROMPT >>> 10. Objetos fuera de la integración que dependen de XX_SRC (debe volver vacío: no afecta a nada estándar)
SELECT d.owner, d.name, d.type, o.status
  FROM dba_dependencies d, dba_objects o
 WHERE d.referenced_name LIKE 'XX_SRC%'
   AND d.name NOT LIKE 'XX_SRC%'
   AND o.owner = d.owner AND o.object_name = d.name AND o.object_type = d.type;

PROMPT ===== FIN =====
SPOOL OFF
