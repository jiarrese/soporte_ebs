-- =====================================================================
-- SR 4-0004499130 - org_id valido para el analyzer + directorio para
-- leer el HTML desde la base. Solo lectura. F5 en TOAD (TEST, APPS).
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
SPOOL "D:\soporte_ebs\VICENTIN\AP\XX AP Proceso Principal de Orden de Pago\sr_4-0004499130_check_org_dir.txt"

PROMPT >>> 1. Factura del caso
SELECT invoice_id, invoice_num, org_id, vendor_id, set_of_books_id
  FROM ap_invoices_all WHERE invoice_id = 4791677;

PROMPT >>> 2. OU de la factura en HR_ALL_ORGANIZATION_UNITS
COLUMN name FORMAT A50
SELECT o.organization_id, o.name
  FROM hr_all_organization_units o, ap_invoices_all ai
 WHERE ai.invoice_id = 4791677 AND o.organization_id = ai.org_id;

PROMPT >>> 3. Orgs en AP_SYSTEM_PARAMETERS_ALL
SELECT org_id, set_of_books_id FROM ap_system_parameters_all ORDER BY org_id;

PROMPT >>> 4. Directory objects sobre los UTL_FILE_DIR
COLUMN directory_name FORMAT A35
COLUMN directory_path FORMAT A80
SELECT owner, directory_name, directory_path
  FROM dba_directories
 WHERE directory_path IN ('/u01/app/oracle/appltmp','/usr/tmp','/tmp',
                          '/u01/install/APPS/inst/apps/TAAA1I_aaaaebststapp01/appltmp',
                          '/u02/install/conc/out/TAAA1I_aaaaebststapp01')
 ORDER BY directory_path;

PROMPT >>> 5. Privilegios de APPS para leer directorios / crear
SELECT privilege FROM dba_sys_privs
 WHERE grantee = 'APPS' AND privilege LIKE '%DIRECTORY%';
SELECT table_name directorio, privilege FROM dba_tab_privs
 WHERE grantee = 'APPS' AND table_name IN (SELECT directory_name FROM dba_directories
                                            WHERE directory_path = '/u01/app/oracle/appltmp');

PROMPT ===== FIN =====
SPOOL OFF
