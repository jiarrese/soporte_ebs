-- =============================================================================
-- 02_recup_espacio_paso1_diag.sql
-- Recuperacion de espacio post depuracion - PASO 1: DIAGNOSTICO (solo lectura)
-- Version rapida: sin DBA_EXTENTS (tardaba mas de 1 hora)
-- Orden:  paso1_diag -> paso2_reorg (se arma con esta salida) -> paso3_resize -> paso1_diag (control final)
-- Conectado como: SYSTEM (o usuario con rol DBA)
-- Alcance (tablespaces): XLA, BOLINF (tablas XX), FND_LOBS y concurrentes,
--          XLA_GLT% (dropeadas / papelera), INTFD e INTFX
-- Salida: D:\soporte_ebs\BUYANOR\DEPURACION\salidas\02_recup_espacio_paso1_diag.txt
-- =============================================================================
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET LINESIZE 250
SET PAGESIZE 5000
WHENEVER SQLERROR CONTINUE
SPOOL D:\soporte_ebs\BUYANOR\DEPURACION\salidas\02_recup_espacio_paso1_diag.txt

PROMPT >>> 1. Tablespaces alcanzados: tipo y espacio (GB)
WITH ts AS (
  SELECT DISTINCT s.tablespace_name
  FROM dba_segments s
  WHERE (s.owner = 'XLA' AND s.segment_name LIKE 'XLA%')
     OR  s.owner = 'BOLINF'
     OR  s.segment_name LIKE 'XLA\_GLT%' ESCAPE '\'
     OR (s.owner = 'APPLSYS' AND s.segment_name IN (
           SELECT table_name FROM dba_tables WHERE owner = 'APPLSYS'
            AND table_name IN ('FND_LOBS','FND_CONCURRENT_REQUESTS','FND_CONCURRENT_PROCESSES',
                               'FND_RUN_REQUESTS','FND_CONC_REQUEST_ARGUMENTS')
           UNION SELECT segment_name FROM dba_lobs WHERE owner = 'APPLSYS' AND table_name = 'FND_LOBS'
           UNION SELECT index_name   FROM dba_lobs WHERE owner = 'APPLSYS' AND table_name = 'FND_LOBS'
           UNION SELECT index_name   FROM dba_indexes WHERE table_owner = 'APPLSYS'
            AND table_name IN ('FND_LOBS','FND_CONCURRENT_REQUESTS','FND_CONCURRENT_PROCESSES',
                               'FND_RUN_REQUESTS','FND_CONC_REQUEST_ARGUMENTS')))
  UNION SELECT ts_name FROM dba_recyclebin
        WHERE owner IN ('XLA','BOLINF','GL','APPS') OR original_name LIKE 'XLA\_GLT%' ESCAPE '\'
  UNION SELECT 'INTFD' FROM dual
  UNION SELECT 'INTFX' FROM dual
), tsp AS (
  SELECT t.tablespace_name FROM dba_tablespaces t
  WHERE t.contents = 'PERMANENT' AND t.tablespace_name IN (SELECT tablespace_name FROM ts)
)
SELECT t.tablespace_name, t.segment_space_management assm, t.bigfile, t.extent_management,
       d.cant_df, ROUND(d.asignado/1024/1024/1024,2) gb_asignado,
       ROUND(NVL(f.libre,0)/1024/1024/1024,2) gb_libre_interno,
       ROUND((d.asignado-NVL(f.libre,0))/1024/1024/1024,2) gb_usado
FROM dba_tablespaces t
JOIN (SELECT tablespace_name, COUNT(*) cant_df, SUM(bytes) asignado FROM dba_data_files GROUP BY tablespace_name) d
  ON d.tablespace_name = t.tablespace_name
LEFT JOIN (SELECT tablespace_name, SUM(bytes) libre FROM dba_free_space GROUP BY tablespace_name) f
  ON f.tablespace_name = t.tablespace_name
WHERE t.tablespace_name IN (SELECT tablespace_name FROM tsp)
ORDER BY gb_asignado DESC;

