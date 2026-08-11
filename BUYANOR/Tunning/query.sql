

-- Qué columnas tiene N1 y los demás índices de la tabla
SELECT i.index_name, c.column_position, c.column_name
FROM   dba_ind_columns c, dba_indexes i
WHERE  i.table_name  = 'XX_INV_REMITOS_IMPRESOS'
AND    i.owner       = 'BOLINF'
AND    i.index_name  = c.index_name
--AND    i.index_owner = c.index_owner
ORDER  BY i.index_name, c.column_position;

-- Selectividad: cuántas filas, y cuán únicos son waybill + org
SELECT COUNT(*)                                                total_filas,
       COUNT(DISTINCT waybill_airbill)                         waybills,
       COUNT(DISTINCT waybill_airbill||'|'||organization_id)   waybill_org
FROM   bolinf.xx_inv_remitos_impresos;

SELECT DISTINCT tablespace_name FROM dba_indexes
WHERE table_name='XX_INV_REMITOS_IMPRESOS' AND owner='BOLINF';

CREATE INDEX BOLINF.XX_INV_REMITOS_IMPRESOS_N2
   ON BOLINF.XX_INV_REMITOS_IMPRESOS (WAYBILL_AIRBILL, ORGANIZATION_ID)
   
   
   DROP INDEX BOLINF.XX_INV_REMITOS_IMPRESOS_N2;
   
   CREATE INDEX BOLINF.XX_INV_REMITOS_IMPRESOS_N2
   ON BOLINF.XX_INV_REMITOS_IMPRESOS (WAYBILL_AIRBILL, ORGANIZATION_ID)
   TABLESPACE INTFX
   COMPUTE STATISTICS
   ONLINE;
   
   
-- con el SQL_ID del reporte (buscalo en v$sql por texto)
SELECT * FROM TABLE(
  DBMS_XPLAN.DISPLAY_CURSOR('5yj1z81njs7t2', NULL, 'ADVANCED ALLSTATS LAST'));   
  
  
  SELECT text FROM dba_views
WHERE view_name = 'RA_CUSTOMER_TRX_PARTIAL_V' AND owner = 'APPS';