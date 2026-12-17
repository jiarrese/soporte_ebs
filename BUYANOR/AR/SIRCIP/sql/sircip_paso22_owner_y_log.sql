/* =====================================================================
   SIRCIP - BUYANOR - PASO 22: Duenio de contenido ZX de TOPSI y log de debug del error
   1) Que content owner tiene TOPSI vs TOPSF y a que OU / entidad legal corresponde
   2) Mensajes FND_LOG del usuario en los ultimos 30 minutos (requiere FND: Debug Log Enabled = Si)
   Solo SELECT. Salida: D:\soporte_ebs\BUYANOR\AR\SIRCIP\salidas\sircip_paso22_owner_y_log.txt
   ===================================================================== */
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET LINESIZE 32767
SET PAGESIZE 50000
WHENEVER SQLERROR CONTINUE
SPOOL D:\soporte_ebs\BUYANOR\AR\SIRCIP\salidas\sircip_paso22_owner_y_log.txt

PROMPT >>> 0. Cantidad de mensajes de log del usuario JARRESE en los ultimos 60 minutos por modulo
SELECT SUBSTR(m.module, 1, INSTR(m.module || '.', '.', 1, 2) - 1) modulo, COUNT(*) mensajes, MIN(m.timestamp) desde, MAX(m.timestamp) hasta
  FROM fnd_log_messages m, fnd_user u
 WHERE u.user_name = 'JARRESE' AND m.user_id = u.user_id AND m.timestamp >= SYSDATE - 1/24
 GROUP BY SUBSTR(m.module, 1, INSTR(m.module || '.', '.', 1, 2) - 1) ORDER BY 2 DESC;
SELECT TO_CHAR(SYSDATE, 'DD/MM/YYYY HH24:MI:SS') hora_base FROM dual;

PROMPT >>> 1. Content owner de cada fila de impuesto TOPSF / TOPSI
SELECT t.tax, t.tax_id, t.content_owner_id, t.effective_from, p.party_type_code, p.party_id,
       (SELECT name FROM hr_all_organization_units WHERE organization_id = p.party_id) nombre_org
  FROM zx_taxes_b t, zx_party_tax_profile p
 WHERE t.tax_regime_code = 'ARGENTINA-VAT' AND t.tax IN ('TOPSF', 'TOPSI')
   AND p.party_tax_profile_id (+) = t.content_owner_id
 ORDER BY t.tax, t.content_owner_id;

PROMPT >>> 2. Perfil fiscal de la OU 824 y su suscripcion (content owner que usa)
SELECT p.party_tax_profile_id, p.party_type_code, p.party_id, p.use_le_as_subscriber_flag
  FROM zx_party_tax_profile p WHERE p.party_type_code = 'OU' AND p.party_id = 824;
SELECT s.first_pty_org_id, s.tax_regime_code, s.parent_first_pty_org_id, s.subscription_option_code,
       s.effective_from, s.effective_to
  FROM zx_subscription_details s
 WHERE s.tax_regime_code = 'ARGENTINA-VAT'
   AND s.first_pty_org_id IN (SELECT party_tax_profile_id FROM zx_party_tax_profile WHERE party_type_code = 'OU' AND party_id = 824)
 ORDER BY 1;

PROMPT >>> 3. Tasas TOPSI / TOPSF por content owner (y tasa por defecto)
SELECT tax, content_owner_id, COUNT(*) tasas, MAX(CASE WHEN default_rate_flag = 'Y' THEN tax_rate_code END) tasa_default
  FROM zx_rates_b WHERE tax_regime_code = 'ARGENTINA-VAT' AND tax IN ('TOPSF', 'TOPSI')
 GROUP BY tax, content_owner_id ORDER BY 1, 2;

PROMPT >>> 4. Log de debug de los ultimos 30 minutos (errores y excepciones primero)
SELECT * FROM (
SELECT m.timestamp, m.log_level, m.module, SUBSTR(m.message_text, 1, 600) mensaje
  FROM fnd_log_messages m
 WHERE m.timestamp >= SYSDATE - 60/1440
   AND (m.log_level >= 4 OR UPPER(m.message_text) LIKE '%ORA-%' OR UPPER(m.message_text) LIKE '%ERROR%'
        OR UPPER(m.message_text) LIKE '%EXCEPTION%')
 ORDER BY m.log_sequence DESC) WHERE ROWNUM <= 100;

PROMPT >>> 5. Log de debug de Latin Tax (JL_ZZ_TAX / ZX) ultimos 30 minutos (ultimos 150 mensajes)
SELECT * FROM (
SELECT m.timestamp, m.module, SUBSTR(m.message_text, 1, 400) mensaje
  FROM fnd_log_messages m
 WHERE m.timestamp >= SYSDATE - 60/1440
   AND (LOWER(m.module) LIKE '%jl%' OR LOWER(m.module) LIKE 'zx%' OR LOWER(m.module) LIKE '%ar.plsql%')
 ORDER BY m.log_sequence DESC) WHERE ROWNUM <= 150;

PROMPT ===== FIN =====
SPOOL OFF
