/* =====================================================================
   *** VERSION PROD (carpeta sql\PROD) - salida en salidas\PROD - archivo: 17_backup_imp_facturas.sql ***
   SIRCIP - VICENTIN - PASO 35a: Backup del fuente de BOLINF.XX_AR_IMP_FACTURAS_PK (spec y body),
   paquete que usa el reporte XXARXNPX para armar la leyenda de percepciones (gen_tabla_ot_imp).
   Solo SELECT. Correr con F5 en TOAD.
   Salidas:
     D:\soporte_ebs\VICENTIN\AR\SIRCIP\salidas\PROD\bkp_xx_ar_imp_facturas_pk_spec.sql
     D:\soporte_ebs\VICENTIN\AR\SIRCIP\salidas\PROD\bkp_xx_ar_imp_facturas_pk_body.sql
   ===================================================================== */
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET LINESIZE 32767
SET PAGESIZE 0
SET HEADING OFF
SET LONG 2000000
WHENEVER SQLERROR CONTINUE

SPOOL D:\soporte_ebs\VICENTIN\AR\SIRCIP\salidas\PROD\bkp_xx_ar_imp_facturas_pk_spec.sql
SELECT DECODE(line, 1, 'CREATE OR REPLACE ', '') || RTRIM(text, CHR(10))
  FROM dba_source WHERE owner = 'BOLINF' AND name = 'XX_AR_IMP_FACTURAS_PK' AND type = 'PACKAGE' ORDER BY line;
SELECT '/' FROM dual;
SPOOL OFF

SPOOL D:\soporte_ebs\VICENTIN\AR\SIRCIP\salidas\PROD\bkp_xx_ar_imp_facturas_pk_body.sql
SELECT DECODE(line, 1, 'CREATE OR REPLACE ', '') || RTRIM(text, CHR(10))
  FROM dba_source WHERE owner = 'BOLINF' AND name = 'XX_AR_IMP_FACTURAS_PK' AND type = 'PACKAGE BODY' ORDER BY line;
SELECT '/' FROM dual;
SPOOL OFF

SET PAGESIZE 50000
SET HEADING ON
