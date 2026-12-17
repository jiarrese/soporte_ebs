-- =====================================================================
-- SR 4-0004499130 - Payments (IBY) Funds Disbursement Analyzer desde TOAD
-- SOLO TEST (TAAA1I), conectado como APPS. F5.
-- v3: sesion en AMERICAN (la vista HR_OPERATING_UNITS filtra por idioma
--     y TOAD abre en ESM, que no tiene traducciones), HTML en hexadecimal.
-- v2:
--  * Inicializa contexto EBS (MO + usuario ORACLE + resp AP Vicentin)
--    para que el analyzer valide org 83 (la v1 fallo por falta de contexto).
--  * Corre el analyzer: org 83, factura 4791677 (0003-00033045), sin PPR.
--  * Lee el HTML generado en /u01/app/oracle/appltmp a traves de un
--    DIRECTORY temporal (XX_SR_APPLTMP) y lo vuelca al spool en bloques,
--    para que Claude arme el .html en la carpeta. Al final borra el DIRECTORY.
-- =====================================================================
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET LINESIZE 4100
SET PAGESIZE 0
SET LONG 2000
SET SERVEROUTPUT ON SIZE UNLIMITED
WHENEVER SQLERROR CONTINUE
SPOOL "D:\soporte_ebs\VICENTIN\AP\XX AP Proceso Principal de Orden de Pago\sr_4-0004499130_run_iby_fd_analyzer.txt"

PROMPT >>> 0. Base
SELECT SYS_CONTEXT('USERENV','DB_NAME') || ' ' || TO_CHAR(SYSDATE,'DD/MM/YYYY HH24:MI:SS') FROM dual;

PROMPT >>> 0b. Idioma de sesion a AMERICAN (US)
ALTER SESSION SET NLS_LANGUAGE = 'AMERICAN';
SELECT 'LANG=' || USERENV('LANG') FROM dual;

PROMPT >>> 1. HR_OPERATING_UNITS org 83 ANTES de inicializar
SELECT 'filas=' || COUNT(*) FROM hr_operating_units WHERE organization_id = 83;

PROMPT >>> 2. Inicializacion + ejecucion del analyzer
DECLARE
  l_user_id  NUMBER;
  l_resp_id  NUMBER;
  l_appl_id  NUMBER;
BEGIN
  SELECT user_id INTO l_user_id FROM fnd_user WHERE user_name = 'ORACLE';
  BEGIN
    SELECT responsibility_id, application_id INTO l_resp_id, l_appl_id
      FROM fnd_responsibility_vl
     WHERE responsibility_name = 'VIC AP Super Usuario Vicentin';
  EXCEPTION WHEN NO_DATA_FOUND THEN
    SELECT responsibility_id, application_id INTO l_resp_id, l_appl_id
      FROM fnd_responsibility_vl
     WHERE application_id = 200 AND ROWNUM = 1;
  END;
  mo_global.init('SQLAP');
  mo_global.set_policy_context('S', 83);
  fnd_global.apps_initialize(l_user_id, l_resp_id, l_appl_id);
  mo_global.set_policy_context('S', 83);

  iby_fd_analyzer_pkg.main(
     p_org_id          => '83'
    ,p_ppr_name        => NULL
    ,p_invoice_id      => 4791677
    ,p_check_id        => NULL
    ,p_bank_account    => NULL
    ,p_upgrade         => 'N'
    ,p_max_output_rows => 50
  );
EXCEPTION WHEN OTHERS THEN
  dbms_output.put_line('Error encountered: '||SQLERRM);
END;
/

PROMPT >>> 3. HR_OPERATING_UNITS org 83 DESPUES de inicializar
SELECT 'filas=' || COUNT(*) FROM hr_operating_units WHERE organization_id = 83;

PROMPT >>> 5. Archivo HTML generado en los ultimos 20 minutos
SELECT 'ARCHIVO=' || MAX(f) FROM (
  SELECT 'IBYFD_Analyzer_TAAA1I_' ||
         TO_CHAR(SYSDATE - (LEVEL-1)/1440,'YYYY-MM-DD_HH24_MI') || '.html' f
    FROM dual CONNECT BY LEVEL <= 20
) WHERE dbms_lob.fileexists(BFILENAME('XX_SR_APPLTMP', f)) = 1;

PROMPT >>> 6. Contenido del HTML (hexadecimal, bloques numerados)
PROMPT ##INICIO_HTML##
WITH arch AS (
  SELECT MAX(f) f FROM (
    SELECT 'IBYFD_Analyzer_TAAA1I_' ||
           TO_CHAR(SYSDATE - (LEVEL-1)/1440,'YYYY-MM-DD_HH24_MI') || '.html' f
      FROM dual CONNECT BY LEVEL <= 20
  ) WHERE dbms_lob.fileexists(BFILENAME('XX_SR_APPLTMP', f)) = 1
), c AS (
  SELECT /*+ MATERIALIZE */ dbms_xslprocessor.read2clob('XX_SR_APPLTMP', arch.f) doc FROM arch
)
SELECT 'B' || LPAD(LEVEL, 6, '0') || '#' ||
       RAWTOHEX(UTL_RAW.CAST_TO_RAW(dbms_lob.substr(c.doc, 500, (LEVEL-1)*500 + 1))) || '#F'
  FROM c
CONNECT BY LEVEL <= CEIL(dbms_lob.getlength(c.doc) / 500);
PROMPT ##FIN_HTML##

PROMPT ===== FIN =====
SPOOL OFF
