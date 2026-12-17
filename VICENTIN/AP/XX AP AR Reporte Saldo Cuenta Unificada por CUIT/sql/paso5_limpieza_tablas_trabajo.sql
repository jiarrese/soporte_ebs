-- paso5_limpieza_tablas_trabajo.sql - borra las tablas de trabajo del paso4
SET ECHO OFF
SET FEEDBACK OFF
SET DEFINE OFF
WHENEVER SQLERROR CONTINUE
SPOOL "D:\soporte_ebs\VICENTIN\AP\XX AP AR Reporte Saldo Cuenta Unificada por CUIT\salidas\paso5_limpieza.txt"
PROMPT >>> Drop tablas de trabajo
DROP TABLE bolinf.xx_val_conc_aux_20261028 PURGE;
DROP TABLE bolinf.xx_val_conc_cuit_20261028 PURGE;
SELECT COUNT(*) quedan FROM dba_tables WHERE owner = 'BOLINF' AND table_name LIKE 'XX_VAL_CONC%20261028';
PROMPT ===== FIN =====
SPOOL OFF
