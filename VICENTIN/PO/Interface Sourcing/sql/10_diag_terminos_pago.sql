-- =====================================================================
-- 10_diag_terminos_pago.sql   (APPS, TAAA1I)  -- SOLO LECTURA
-- Integración Sourced -> EBS: propuesta de equivalencias de condiciones de pago
-- (catálogo global de Sourced -> AP_TERMS de EBS).
-- Ejecutar como script (F5) en Toad. Salida:
--   D:\soporte_ebs\VICENTIN\PO\Interface Sourcing\salidas\10_diag_terminos_pago.txt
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
COLUMN name FORMAT A40
COLUMN description FORMAT A60
COLUMN candidatos_ebs FORMAT A120
WHENEVER SQLERROR CONTINUE
SPOOL "D:\soporte_ebs\VICENTIN\PO\Interface Sourcing\salidas\10_diag_terminos_pago.txt"

PROMPT >>> 1. Condiciones de pago activas en EBS (con sus cuotas)
SELECT t.term_id, t.name, t.description, t.type,
       l.sequence_num, l.due_percent, l.due_days, l.due_day_of_month, l.due_months_forward,
       l.fixed_date
  FROM ap_terms_tl t, ap_terms_lines l
 WHERE l.term_id = t.term_id
   AND t.language = (SELECT language_code FROM fnd_languages WHERE installed_flag = 'B')
   AND NVL(t.enabled_flag, 'Y') = 'Y'
   AND NVL(t.end_date_active, SYSDATE + 1) > SYSDATE
 ORDER BY t.name, l.sequence_num;

PROMPT >>> 2. Uso en OC de Vicentin (org 83) en los últimos 12 meses
SELECT t.name, COUNT(*) cant_oc
  FROM po_headers_all ph, ap_terms_tl t
 WHERE ph.org_id = 83
   AND t.language = (SELECT language_code FROM fnd_languages WHERE installed_flag = 'B')
   AND ph.type_lookup_code = 'STANDARD'
   AND ph.creation_date > ADD_MONTHS(SYSDATE, -12)
   AND t.term_id = ph.terms_id
 GROUP BY t.name
 ORDER BY 2 DESC;

PROMPT >>> 3. Propuesta: candidatos EBS por código Sourced (una cuota al 100% con los mismos días)
WITH src AS (
  SELECT 'COD' code, 'IMMEDIATE' tipo, 0 dias FROM dual UNION ALL
  SELECT 'IMM',    'IMMEDIATE', 0  FROM dual UNION ALL
  SELECT 'ADV100', 'ADVANCE',   0  FROM dual UNION ALL
  SELECT 'ADV50',  'ADVANCE',   0  FROM dual UNION ALL
  SELECT 'NET7',   'NET_DAYS',  7  FROM dual UNION ALL
  SELECT 'NET10',  'NET_DAYS',  10 FROM dual UNION ALL
  SELECT 'NET15',  'NET_DAYS',  15 FROM dual UNION ALL
  SELECT 'NET20',  'NET_DAYS',  20 FROM dual UNION ALL
  SELECT 'NET21',  'NET_DAYS',  21 FROM dual UNION ALL
  SELECT 'NET30',  'NET_DAYS',  30 FROM dual UNION ALL
  SELECT 'EOM30',  'NET_DAYS',  30 FROM dual UNION ALL
  SELECT 'NET35',  'NET_DAYS',  35 FROM dual UNION ALL
  SELECT 'NET40',  'NET_DAYS',  40 FROM dual UNION ALL
  SELECT 'NET45',  'NET_DAYS',  45 FROM dual UNION ALL
  SELECT 'NET60',  'NET_DAYS',  60 FROM dual UNION ALL
  SELECT 'NET75',  'NET_DAYS',  75 FROM dual UNION ALL
  SELECT 'NET90',  'NET_DAYS',  90 FROM dual
),
ebs AS (
  SELECT t.term_id, t.name, MAX(l.due_days) due_days
    FROM ap_terms_tl t, ap_terms_lines l
   WHERE l.term_id = t.term_id
     AND t.language = (SELECT language_code FROM fnd_languages WHERE installed_flag = 'B')
     AND NVL(t.enabled_flag, 'Y') = 'Y'
     AND NVL(t.end_date_active, SYSDATE + 1) > SYSDATE
   GROUP BY t.term_id, t.name
  HAVING COUNT(*) = 1 AND MAX(l.due_percent) = 100 AND MAX(l.due_day_of_month) IS NULL
)
SELECT s.code, s.tipo, s.dias,
       (SELECT LISTAGG(e.name, ' | ') WITHIN GROUP (ORDER BY e.name)
          FROM ebs e WHERE e.due_days = s.dias) candidatos_ebs
  FROM src s
 ORDER BY s.dias, s.code;

PROMPT >>> 4. Idiomas instalados y cantidad de condiciones por idioma
SELECT l.language_code, l.installed_flag, COUNT(t.term_id) cant_terms
  FROM fnd_languages l, ap_terms_tl t
 WHERE l.installed_flag IN ('B', 'I')
   AND t.language(+) = l.language_code
 GROUP BY l.language_code, l.installed_flag;

PROMPT ===== FIN =====
SPOOL OFF
