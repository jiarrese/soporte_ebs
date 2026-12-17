-- =====================================================================
-- 03 - ROLLBACK: devuelve la Direccion de los lotes al valor original
--      guardado por 02_fix_lote_direccion.sql en BOLINF.BKP_AR_BATCHES_DIRECCION.
--      Correr DESPUES de aplicar los recibos en XXARAPLIC.
--      Las aplicaciones ya hechas NO se ven afectadas.
--
-- Uso: cambiar SOLO c_org y c_lotes. Ejecutar con F5 en TOAD.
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
SPOOL "D:\soporte_ebs\BUYANOR\AR\Aplicar Recibo a Factura\salidas\03_rollback_lote_direccion.txt"

PROMPT >>> 1. Restaurar Direccion original de los lotes
DECLARE
  -- ===== PARAMETROS =====
  c_org    CONSTANT NUMBER        := 824;
  c_lotes  CONSTANT VARCHAR2(400) := ',862818,862819,';
  -- ======================
  TYPE t_cur IS REF CURSOR;
  cur      t_cur;
  v_batch  NUMBER;
  v_name   VARCHAR2(30);
  v_old    VARCHAR2(150);
  v_new    VARCHAR2(150);
BEGIN
  OPEN cur FOR
    'SELECT batch_id, name, attribute3_old, attribute3_new
       FROM bolinf.bkp_ar_batches_direccion
      WHERE org_id = :1 AND INSTR(:2, '','' || name || '','') > 0 AND restaurado = ''N''
      ORDER BY fecha_bkp' USING c_org, c_lotes;
  LOOP
    FETCH cur INTO v_batch, v_name, v_old, v_new;
    EXIT WHEN cur%NOTFOUND;
    UPDATE ar_batches_all
       SET attribute3 = v_old
     WHERE batch_id = v_batch AND attribute3 = v_new;
    IF SQL%ROWCOUNT = 1 THEN
      EXECUTE IMMEDIATE 'UPDATE bolinf.bkp_ar_batches_direccion SET restaurado = ''S''
                          WHERE batch_id = :1 AND restaurado = ''N''' USING v_batch;
      DBMS_OUTPUT.PUT_LINE('Lote ' || v_name || ': direccion ' || v_new || ' -> ' || v_old);
    ELSE
      DBMS_OUTPUT.PUT_LINE('Lote ' || v_name || ': OMITIDO, la direccion actual no es ' || v_new);
    END IF;
  END LOOP;
  CLOSE cur;
  COMMIT;
  DBMS_OUTPUT.PUT_LINE('COMMIT OK');
EXCEPTION
  WHEN OTHERS THEN
    ROLLBACK;
    DBMS_OUTPUT.PUT_LINE('ERROR: ' || SQLERRM || ' - ROLLBACK, no se modifico nada');
END;
/

PROMPT >>> 2. POST - estado del backup y direccion actual de los lotes
SELECT k.name lote, k.attribute3_old, k.attribute3_new, k.restaurado, b.attribute3 direccion_actual, k.fecha_bkp
  FROM bolinf.bkp_ar_batches_direccion k
  JOIN ar_batches_all b ON b.batch_id = k.batch_id
 ORDER BY k.fecha_bkp DESC;

PROMPT ===== FIN =====
SPOOL OFF
