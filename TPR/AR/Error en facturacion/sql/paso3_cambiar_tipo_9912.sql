-- =====================================================================
-- TPR UO (ORG_ID 896) - PASO 3 (backend)
-- Cambia el tipo de transaccion de A-9912-00138531 (customer_trx_id 10107328)
-- de 3129 FC CNT (fiscal, DFF Libro IVA = Si) al tipo INV no fiscal 'FC MIGRA 12'
-- (DFF = No, como NC/ND MIGRA 12) para que no salga en IVA Ventas.
-- PRE-REQUISITO: el tipo 'FC MIGRA 12' (clase INV) creado por funcional en TPR.
-- Misma clase INV: no toca distribuciones, SLA ni payment schedule (salvo el tipo).
-- Correr con F5. COMMIT manual. Rollback: paso3_rollback_tipo_9912.sql
-- Salida: D:\soporte_ebs\TPR\AR\Error en facturacion\salidas\paso3_cambiar_tipo.txt
-- =====================================================================
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET SERVEROUTPUT ON SIZE UNLIMITED
SET LINESIZE 400
SET PAGESIZE 50000
WHENEVER SQLERROR CONTINUE
SPOOL "D:\soporte_ebs\TPR\AR\Error en facturacion\salidas\paso3_cambiar_tipo.txt"

PROMPT >>> 1. Definicion del DFF de Tipos de transaccion (que significa ATTRIBUTE2 / 3 / 7)
SELECT c.descriptive_flex_context_code contexto, c.application_column_name columna, c.end_user_column_name segmento,
       c.form_left_prompt prompt, c.enabled_flag
  FROM fnd_descr_flex_col_usage_vl c
 WHERE c.application_id = 222 AND c.descriptive_flexfield_name = 'RA_CUST_TRX_TYPES'
 ORDER BY c.descriptive_flex_context_code, c.column_seq_num;

PROMPT >>> 2. Tipo origen (FC CNT) vs tipo destino (FC MIGRA 12)
SELECT tt.cust_trx_type_id id, tt.name, tt.type, tt.status, tt.post_to_gl, tt.accounting_affect_flag aff,
       tt.creation_sign sign, tt.natural_application_only_flag nat, TO_CHAR(tt.start_date,'DD/MM/YYYY') desde,
       tt.attribute_category||': '||tt.attribute1||'|'||tt.attribute2||'|'||tt.attribute3||'|'||tt.attribute4||'|'||
       tt.attribute5||'|'||tt.attribute6||'|'||tt.attribute7||'|'||tt.attribute8 dff
  FROM ra_cust_trx_types_all tt
 WHERE tt.org_id = 896 AND (tt.cust_trx_type_id = 3129 OR tt.name = 'FC MIGRA 12');

PROMPT >>> 3. ANTES
SELECT t.customer_trx_id, t.trx_number, t.cust_trx_type_id rct_type, ps.cust_trx_type_id aps_type, ps.class, ps.status
  FROM ra_customer_trx_all t, ar_payment_schedules_all ps
 WHERE t.customer_trx_id = 10107328 AND ps.customer_trx_id = t.customer_trx_id;

PROMPT >>> 4. Backup en BOLINF
CREATE TABLE bolinf.bkp_rct_9912_tipo_20261116 AS
  SELECT * FROM ra_customer_trx_all WHERE customer_trx_id = 10107328;
CREATE TABLE bolinf.bkp_aps_9912_tipo_20261116 AS
  SELECT * FROM ar_payment_schedules_all WHERE customer_trx_id = 10107328;
SELECT 'bkp_rct: '||COUNT(*) FROM bolinf.bkp_rct_9912_tipo_20261116;
SELECT 'bkp_aps: '||COUNT(*) FROM bolinf.bkp_aps_9912_tipo_20261116;

PROMPT >>> 5. UPDATE (controla backup y que exista un unico tipo INV 'FC MIGRA 12' en org 896)
DECLARE
  l_bkp1 NUMBER; l_bkp2 NUMBER; l_new NUMBER; l_cnt NUMBER; l_n1 NUMBER; l_n2 NUMBER;
BEGIN
  SELECT COUNT(*) INTO l_bkp1 FROM bolinf.bkp_rct_9912_tipo_20261116;
  SELECT COUNT(*) INTO l_bkp2 FROM bolinf.bkp_aps_9912_tipo_20261116;
  SELECT COUNT(*), MAX(cust_trx_type_id) INTO l_cnt, l_new
    FROM ra_cust_trx_types_all WHERE org_id = 896 AND name = 'FC MIGRA 12' AND type = 'INV';
  IF l_bkp1 <> 1 OR l_bkp2 <> 1 THEN RAISE_APPLICATION_ERROR(-20001,'Backup incompleto - no se actualiza'); END IF;
  IF l_cnt  <> 1 THEN RAISE_APPLICATION_ERROR(-20002,'Tipo FC MIGRA 12 (INV) inexistente o duplicado - no se actualiza'); END IF;

  UPDATE ra_customer_trx_all
     SET cust_trx_type_id = l_new, last_update_date = SYSDATE
   WHERE customer_trx_id = 10107328 AND org_id = 896 AND cust_trx_type_id = 3129;
  l_n1 := SQL%ROWCOUNT;

  UPDATE ar_payment_schedules_all
     SET cust_trx_type_id = l_new, last_update_date = SYSDATE
   WHERE customer_trx_id = 10107328 AND cust_trx_type_id = 3129;
  l_n2 := SQL%ROWCOUNT;

  IF l_n1 <> 1 OR l_n2 <> 1 THEN
    ROLLBACK;
    RAISE_APPLICATION_ERROR(-20003,'Filas actualizadas distintas a 1 (rct='||l_n1||', aps='||l_n2||') - ROLLBACK aplicado');
  END IF;
END;
/

PROMPT >>> 6. DESPUES (tipo nuevo en cabecera y payment schedule, distribuciones sin cambios)
SELECT t.customer_trx_id, t.trx_number, tt.name tipo_rct, ps.cust_trx_type_id aps_type, ps.class, ps.status, ps.amount_due_remaining
  FROM ra_customer_trx_all t, ra_cust_trx_types_all tt, ar_payment_schedules_all ps
 WHERE t.customer_trx_id = 10107328
   AND tt.cust_trx_type_id = t.cust_trx_type_id AND tt.org_id = t.org_id
   AND ps.customer_trx_id = t.customer_trx_id;
SELECT d.account_class, SUM(d.amount) amount, SUM(d.acctd_amount) acctd, MAX(d.posting_control_id) pci
  FROM ra_cust_trx_line_gl_dist_all d
 WHERE d.customer_trx_id = 10107328 AND d.account_set_flag = 'N'
 GROUP BY d.account_class ORDER BY d.account_class;

PROMPT
PROMPT *** Revisar la salida. Si esta OK ejecutar COMMIT o ROLLBACK a mano ***
PROMPT ===== FIN =====
SPOOL OFF
