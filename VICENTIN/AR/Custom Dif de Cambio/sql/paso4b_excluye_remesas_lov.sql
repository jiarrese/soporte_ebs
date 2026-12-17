-- paso4b_excluye_remesas_lov.sql
-- Custom Dif. de Cambio -> cuentas de ingreso de las facturas aplicadas (Vicentin, org 83)
-- Correr en TAAA1I con F5 (Ejecutar secuencia de comandos) en TOAD.
-- Excluye remesas y compensaciones de la LOV de lotes del form XXARAPLIC (vista BOLINF.XX_AR_REC_A_APLIC_V).
-- Mismo cambio aplicado en SIR COTTON el 15/12/2026. Unico agregado: AND rbv.type NOT IN ('REMITTANCE','CLEARANCE') despues de crh.status <> 'REVERSED'.
-- Hace backup del DDL en BOLINF.BKP_XX_REC_A_APLIC_V_20261215 y no cambia nada si la vista no tiene la forma esperada.
-- Orden: paso4a (chequeo) -> paso4b (este) -> prueba en el form. Rollback: paso9b_rollback_lov_lotes.sql
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET LINESIZE 300
SET PAGESIZE 5000
SET LONG 200000
SET LONGCHUNKSIZE 200000
SET SERVEROUTPUT ON SIZE UNLIMITED
WHENEVER SQLERROR CONTINUE
SPOOL "D:\soporte_ebs\VICENTIN\AR\Custom Dif de Cambio\salidas\paso4b_excluye_remesas_lov.txt"

BEGIN
  dbms_session.set_nls('NLS_TERRITORY','"ARGENTINA"');
  dbms_session.set_nls('NLS_LANGUAGE','"LATIN AMERICAN SPANISH"');
  mo_global.set_policy_context('S', 83);
END;
/

PROMPT >>> 1. Backup del DDL actual
CREATE TABLE BOLINF.BKP_XX_REC_A_APLIC_V_20261215 AS
SELECT SYSDATE fecha_backup, DBMS_METADATA.GET_DDL('VIEW','XX_AR_REC_A_APLIC_V','BOLINF') ddl FROM dual;

SELECT fecha_backup, DBMS_LOB.GETLENGTH(ddl) largo_ddl FROM BOLINF.BKP_XX_REC_A_APLIC_V_20261215;

PROMPT >>> 2. Recreo la vista con la exclusion de remesas
DECLARE
  v_ddl    CLOB;
  v_ancla  VARCHAR2(100) := 'crh\.status[[:space:]]*<>[[:space:]]*''REVERSED''';
  v_pos    NUMBER;
  v_add    VARCHAR2(200) := CHR(10)||'          AND rbv.type NOT IN (''REMITTANCE'',''CLEARANCE'') -- 15/12/2026: excluye remesas/compensaciones de la LOV (pedido Nora)';
BEGIN
  SELECT ddl INTO v_ddl FROM BOLINF.BKP_XX_REC_A_APLIC_V_20261215 WHERE ROWNUM = 1;

  IF DBMS_LOB.INSTR(UPPER(v_ddl),'REMITTANCE') > 0 THEN
    DBMS_OUTPUT.PUT_LINE('NO SE CAMBIA: la vista ya excluye remesas.');
    RETURN;
  END IF;
  IF REGEXP_COUNT(v_ddl, v_ancla, 1, 'i') <> 1 THEN
    DBMS_OUTPUT.PUT_LINE('NO SE CAMBIA: la condicion crh.status <> ''REVERSED'' aparece '||REGEXP_COUNT(v_ddl, v_ancla, 1, 'i')||' veces (se esperaba 1).');
    RETURN;
  END IF;
  IF REGEXP_COUNT(v_ddl, 'ar_batches[a-z_]*[[:space:]]+rbv([[:space:]]|,)', 1, 'i') = 0 THEN
    DBMS_OUTPUT.PUT_LINE('NO SE CAMBIA: no se encontro el alias rbv de ar_batches.');
    RETURN;
  END IF;

  v_pos := REGEXP_INSTR(v_ddl, v_ancla, 1, 1, 1, 'i');
  v_ddl := SUBSTR(v_ddl, 1, v_pos - 1) || v_add || SUBSTR(v_ddl, v_pos);
  v_ddl := RTRIM(RTRIM(v_ddl, CHR(10)||CHR(13)||' '), ';');

  EXECUTE IMMEDIATE v_ddl;
  DBMS_OUTPUT.PUT_LINE('Vista recreada con la exclusion de remesas.');
END;
/

PROMPT >>> Estado de la vista
SELECT owner, object_name, object_type, status, TO_CHAR(last_ddl_time,'DD/MM/YYYY HH24:MI') last_ddl
FROM   dba_objects WHERE object_name = 'XX_AR_REC_A_APLIC_V' ORDER BY owner;

PROMPT >>> Errores de compilacion (no debe devolver filas)
SELECT line, position, text FROM dba_errors WHERE owner = 'BOLINF' AND name = 'XX_AR_REC_A_APLIC_V' ORDER BY sequence;

PROMPT >>> Excluye remesas? (S = cambio aplicado / N = version original)
SELECT CASE WHEN INSTR(UPPER(DBMS_METADATA.GET_DDL('VIEW','XX_AR_REC_A_APLIC_V','BOLINF')),'REMITTANCE') > 0 THEN 'S' ELSE 'N' END excluye_remesas
FROM   dual;

PROMPT >>> 3. Org 83: lotes de recibos que comparten numero con una remesa (ultimos 24 meses). Probar en el form con alguno
SELECT r.name lote, r.type, TO_CHAR(r.batch_date,'DD/MM/YYYY') fecha_remesa
FROM   ar_batches_all r
WHERE  r.org_id = 83
AND    r.type IN ('REMITTANCE','CLEARANCE')
AND    r.batch_date >= ADD_MONTHS(TRUNC(SYSDATE), -24)
AND    EXISTS (SELECT 1 FROM ar_batches_all m
               WHERE m.org_id = r.org_id AND m.name = r.name AND m.type NOT IN ('REMITTANCE','CLEARANCE'))
AND    ROWNUM <= 10;

PROMPT ===== FIN =====
SPOOL OFF