PROMPT >>> 2. Datafiles: tamano actual y cuanto se puede achicar (MB) - calculado por espacio libre al final del archivo
PROMPT     Ojo: DBA_FREE_SPACE cuenta como libre lo que esta en la papelera, hasta purgarla el resize real puede dar menos
WITH ts AS (
  SELECT DISTINCT s.tablespace_name
  FROM dba_segments s
  WHERE (s.owner = 'XLA' AND s.segment_name LIKE 'XLA%')
     OR  s.owner = 'BOLINF'
     OR  s.segment_name LIKE 'XLA\_GLT%' ESCAPE '\'
     OR (s.owner = 'APPLSYS' AND s.segment_name IN (
           SELECT table_name FROM dba_tables WHERE owner = 'APPLSYS'
            AND table_name IN ('FND_LOBS','FND_CONCURRENT_REQUESTS','FND_CONCURRENT_PROCESSES',
                               'FND_RUN_REQUESTS','FND_CONC_REQUEST_ARGUMENTS')
           UNION SELECT segment_name FROM dba_lobs WHERE owner = 'APPLSYS' AND table_name = 'FND_LOBS'
           UNION SELECT index_name   FROM dba_lobs WHERE owner = 'APPLSYS' AND table_name = 'FND_LOBS'
           UNION SELECT index_name   FROM dba_indexes WHERE table_owner = 'APPLSYS'
            AND table_name IN ('FND_LOBS','FND_CONCURRENT_REQUESTS','FND_CONCURRENT_PROCESSES',
                               'FND_RUN_REQUESTS','FND_CONC_REQUEST_ARGUMENTS')))
  UNION SELECT ts_name FROM dba_recyclebin
        WHERE owner IN ('XLA','BOLINF','GL','APPS') OR original_name LIKE 'XLA\_GLT%' ESCAPE '\'
  UNION SELECT 'INTFD' FROM dual
  UNION SELECT 'INTFX' FROM dual
), tsp AS (
  SELECT t.tablespace_name FROM dba_tablespaces t
  WHERE t.contents = 'PERMANENT' AND t.tablespace_name IN (SELECT tablespace_name FROM ts)
), ult AS (
  SELECT fs.file_id, fs.block_id, fs.blocks,
         ROW_NUMBER() OVER (PARTITION BY fs.file_id ORDER BY fs.block_id DESC) rn
  FROM dba_free_space fs
  WHERE fs.tablespace_name IN (SELECT tablespace_name FROM tsp)
)
SELECT d.tablespace_name, d.file_id, d.file_name,
       CEIL(d.bytes/1024/1024) actual_mb,
       CASE WHEN u.block_id + u.blocks - 1 >= d.user_blocks
            THEN CEIL((u.block_id - 1) * t.block_size/1024/1024)
            ELSE CEIL(d.bytes/1024/1024) END minimo_mb,
       CEIL(d.bytes/1024/1024) -
       CASE WHEN u.block_id + u.blocks - 1 >= d.user_blocks
            THEN CEIL((u.block_id - 1) * t.block_size/1024/1024)
            ELSE CEIL(d.bytes/1024/1024) END achicable_mb,
       d.autoextensible auto_ext, CEIL(d.maxbytes/1024/1024) max_mb
FROM dba_data_files d
JOIN dba_tablespaces t ON t.tablespace_name = d.tablespace_name
LEFT JOIN ult u ON u.file_id = d.file_id AND u.rn = 1
WHERE d.tablespace_name IN (SELECT tablespace_name FROM tsp)
ORDER BY d.tablespace_name, achicable_mb DESC;

