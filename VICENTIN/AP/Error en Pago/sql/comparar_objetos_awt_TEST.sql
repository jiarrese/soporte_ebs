-- =====================================================================
-- Comparación de objetos de retenciones TEST vs el otro ambiente
-- Correr en TEST con F5 en TOAD. Solo SELECTs.
-- Saca fecha DDL, cantidad de lineas y hash del fuente por objeto,
-- y vuelca el fuente completo de los paquetes custom para diff.
-- =====================================================================
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET LINESIZE 400
SET PAGESIZE 5000
WHENEVER SQLERROR CONTINUE
SPOOL "D:\soporte_ebs\VICENTIN\AP\Error en Pago\salidas\comparar_objetos_awt_TEST.txt"

PROMPT >>> 1. Base de datos
SELECT name, created, TO_CHAR(SYSDATE,'DD/MM/YYYY HH24:MI') ahora FROM v$database;

PROMPT >>> 2. Fecha de creacion / DDL de los objetos
SELECT owner, object_name, object_type, status, TO_CHAR(created,'DD/MM/YYYY HH24:MI:SS') creado,
       TO_CHAR(last_ddl_time,'DD/MM/YYYY HH24:MI:SS') ultimo_ddl
  FROM dba_objects
 WHERE object_name IN ('JL_ZZ_AP_WITHHOLDING_PKG','JL_AR_AP_WITHHOLDING_PKG','JL_ZZ_AP_LIBRARY_1_PKG',
                       'AP_CALC_WITHHOLDING_PKG','AP_WITHHOLDING_PKG','AP_AWT_TEMP_DISTRIBUTIONS_V',
                       'AP_AWT_TAX_RATES_ALL1_DFV','XX_AP_CALC_AWT_PKG','XX_AP_RETENER_PAYM_SCH_PKG',
                       'XX_AP_REEMPLAZO_AWT_PK','XX_AP_AWT_TEMP_DIST_ALL_BIU','XX_AP_INV_DIS_WH_BI_TRG',
                       'XX_AP_AWT_BUCKETS_ALL_BIU','XX_AP_CH3_UTIL_PK')
 ORDER BY object_name, object_type, owner;

PROMPT >>> 3. Huella del fuente (lineas, largo total, hash). Si coincide con el otro ambiente, el codigo es el mismo
SELECT owner, name, type, COUNT(*) lineas, SUM(LENGTH(text)) largo,
       SUM(ORA_HASH(line || '|' || RTRIM(RTRIM(text, CHR(10)), CHR(13)))) hash_fuente
  FROM dba_source
 WHERE name IN ('JL_ZZ_AP_WITHHOLDING_PKG','JL_AR_AP_WITHHOLDING_PKG','JL_ZZ_AP_LIBRARY_1_PKG',
                'AP_CALC_WITHHOLDING_PKG','AP_WITHHOLDING_PKG',
                'XX_AP_CALC_AWT_PKG','XX_AP_RETENER_PAYM_SCH_PKG','XX_AP_REEMPLAZO_AWT_PK',
                'XX_AP_AWT_TEMP_DIST_ALL_BIU','XX_AP_INV_DIS_WH_BI_TRG','XX_AP_AWT_BUCKETS_ALL_BIU',
                'XX_AP_CH3_UTIL_PK')
 GROUP BY owner, name, type
 ORDER BY name, type, owner;

PROMPT >>> 4. Version ($Header) de los paquetes
SELECT name, type, TRIM(SUBSTR(text, INSTR(text, '$Header'), 120)) header
  FROM dba_source
 WHERE name IN ('JL_ZZ_AP_WITHHOLDING_PKG','JL_AR_AP_WITHHOLDING_PKG','JL_ZZ_AP_LIBRARY_1_PKG',
                'AP_CALC_WITHHOLDING_PKG','AP_WITHHOLDING_PKG',
                'XX_AP_CALC_AWT_PKG','XX_AP_RETENER_PAYM_SCH_PKG','XX_AP_REEMPLAZO_AWT_PK')
   AND text LIKE '%$Header%'
 ORDER BY name, type;

PROMPT >>> 5. Fuente completo de los custom (para diff)
SELECT name || '|' || type || '|' || line || '|' || RTRIM(RTRIM(text, CHR(10)), CHR(13)) txt
  FROM dba_source
 WHERE owner = 'BOLINF'
   AND name IN ('XX_AP_CALC_AWT_PKG','XX_AP_RETENER_PAYM_SCH_PKG','XX_AP_REEMPLAZO_AWT_PK')
 ORDER BY name, type, line;

PROMPT ===== FIN =====
SPOOL OFF
