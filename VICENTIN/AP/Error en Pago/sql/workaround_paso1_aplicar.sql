-- =====================================================================
-- WORKAROUND PASO 1: APLICAR (primero TEST; PROD solo despues de validar en TEST)
-- AP_CUSTOM_WITHHOLDING_PKG body (apcmawtb.pls 120.3.12010000.8, bug 20363391):
-- lineas 121-122 toman P_Unrounded_WT_Amount, que JL no informa -> retenido NULL.
-- Cambio minimo: si P_Unrounded_WT_Amount viene NULL, usar el importe recibido
-- (comportamiento previo al bug 20363391). Resto del paquete identico.
-- 1) respalda el fuente en BOLINF.BKP_AP_CUSTOM_WH_PKG_20261209
-- 2) recompila el body con las 2 lineas cambiadas (desde el propio fuente, sin retipear)
-- 3) valida estado, errores y prueba directa
-- Revertir con workaround_paso2_revertir.sql. Hace DDL.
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
SPOOL "D:\soporte_ebs\VICENTIN\AP\Error en Pago\salidas\workaround_paso1_aplicar.txt"

PROMPT >>> 0. Base
SELECT name, created, TO_CHAR(SYSDATE,'DD/MM/YYYY HH24:MI:SS') ahora FROM v$database;

PROMPT >>> 1. Pre-chequeo: lineas 121-122 actuales (tienen que ser las del bug 20363391)
SELECT line, text FROM dba_source
 WHERE owner = 'APPS' AND name = 'AP_CUSTOM_WITHHOLDING_PKG' AND type = 'PACKAGE BODY'
   AND line IN (2, 121, 122);

PROMPT >>> 2. Respaldo del fuente del body
CREATE TABLE bolinf.bkp_ap_custom_wh_pkg_20261209 AS
SELECT owner, name, type, line, text FROM dba_source
 WHERE owner = 'APPS' AND name = 'AP_CUSTOM_WITHHOLDING_PKG' AND type = 'PACKAGE BODY';

SELECT COUNT(*) lineas_respaldadas FROM bolinf.bkp_ap_custom_wh_pkg_20261209;

PROMPT >>> 3. Recompilo el body con el cambio en las lineas 121-122
VARIABLE v_out VARCHAR2(4000)
DECLARE
  v_sql     CLOB;
  v_txt     VARCHAR2(4000);
  v_cambios NUMBER := 0;
BEGIN
  FOR r IN (SELECT line, text FROM bolinf.bkp_ap_custom_wh_pkg_20261209 ORDER BY line) LOOP
    v_txt := r.text;
    IF r.line = 1 THEN
      v_txt := REGEXP_REPLACE(v_txt, 'AP_CUSTOM_WITHHOLDING_PKG', 'APPS.AP_CUSTOM_WITHHOLDING_PKG', 1, 1, 'i');
    ELSIF r.line = 121 AND INSTR(v_txt, 'l_unrounded_WT_amount := P_Unrounded_WT_Amount;') > 0 THEN
      v_txt := REPLACE(v_txt, 'l_unrounded_WT_amount := P_Unrounded_WT_Amount;',
                              'l_unrounded_WT_amount := NVL(P_Unrounded_WT_Amount, P_Withheld_Amount); --XX 09/12/2026 JL no informa unrounded');
      v_cambios := v_cambios + 1;
    ELSIF r.line = 122 AND INSTR(v_txt, 'l_unrounded_base_WT_amount := P_Unrounded_WT_Amount;') > 0 THEN
      v_txt := REPLACE(v_txt, 'l_unrounded_base_WT_amount := P_Unrounded_WT_Amount;',
                              'l_unrounded_base_WT_amount := NVL(P_Unrounded_WT_Amount, P_Base_WT_amount); --XX 09/12/2026 JL no informa unrounded');
      v_cambios := v_cambios + 1;
    END IF;
    v_sql := v_sql || v_txt;
  END LOOP;

  IF v_cambios = 2 THEN
    EXECUTE IMMEDIATE 'CREATE OR REPLACE ' || v_sql;
    :v_out := 'Body recompilado con ' || v_cambios || ' lineas cambiadas.';
  ELSE
    :v_out := 'NO SE APLICO: se esperaban 2 lineas a cambiar y se encontraron ' || v_cambios ||
              '. Revisar que el fuente sea apcmawtb.pls 120.3.12010000.8.';
  END IF;
EXCEPTION
  WHEN OTHERS THEN
    :v_out := 'ERROR al recompilar: ' || SQLERRM;
END;
/

SELECT :v_out resultado FROM dual;

PROMPT >>> 4. Estado y errores
SELECT owner, object_name, object_type, status, TO_CHAR(last_ddl_time,'DD/MM/YYYY HH24:MI:SS') ddl
  FROM dba_objects WHERE owner = 'APPS' AND object_name = 'AP_CUSTOM_WITHHOLDING_PKG';
SELECT line, position, text FROM dba_errors
 WHERE owner = 'APPS' AND name = 'AP_CUSTOM_WITHHOLDING_PKG';

PROMPT >>> 5. Lineas 121-122 despues del cambio
SELECT line, text FROM dba_source
 WHERE owner = 'APPS' AND name = 'AP_CUSTOM_WITHHOLDING_PKG' AND type = 'PACKAGE BODY'
   AND line IN (121, 122);

PROMPT >>> 6. Diferencias contra el respaldo (solo deben aparecer las lineas 121 y 122)
SELECT 'NUEVO' origen, line, text FROM (
  SELECT line, text FROM dba_source
   WHERE owner = 'APPS' AND name = 'AP_CUSTOM_WITHHOLDING_PKG' AND type = 'PACKAGE BODY'
  MINUS
  SELECT line, text FROM bolinf.bkp_ap_custom_wh_pkg_20261209)
UNION ALL
SELECT 'ORIGINAL', line, text FROM (
  SELECT line, text FROM bolinf.bkp_ap_custom_wh_pkg_20261209
  MINUS
  SELECT line, text FROM dba_source
   WHERE owner = 'APPS' AND name = 'AP_CUSTOM_WITHHOLDING_PKG' AND type = 'PACKAGE BODY')
ORDER BY 2, 1;

PROMPT >>> 7. Prueba directa (sin unrounded tiene que devolver 100/100)
DECLARE
  v_wh NUMBER := 100; v_base NUMBER := 100;
BEGIN
  AP_CALC_WITHHOLDING_PKG.g_org_id := 83;
  AP_CUSTOM_WITHHOLDING_PKG.Ap_Special_Withheld_Amt(v_wh, v_base, 'PES', 'PES', NULL, 'RG 0', 'PRUEBA');
  ROLLBACK;
  :v_out := 'Sin unrounded: entra 100/100 -> sale wh=' || NVL(TO_CHAR(v_wh),'NULL') ||
            ' base=' || NVL(TO_CHAR(v_base),'NULL');
EXCEPTION WHEN OTHERS THEN ROLLBACK; :v_out := 'ERROR prueba: ' || SQLERRM;
END;
/

SELECT :v_out resultado FROM dual;

PROMPT >>> 8. Objetos invalidos que dependan del paquete
SELECT owner, object_name, object_type, status FROM dba_objects
 WHERE status <> 'VALID'
   AND object_name IN (SELECT name FROM dba_dependencies WHERE referenced_name = 'AP_CUSTOM_WITHHOLDING_PKG');

PROMPT ===== FIN =====
SPOOL OFF