PROMPT >>> 2b. Resumen por tablespace: achicable hoy vs libre interno (GB)
WITH ts AS (
  SELECT DISTINCT s.tablespace_name
  FROM dba_segments s
  WHERE (s.owner = 'XLA' AND s.segment_name LIKE 'XLA%')
     OR  s.owner = 'BOLINF'
     OR  s.segment_name LIKE 'XLA\_GLT%' ESCAPE '\'
     OR (s.owner = 'APPLSYS' AND s.segment_name IN (
           SELECT table_name FROM dba_tables WHERE owner = 'APPLSYS'
            AND table_name IN ('FND_LOBS','FND_CONCURRENT_REQUESTS','FND_CONCURRENT_PROCESSES',
                               'FND_RUN_REQUESTS','FND_CONC_REQUEST_ARGUMENTS')
           UNION SELECT segment_name FROM dba_lobs WHERE owner = 'APPLSYS' AND table_name = 'FND_LOBS'
           UNION SELECT index_name   FROM dba_lobs WHERE owner = 'APPLSYS' AND table_name = 'FND_LOBS'
           UNION SELECT index_name   FROM dba_indexes WHERE table_owner = 'APPLSYS'
            AND table_name IN ('FND_LOBS','FND_CONCURRENT_REQUESTS','FND_CONCURRENT_PROCESSES',
                               'FND_RUN_REQUESTS','FND_CONC_REQUEST_ARGUMENTS')))
  UNION SELECT ts_name FROM dba_recyclebin
        WHERE owner IN ('XLA','BOLINF','GL','APPS') OR original_name LIKE 'XLA\_GLT%' ESCAPE '\'
  UNION SELECT 'INTFD' FROM dual
  UNION SELECT 'INTFX' FROM dual
), tsp AS (
  SELECT t.tablespace_name FROM dba_tablespaces t
  WHERE t.contents = 'PERMANENT' AND t.tablespace_name IN (SELECT tablespace_name FROM ts)
), ult AS (
  SELECT fs.file_id, fs.block_id, fs.blocks,
         ROW_NUMBER() OVER (PARTITION BY fs.file_id ORDER BY fs.block_id DESC) rn
  FROM dba_free_space fs
  WHERE fs.tablespace_name IN (SELECT tablespace_name FROM tsp)
)
SELECT d.tablespace_name,
       ROUND(SUM(d.bytes)/1024/1024/1024,2) gb_asignado,
       ROUND(SUM(CASE WHEN u.block_id + u.blocks - 1 >= d.user_blocks
                      THEN d.bytes - (u.block_id - 1) * t.block_size ELSE 0 END)/1024/1024/1024,2) gb_achicable_hoy
FROM dba_data_files d
JOIN dba_tablespaces t ON t.tablespace_name = d.tablespace_name
LEFT JOIN ult u ON u.file_id = d.file_id AND u.rn = 1
WHERE d.tablespace_name IN (SELECT tablespace_name FROM tsp)
GROUP BY d.tablespace_name
ORDER BY gb_achicable_hoy DESC;

PROMPT >>> 3. Papelera (recyclebin) por owner y tablespace: espacio retenido
SELECT r.owner, r.ts_name, r.type, COUNT(*) cant_objetos,
       ROUND(SUM(r.space * t.block_size)/1024/1024/1024,2) gb
FROM dba_recyclebin r
JOIN dba_tablespaces t ON t.tablespace_name = r.ts_name
GROUP BY r.owner, r.ts_name, r.type
ORDER BY gb DESC;

PROMPT >>> 4. Tablas XLA_GLT% que siguen existiendo
SELECT owner, tablespace_name, COUNT(DISTINCT segment_name) cant_segmentos,
       ROUND(SUM(bytes)/1024/1024/1024,2) gb
FROM dba_segments
WHERE segment_name LIKE 'XLA\_GLT%' ESCAPE '\'
GROUP BY owner, tablespace_name
ORDER BY gb DESC;

PROMPT >>> 5. Tablas XX depuradas con DELETE: el DELETE no libera espacio (HWM queda igual)
PROMPT     GB_ESTIM_DATOS = num_rows * avg_row_len (+15%). Solo es confiable si LAST_ANALYZED es posterior al DELETE
SELECT t.table_name, t.tablespace_name, ts.segment_space_management assm, t.row_movement,
       t.num_rows, t.avg_row_len, TO_CHAR(t.last_analyzed,'DD/MM/YYYY HH24:MI') last_analyzed,
       ROUND(s.bytes/1024/1024/1024,3) gb_segmento,
       ROUND(t.num_rows * t.avg_row_len * 1.15/1024/1024/1024,3) gb_estim_datos,
       ROUND((s.bytes - NVL(t.num_rows * t.avg_row_len * 1.15,0))/1024/1024/1024,3) gb_recuperable_estim,
       (SELECT COUNT(*) FROM dba_lobs l WHERE l.owner = t.owner AND l.table_name = t.table_name) cant_lobs,
       (SELECT COUNT(*) FROM dba_indexes i WHERE i.table_owner = t.owner AND i.table_name = t.table_name) cant_idx
