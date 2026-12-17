-- =====================================================================
-- Reporte AP "Facturas sin adjunto" - JUVIAR (164) / ENAV (1285)
-- PASO 1 de 3: diagnostico previo (solo lectura)
--   paso1 -> este script (me pasas la salida)
--   paso2 -> crea el paquete APPS.XX_AP_FACT_SIN_ADJUNTO_PK
--   paso3 -> registra el concurrente (lo armo con la salida de este paso)
-- =====================================================================
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET LINESIZE 400
SET PAGESIZE 50000
WHENEVER SQLERROR CONTINUE

SPOOL "D:\soporte_ebs\JUVIAR\AP\Verificar Adjunto en comprobante\salidas\paso1_diagnostico_registro.txt"

PROMPT >>> 1. Entidades de adjuntos usadas en AP para 164/1285
SELECT fad.entity_name, ai.org_id, COUNT(*) cant,
       MIN(fad.creation_date) primer_adjunto, MAX(fad.creation_date) ultimo_adjunto
  FROM fnd_attached_documents fad, ap_invoices_all ai
 WHERE fad.entity_name LIKE 'AP%'
   AND fad.pk1_value = TO_CHAR(ai.invoice_id)
   AND ai.org_id IN (164, 1285)
 GROUP BY fad.entity_name, ai.org_id
 ORDER BY 1, 2;

PROMPT >>> 2. Facturas por UO y mes de factura: total vs con adjunto (para elegir fecha desde)
SELECT ai.org_id, TO_CHAR(ai.invoice_date, 'YYYY-MM') mes,
       COUNT(*) total,
       SUM(CASE WHEN EXISTS (SELECT 1 FROM fnd_attached_documents fad
                              WHERE fad.entity_name = 'AP_INVOICES'
                                AND fad.pk1_value = TO_CHAR(ai.invoice_id))
                THEN 1 ELSE 0 END) con_adjunto
  FROM ap_invoices_all ai
 WHERE ai.org_id IN (164, 1285)
   AND ai.cancelled_date IS NULL
   AND ai.invoice_date >= ADD_MONTHS(TRUNC(SYSDATE, 'MM'), -36)
 GROUP BY ai.org_id, TO_CHAR(ai.invoice_date, 'YYYY-MM')
 ORDER BY 1, 2;

PROMPT >>> 3. Responsabilidades AP con MO/ORG_ID en 164/1285 y su grupo de solicitudes
SELECT fr.responsibility_id, frv.responsibility_name, fr.application_id,
       fa.application_short_name, frg.request_group_name,
       frg.application_id rg_appl_id, fpov.level_id, fpov.profile_option_value org_id
  FROM fnd_profile_options fpo, fnd_profile_option_values fpov,
       fnd_responsibility fr, fnd_responsibility_vl frv,
       fnd_application fa, fnd_request_groups frg
 WHERE fpo.profile_option_name IN ('ORG_ID', 'DEFAULT_ORG_ID')
   AND fpov.profile_option_id = fpo.profile_option_id
   AND fpov.application_id = fpo.application_id
   AND fpov.level_id = 10003
   AND fpov.profile_option_value IN ('164', '1285')
   AND fr.responsibility_id = fpov.level_value
   AND fr.application_id = fpov.level_value_application_id
   AND frv.responsibility_id = fr.responsibility_id
   AND frv.application_id = fr.application_id
   AND fa.application_id = fr.application_id
   AND frg.request_group_id (+) = fr.request_group_id
   AND frg.application_id (+) = fr.group_application_id
   AND NVL(fr.end_date, SYSDATE + 1) > SYSDATE
 ORDER BY fpov.profile_option_value, frv.responsibility_name;

PROMPT >>> 4. Aplicacion custom: ejecutables XX existentes por aplicacion
SELECT fa.application_short_name, fa.application_id, fe.execution_method_code, COUNT(*) cant
  FROM fnd_executables fe, fnd_application fa
 WHERE fe.application_id = fa.application_id
   AND UPPER(fe.executable_name) LIKE 'XX%'
 GROUP BY fa.application_short_name, fa.application_id, fe.execution_method_code
 ORDER BY cant DESC;

PROMPT >>> 5. Ejemplo de ejecutable PL/SQL custom de AP (owner/nomenclatura)
SELECT fa.application_short_name, fe.executable_name, fe.execution_file_name
  FROM fnd_executables fe, fnd_application fa
 WHERE fe.application_id = fa.application_id
   AND fe.execution_method_code = 'I'
   AND UPPER(fe.execution_file_name) LIKE 'XX_AP%'
   AND ROWNUM <= 15;

PROMPT >>> 6. Nombre libre para el nuevo concurrente/ejecutable
SELECT 'PROGRAMA' tipo, concurrent_program_name nombre FROM fnd_concurrent_programs
 WHERE concurrent_program_name = 'XX_AP_FACT_SIN_ADJUNTO'
UNION ALL
SELECT 'EJECUTABLE', executable_name FROM fnd_executables
 WHERE executable_name = 'XX_AP_FACT_SIN_ADJUNTO'
UNION ALL
SELECT 'OBJETO ' || object_type, owner || '.' || object_name FROM all_objects
 WHERE object_name = 'XX_AP_FACT_SIN_ADJUNTO_PK';

PROMPT >>> 7. Usuarios ELIZONDO
SELECT fu.user_id, fu.user_name, fu.description, fu.end_date
  FROM fnd_user fu
 WHERE UPPER(fu.user_name) LIKE '%ELIZONDO%' OR UPPER(fu.description) LIKE '%ELIZONDO%';

PROMPT ===== FIN =====
SPOOL OFF
