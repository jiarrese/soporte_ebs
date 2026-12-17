-- =====================================================================
-- 99_rollback.sql   Elimina todos los objetos de la integración (usuario DBA).
-- No toca OC ya creadas en EBS.  Ejecutar como script (F5) en Toad.
-- Salida: D:\soporte_ebs\VICENTIN\PO\Interface Sourcing\salidas\99_rollback.txt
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
SET SERVEROUTPUT ON SIZE UNLIMITED
WHENEVER SQLERROR CONTINUE
SPOOL "D:\soporte_ebs\VICENTIN\PO\Interface Sourcing\salidas\99_rollback.txt"

PROMPT >>> 1. Concurrente
BEGIN
  fnd_program.delete_program('XX_SRC_PO_IMP', 'XBOL');
  fnd_program.delete_executable('XX_SRC_PO_IMP', 'XBOL');
  COMMIT;
  DBMS_OUTPUT.put_line('Concurrente eliminado');
EXCEPTION WHEN OTHERS THEN
  ROLLBACK; DBMS_OUTPUT.put_line('Concurrente: ' || SQLERRM);
END;
/

PROMPT >>> 2. Lookups XX_SRC_*
BEGIN
  FOR t IN (SELECT lookup_type FROM fnd_lookup_types
             WHERE lookup_type IN ('XX_SRC_PARAMETROS','XX_SRC_TERMINOS_PAGO',
                                   'XX_SRC_SITIOS_PROVEEDOR','XX_SRC_COMPRADORES',
                                  'XX_SRC_MONEDAS')
               AND security_group_id = 0 AND view_application_id = 3) LOOP
    FOR v IN (SELECT DISTINCT lookup_code FROM fnd_lookup_values
               WHERE lookup_type = t.lookup_type AND security_group_id = 0 AND view_application_id = 3) LOOP
      fnd_lookup_values_pkg.delete_row(x_lookup_type => t.lookup_type, x_security_group_id => 0,
                                       x_view_application_id => 3, x_lookup_code => v.lookup_code);
    END LOOP;
    fnd_lookup_types_pkg.delete_row(x_lookup_type => t.lookup_type, x_security_group_id => 0,
                                    x_view_application_id => 3);
    DBMS_OUTPUT.put_line('Lookup eliminada: ' || t.lookup_type);
  END LOOP;
  COMMIT;
EXCEPTION WHEN OTHERS THEN
  ROLLBACK; DBMS_OUTPUT.put_line('Lookups: ' || SQLERRM);
END;
/

PROMPT >>> 3. Paquetes
DROP PACKAGE apps.xx_src_po_imp_pkg;
DROP SYNONYM apps.xx_src_po_in_pkg;
DROP PACKAGE bolinf.xx_src_po_in_pkg;

PROMPT >>> 4. Sinónimos APPS
DROP SYNONYM apps.xx_src_po_in;
DROP SYNONYM apps.xx_src_po_headers;
DROP SYNONYM apps.xx_src_po_lines;
DROP SYNONYM apps.xx_src_po_result_v;
DROP SYNONYM apps.xx_src_po_pdf_v;

PROMPT >>> 5. Objetos BOLINF
DROP VIEW     bolinf.xx_src_po_result_v;
DROP VIEW     bolinf.xx_src_po_pdf_v;
DROP TABLE    bolinf.xx_src_po_lines;
DROP TABLE    bolinf.xx_src_po_headers;
DROP TABLE    bolinf.xx_src_po_in;
DROP SEQUENCE bolinf.xx_src_po_in_s;

PROMPT >>> 6. Control: objetos remanentes (debe volver vacío)
SELECT owner, object_name, object_type FROM dba_objects WHERE object_name LIKE 'XX_SRC%';
SELECT lookup_type FROM fnd_lookup_types WHERE lookup_type LIKE 'XX_SRC%';

PROMPT ===== FIN =====
SPOOL OFF
