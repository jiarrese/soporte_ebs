-- =====================================================================
-- paso6_precheck_xxaparst.sql  (SOLO LECTURA)
-- Quien llama a cargar_t_ctacte_cuit / cargar_t_fid_ctacte_cuit (los que usa XXAPARST)
-- antes de excluir concurso en esos procedimientos.
-- Orden: paso6 -> paso7
-- Salida: salidas\paso6_precheck_xxaparst.txt
-- =====================================================================
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET PAGESIZE 50000
SET LINESIZE 400
WHENEVER SQLERROR CONTINUE
SPOOL "D:\soporte_ebs\VICENTIN\AP\XX AP AR Reporte Saldo Cuenta Unificada por CUIT\salidas\paso6_precheck_xxaparst.txt"

PROMPT >>> 1. Codigo PL/SQL (cualquier owner) que llama a los procedimientos o lee las tablas
SELECT owner, name, type, line, SUBSTR(TRIM(text),1,200) texto
  FROM dba_source
 WHERE (UPPER(text) LIKE '%CARGAR_T_CTACTE_CUIT%'
     OR UPPER(text) LIKE '%CARGAR_T_FID_CTACTE_CUIT%'
     OR UPPER(text) LIKE '%XX_AP_AR_CTACTE_CUIT%'
     OR UPPER(text) LIKE '%XX_AP_AR_FID_CTACTE_CUIT%')
   AND name <> 'XX_AP_AR_IMP_CTA_UNIF_PK'
 ORDER BY 1,2,3,4;

PROMPT >>> 2. Que usa XX_AP_AR_CIRCULARIZA_PK del package
SELECT line, SUBSTR(TRIM(text),1,200) texto
  FROM dba_source
 WHERE owner = 'BOLINF' AND name = 'XX_AP_AR_CIRCULARIZA_PK'
   AND UPPER(text) LIKE '%XX_AP_AR_IMP_CTA_UNIF_PK%'
 ORDER BY line;

PROMPT >>> 3. Concurrentes que ejecutan XXAPARST / XXAPARSR
SELECT fcp.concurrent_program_name, fcpt.user_concurrent_program_name, fe.execution_file_name
  FROM fnd_concurrent_programs fcp, fnd_concurrent_programs_tl fcpt, fnd_executables fe
 WHERE fcpt.concurrent_program_id = fcp.concurrent_program_id AND fcpt.application_id = fcp.application_id
   AND fcpt.language = 'ESA' AND fe.executable_id = fcp.executable_id AND fe.application_id = fcp.executable_application_id
   AND fe.execution_file_name LIKE 'XXAPAR%'
 ORDER BY 1;

PROMPT ===== FIN =====
SPOOL OFF