FROM dba_tables t
JOIN (SELECT owner, segment_name, SUM(bytes) bytes FROM dba_segments
      WHERE owner = 'BOLINF' GROUP BY owner, segment_name) s
  ON s.owner = t.owner AND s.segment_name = t.table_name
LEFT JOIN dba_tablespaces ts ON ts.tablespace_name = t.tablespace_name
WHERE t.owner = 'BOLINF'
  AND t.table_name IN (
      'XX_AR_DEF_LINES_NC_RETORNO_ALL','XX_AP_VENDOR_HIST_AFIP_ALL','XX_AR_DEF_LIN_ACU_TRANS_ALL','XX_TEMP_AP_AWT_TEMP_DIST_ALL','XX_AR_VENTAS_PROD_ALL','XX_JL_AR_IBBA_CONT_DEBUG','XX_CE_DATANET_MOVIMIENTOS_ALL','XX_AR_CUST_TRX_LINES_ALL','XX_PO_SEND_MAILS_ALL','XX_TEMP_AP_AWT_BUCKETS_ALL','XX_AR_COT_ALL','XX_AR_DEF_HEAD_NC_RETORNO_ALL','XX_AR_ACUM_SALDOS_PER','XX_AP_AUX_PAGOS_MAIL_ALL','XX_AR_LIN_ACUERDO_TRANS_ALL','XX_AR_DEF_HEAD_ACU_TRANS_ALL','XX_AP_DC_INVOICE_DISTRIB_ALL','XX_AR_COMP_MAIL_ALL','XX_IM_GL_LINES_ALL','XX_OM_HIDRO_TRX_L_INT_ALL','XX_OM_HIST_AUTORIZAC_ALL','XX_AR_SDV_ROFINA','XX_OM_STOCK_NEWS_ALL','XX_CE_DATANET_HISTORICO_ALL','XX_IM_EMB_LIB_LINEA_COSTOS_ALL','XX_AP_DC_INVOICES_ALL','XX_PO_REQ_RFQ_RELATIONS','XX_AR_CUST_TRX_ALL','XX_AR_DEF_CLI_ACU_TRANS_ALL','XX_AR_SDC_ROFINA','XX_IM_EMB_FACTURA_LINEAS_ALL','XX_BKP_RCV_TRANSINTER_26042019','XX_AR_HEAD_ACUERDO_TRANS_ALL','XX_BKP_RCV_TRANSINT_26042019_N','XX_OM_HIDRO_TRX_H_INT_ALL','XX_EX_CUST_TRX_TYPES_ALL','XX_IM_COSTO_NACION_COMP_ALL','XX_IM_EMB_DOCUMENTO_GASTOS_ALL','XX_IM_EMB_LIBERAC_LINEAS_ALL','XX_EX_REGLAS_CONSUMO_ALL','XX_EX_PACKING_LIST_LINES_ALL','XX_EX_FORMULAS_IMPOSITIVAS_ALL','XX_EX_PARAMETROS_FORMULA_ALL','XX_EX_REEMB_Y_DERECHOS_DEV_ALL','XX_EX_FACTURACION_ALL','XX_EX_CUSTOMER_TRX_ALL','XX_AP_VENDOR_CAI_ALL','XX_IM_SYSTEM_PARAMETERS_ALL','XX_EX_PERMISOS_EMB_PEDIDO_ALL','XX_EX_TRANSACTION_TYPES_ALL','XX_EX_CUST_TRX_TYP_FORMULA_ALL','XX_OM_HIDRO_TRX_T_INT_ALL','XX_EX_SYSTEM_PARAMETERS_ALL','XX_IM_EMBARQUE_ESTADOS_ALL','XX_IM_EMBARQUE_FACTURAS_ALL','XX_IM_EMBARQUE_FACT_EXT_ALL','XX_IM_EMBARQUE_LINEAS_ALL','XX_IM_GL_HEADERS_ALL','XX_AR_DIF_CB_TMP','XX_AR_DIFCB_LINES_TMP','XX_AR_REG_EXEC_CCU','XX_IM_EMBARQUES_ALL','XX_IM_EMBARQUE_DOCUMENTOS_ALL','XX_IM_EMB_LIB_LIN_RECEP_ALL','XX_EX_COMPONENTES_FORMULA_ALL','XX_RA_INTERFACE_LINES','XX_EX_FOB_DETAILS_ALL','XX_EX_PERMISOS_EMB_LINEAS_ALL','XX_XTR_PER_EMBARQUE','XX_AR_DEF_CLI_NC_RETORNO_ALL','XX_AR_SDC_ROFINA_TIPO_COMP','XX_DEPU_COUNT_LINEAS','XX_EX_FACTURACION_LINEAS_ALL','XX_IM_EMBARQUE_LIBERAC_ALL','XX_IM_TIPO_PRODUCTOS_ALL','XX_IM_EMB_FC_DISTRIB_ALL','XX_EX_ORDER_HEADERS_ALL','XX_EX_PACKING_LIST_HEADERS_ALL','XX_AP_AR_RG_3572_ALL','XX_EX_CONCEPTOS_ALL','XX_EX_PERMISOS_EMBARQUE_ALL','XX_EX_CONTROL_AGRUPAMIENTO_ALL','XX_EX_ALICUOTAS_FORMULA_ALL','XX_AR_CLI_ACUERDO_TRANS_ALL')
