/* =====================================================================
   SIRCIP - VICENTIN (org 83) - PASO 34: Que paquete llama el reporte XXARXNPX (Oracle Reports)
   para armar la leyenda de percepciones. Busca en el SQL compartido las llamadas de la impresion de hoy.
   Solo SELECT. Correr con F5 en TOAD (idealmente despues de reimprimir A-0058-00035214).
   Salida: D:\soporte_ebs\VICENTIN\AR\SIRCIP\salidas\sircip_paso34_paquete_impresion.txt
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
SPOOL D:\soporte_ebs\VICENTIN\AR\SIRCIP\salidas\sircip_paso34_paquete_impresion.txt

PROMPT >>> 1. SQL compartido que llama a los paquetes de impresion o usa XX_AR_AUX_OTROS_IMP
SELECT s.module, s.parsing_schema_name, TO_CHAR(s.last_active_time, 'DD/MM HH24:MI') ultimo_uso, s.executions,
       SUBSTR(s.sql_text, 1, 300) sql_text
  FROM v$sqlarea s
 WHERE (UPPER(s.sql_text) LIKE '%XX_AR_IMP_FAC%' OR UPPER(s.sql_text) LIKE '%XX_AR_AUX_OTROS_IMP%'
        OR UPPER(s.sql_text) LIKE '%GEN_TABLA_OT_IMP%')
   AND UPPER(s.sql_text) NOT LIKE '%V$SQLAREA%'
 ORDER BY s.last_active_time DESC;

PROMPT >>> 2. Tipo de tabla XX_AR_AUX_OTROS_IMP (temporal o fisica) y filas de la factura de prueba
SELECT owner, table_name, temporary, duration FROM dba_tables WHERE table_name = 'XX_AR_AUX_OTROS_IMP';
SELECT * FROM xx_ar_aux_otros_imp WHERE trx_id = 4674611;

PROMPT >>> 3. Procedimientos publicos de los paquetes de impresion (spec)
SELECT owner, object_name, procedure_name
  FROM dba_procedures
 WHERE object_name IN ('XX_AR_IMP_FACTURAS_PK', 'XX_AR_IMP_FACCAEA_PK')
   AND procedure_name IS NOT NULL
 ORDER BY 1, 2, 3;

PROMPT ===== FIN =====
SPOOL OFF
