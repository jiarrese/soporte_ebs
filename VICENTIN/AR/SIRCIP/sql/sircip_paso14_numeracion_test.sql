/* =====================================================================
   SIRCIP - PASO 14 (SOLO TEST): numeracion del origen FC A-0056 MAN desfasada
   APP-AR-11450 "Este Numero de Transaccion ya existe".
   1) Diagnostico del origen y su secuencia  2) Avanza la secuencia al maximo usado + 1
   El bloque 3 solo actua si la instancia EBS es TAAA1I.
   Salida: D:\soporte_ebs\VICENTIN\AR\SIRCIP\salidas\sircip_paso14_numeracion_test.txt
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
SET SERVEROUTPUT ON SIZE UNLIMITED
WHENEVER SQLERROR CONTINUE
SPOOL D:\soporte_ebs\VICENTIN\AR\SIRCIP\salidas\sircip_paso14_numeracion_test.txt

PROMPT >>> 1. Origen FC A-0056 MAN
SELECT batch_source_id, name, auto_trx_numbering_flag, last_batch_num, copy_doc_number_flag,
       global_attribute_category, global_attribute1, global_attribute2, global_attribute3, global_attribute4
  FROM ra_batch_sources_all WHERE org_id = 83 AND name = 'FC A-0056 MAN';

PROMPT >>> 2. Secuencias de numeracion del origen y ultimo numero usado
SELECT s.sequence_owner, s.sequence_name, s.last_number, s.increment_by, s.cache_size
  FROM dba_sequences s, ra_batch_sources_all b
 WHERE b.org_id = 83 AND b.name = 'FC A-0056 MAN'
   AND s.sequence_name LIKE 'RA_TRX_NUMBER_' || b.batch_source_id || '%';
SELECT MAX(TO_NUMBER(REGEXP_SUBSTR(t.trx_number, '[0-9]+$'))) ultimo_usado, COUNT(*) comprobantes
  FROM ra_customer_trx_all t, ra_batch_sources_all b
 WHERE b.org_id = 83 AND b.name = 'FC A-0056 MAN'
   AND t.batch_source_id = b.batch_source_id AND t.org_id = 83
   AND t.trx_number LIKE 'A-0056-%';

PROMPT >>> 3. Avanzar secuencia al maximo usado + 1 (solo TAAA1I)
DECLARE
  v_inst  VARCHAR2(30);
  v_seq   VARCHAR2(61);
  v_max   NUMBER;
  v_act   NUMBER;
  v_dummy NUMBER;
BEGIN
  SELECT applications_system_name INTO v_inst FROM fnd_product_groups;
  IF v_inst <> 'TAAA1I' THEN
    dbms_output.put_line('Instancia ' || v_inst || ': no se modifica nada');
    RETURN;
  END IF;
  SELECT s.sequence_owner || '.' || s.sequence_name INTO v_seq
    FROM dba_sequences s, ra_batch_sources_all b
   WHERE b.org_id = 83 AND b.name = 'FC A-0056 MAN'
     AND s.sequence_name = 'RA_TRX_NUMBER_' || b.batch_source_id || '_83_S';
  SELECT MAX(TO_NUMBER(REGEXP_SUBSTR(t.trx_number, '[0-9]+$'))) INTO v_max
    FROM ra_customer_trx_all t, ra_batch_sources_all b
   WHERE b.org_id = 83 AND b.name = 'FC A-0056 MAN'
     AND t.batch_source_id = b.batch_source_id AND t.org_id = 83 AND t.trx_number LIKE 'A-0056-%';
  EXECUTE IMMEDIATE 'SELECT ' || v_seq || '.NEXTVAL FROM dual' INTO v_act;
  dbms_output.put_line('Secuencia ' || v_seq || ' actual ' || v_act || ' - maximo usado ' || v_max);
  IF v_act <= v_max THEN
    EXECUTE IMMEDIATE 'ALTER SEQUENCE ' || v_seq || ' INCREMENT BY ' || (v_max - v_act + 1);
    EXECUTE IMMEDIATE 'SELECT ' || v_seq || '.NEXTVAL FROM dual' INTO v_dummy;
    EXECUTE IMMEDIATE 'ALTER SEQUENCE ' || v_seq || ' INCREMENT BY 1';
    dbms_output.put_line('Secuencia avanzada a ' || v_dummy || '. Proximo numero: ' || (v_dummy + 1));
  ELSE
    dbms_output.put_line('La secuencia ya esta por delante del maximo usado: no se modifica');
  END IF;
EXCEPTION
  WHEN NO_DATA_FOUND THEN
    dbms_output.put_line('No se encontro la secuencia RA_TRX_NUMBER_<id>_83_S: ver bloques 1 y 2 (numeracion por otro mecanismo)');
  WHEN OTHERS THEN
    dbms_output.put_line('Error: ' || SQLERRM);
END;
/

PROMPT >>> 4. POST
SELECT s.sequence_owner, s.sequence_name, s.last_number
  FROM dba_sequences s, ra_batch_sources_all b
 WHERE b.org_id = 83 AND b.name = 'FC A-0056 MAN'
   AND s.sequence_name LIKE 'RA_TRX_NUMBER_' || b.batch_source_id || '%';

PROMPT ===== FIN =====
SPOOL OFF