ORDER BY gb_segmento DESC;

PROMPT >>> 6. FND_LOBS: tipo de LOB y tamano (define como se compacta)
SELECT l.column_name, l.segment_name, l.tablespace_name, l.securefile, l.in_row, l.chunk, l.retention,
       ts.segment_space_management assm,
       ROUND(s.bytes/1024/1024/1024,2) gb_segmento_lob
FROM dba_lobs l
JOIN dba_tablespaces ts ON ts.tablespace_name = l.tablespace_name
LEFT JOIN (SELECT segment_name, SUM(bytes) bytes FROM dba_segments WHERE owner = 'APPLSYS' GROUP BY segment_name) s
       ON s.segment_name = l.segment_name
WHERE l.owner = 'APPLSYS' AND l.table_name = 'FND_LOBS';

SELECT 'FND_LOBS tabla' objeto, t.num_rows, TO_CHAR(t.last_analyzed,'DD/MM/YYYY HH24:MI') last_analyzed,
       ROUND(SUM(s.bytes)/1024/1024/1024,2) gb
FROM dba_tables t JOIN dba_segments s ON s.owner = t.owner AND s.segment_name = t.table_name
WHERE t.owner = 'APPLSYS' AND t.table_name = 'FND_LOBS'
GROUP BY t.num_rows, t.last_analyzed;

PROMPT >>> 7. Tablas auxiliares de la depuracion creadas en los ultimos 30 dias que siguen existiendo
SELECT o.owner, o.object_name, TO_CHAR(o.created,'DD/MM/YYYY HH24:MI') creada,
       ROUND(NVL(SUM(s.bytes),0)/1024/1024/1024,2) gb
FROM dba_objects o
LEFT JOIN dba_segments s ON s.owner = o.owner AND s.segment_name = o.object_name
WHERE o.object_type = 'TABLE'
  AND o.owner IN ('XLA','BOLINF','APPS','APPLSYS')
  AND o.created >= SYSDATE - 30
  AND (o.object_name LIKE '%TMP%' OR o.object_name LIKE '%\_NEW' ESCAPE '\'
       OR o.object_name LIKE '%BKP%' OR o.object_name LIKE '%AUX%')
GROUP BY o.owner, o.object_name, o.created
ORDER BY gb DESC;

PROMPT ===== FIN =====
SPOOL OFF
