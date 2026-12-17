-- =====================================================================
-- 02 - FIX: pone en la Direccion de los lotes (AR_BATCHES_ALL.ATTRIBUTE3)
--      el BILL_TO de la factura, para que aparezca en el LOV de XXARAPLIC.
--      Guarda el valor anterior en BOLINF.BKP_AR_BATCHES_DIRECCION
--      (se crea la primera vez y se reutiliza en los proximos casos).
--
-- Uso: cambiar SOLO las 3 constantes del bloque (c_org, c_trx, c_lotes).
--      Solo actualiza lotes cuyo cliente (ATTRIBUTE1) sea el de la factura.
--      Despues de aplicar en el form, correr 03_rollback_lote_direccion.sql
--      Ejecutar con F5 en TOAD.
-- Orden: 01 (diag) -> 02 (este) -> aplicar en XXARAPLIC -> 03 (rollback)
-- =====================================================================
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET LINESIZE 300
SET PAGESIZE 5000
SET SERVEROUTPUT ON SIZE 1000000
WHENEVER SQLERROR CONTINUE
SPOOL "D:\soporte_ebs\BUYANOR\AR\Aplicar Recibo a Factura\salidas\02_fix_lote_direccion.txt"

PROMPT >>> 1. Backup + actualizacion de la Direccion de los lotes
DECLARE
  -- ===== PARAMETROS =====
  c_org    CONSTANT NUMBER        := 824;                 -- BUYANOR UO
  c_trx    CONSTANT VARCHAR2(30)  := 'A-0013-00003871';   -- factura a cancelar
  c_lotes  CONSTANT VARCHAR2(400) := ',862818,862819,';   -- lotes, entre comas
  -- ======================
  v_site   NUMBER;
  v_cust   NUMBER;
  v_cnt    NUMBER;
  v_upd    NUMBER;
BEGIN
  SELECT bill_to_site_use_id, bill_to_customer_id
    INTO v_site, v_cust
    FROM ra_customer_trx_all
   WHERE org_id = c_org AND trx_number = c_trx;

  DBMS_OUTPUT.PUT_LINE('Factura ' || c_trx || ' -> cliente_id ' || v_cust || ' / BILL_TO site_use_id ' || v_site);

  SELECT COUNT(*) INTO v_cnt FROM all_tables
   WHERE owner = 'BOLINF' AND table_name = 'BKP_AR_BATCHES_DIRECCION';
  IF v_cnt = 0 THEN
    EXECUTE IMMEDIATE 'CREATE TABLE bolinf.bkp_ar_batches_direccion (
                         batch_id NUMBER, org_id NUMBER, name VARCHAR2(30),
                         attribute1 VARCHAR2(150), attribute3_old VARCHAR2(150),
                         attribute3_new VARCHAR2(150), trx_number VARCHAR2(30),
                         fecha_bkp DATE, restaurado VARCHAR2(1))';
    DBMS_OUTPUT.PUT_LINE('Creada tabla BOLINF.BKP_AR_BATCHES_DIRECCION');
  END IF;

  FOR r IN (SELECT batch_id, name, attribute1, attribute3
              FROM ar_batches_all
             WHERE org_id = c_org
               AND INSTR(c_lotes, ',' || name || ',') > 0
               AND attribute_category = 'XX_AR_LOTE_RECIBO'
             FOR UPDATE) LOOP
    IF r.attribute1 <> TO_CHAR(v_cust) THEN
      DBMS_OUTPUT.PUT_LINE('Lote ' || r.name || ': OMITIDO, el cliente del lote (' || r.attribute1 || ') no es el de la factura');
    ELSIF r.attribute3 = TO_CHAR(v_site) THEN
      DBMS_OUTPUT.PUT_LINE('Lote ' || r.name || ': ya tiene la direccion ' || v_site || ', sin cambios');
    ELSE
      EXECUTE IMMEDIATE 'INSERT INTO bolinf.bkp_ar_batches_direccion
                         VALUES (:1, :2, :3, :4, :5, :6, :7, SYSDATE, ''N'')'
        USING r.batch_id, c_org, r.name, r.attribute1, r.attribute3, TO_CHAR(v_site), c_trx;
      UPDATE ar_batches_all
         SET attribute3 = TO_CHAR(v_site)
       WHERE batch_id = r.batch_id;
      v_upd := SQL%ROWCOUNT;
      DBMS_OUTPUT.PUT_LINE('Lote ' || r.name || ': direccion ' || r.attribute3 || ' -> ' || v_site || ' (' || v_upd || ' fila)');
    END IF;
  END LOOP;

  COMMIT;
  DBMS_OUTPUT.PUT_LINE('COMMIT OK');
EXCEPTION
  WHEN NO_DATA_FOUND THEN
    ROLLBACK;
    DBMS_OUTPUT.PUT_LINE('ERROR: no existe la factura ' || c_trx || ' en org ' || c_org);
  WHEN OTHERS THEN
    ROLLBACK;
    DBMS_OUTPUT.PUT_LINE('ERROR: ' || SQLERRM || ' - ROLLBACK, no se modifico nada');
END;
/

PROMPT >>> 2. POST - backup registrado
SELECT name lote, attribute3_old, attribute3_new, trx_number, fecha_bkp, restaurado
  FROM bolinf.bkp_ar_batches_direccion
 ORDER BY fecha_bkp DESC;

PROMPT ===== FIN =====
SPOOL OFF
