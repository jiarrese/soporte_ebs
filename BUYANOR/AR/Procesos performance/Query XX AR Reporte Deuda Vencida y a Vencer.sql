

SELECT index_name, column_name, column_position
  FROM dba_ind_columns
 WHERE index_name = 'XX_AR_CASH_RECEIPTS_N16'
   AND table_owner = 'AR'
 ORDER BY column_position;

SELECT num_rows, last_analyzed
  FROM dba_tables
 WHERE table_name = 'AR_CASH_RECEIPTS_ALL'
   AND owner = 'AR';
   
   SELECT COUNT(*), COUNT(DISTINCT attribute1)
  FROM ar.ar_batches_all
 WHERE attribute1 IS NOT NULL;
 
 SELECT index_name, column_name, column_position
  FROM dba_ind_columns
 WHERE index_name = 'HZ_CUST_SITE_USES_N5'
 ORDER BY column_position;

SELECT index_name, table_name, column_expression
  FROM dba_ind_expressions
 WHERE index_name IN ('IDX$$_1B13C000C','IDX$$_1B13C000D');
 
 
 SELECT index_name, status, last_analyzed, num_rows
  FROM dba_indexes
 WHERE index_name = 'XX_AR_BATCHES_ATTR1_N1';

SELECT index_name, column_name, column_position
  FROM dba_ind_columns
 WHERE index_name = 'XX_AR_BATCHES_ATTR1_N1'
 ORDER BY column_position;