-- Extrae fuentes de la cuenta corriente unificada (reporte XXAPARSR) para agregar filtro de ajustes aprobados
-- Ejecutar con F5 en TOAD. Salida: D:\soporte_ebs\TPR\AR\Cta Corriente estado ajustes\salidas\extraer_fuentes_ctacte_unif.txt
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET PAGESIZE 0
SET LINESIZE 4000
SET LONG 2000000
SET LONGCHUNKSIZE 4000
WHENEVER SQLERROR CONTINUE
SPOOL "D:\soporte_ebs\TPR\AR\Cta Corriente estado ajustes\salidas\extraer_fuentes_ctacte_unif.txt"

PROMPT >>> 1. Objetos y owner
SELECT owner||'.'||object_name||' | '||object_type||' | '||status
  FROM all_objects
 WHERE object_name IN ('XX_PRUEBA_AP_AR_CTA_CTE_UNIF_V','XX_AP_AR_IMP_CTA_UNIF_PK','XX_AP_AR_CTACTE_CUIT','XX_AP_AR_FID_CTACTE_CUIT')
 ORDER BY object_name, object_type;

PROMPT >>> 2. Dependencias de la vista (vistas anidadas)
SELECT referenced_owner||'.'||referenced_name||' | '||referenced_type
  FROM all_dependencies
 WHERE name = 'XX_PRUEBA_AP_AR_CTA_CTE_UNIF_V'
   AND referenced_owner NOT IN ('SYS','PUBLIC')
 ORDER BY referenced_name;

PROMPT >>> 3. Texto de la vista XX_PRUEBA_AP_AR_CTA_CTE_UNIF_V
SELECT text FROM all_views WHERE view_name = 'XX_PRUEBA_AP_AR_CTA_CTE_UNIF_V';

PROMPT >>> 4. Vistas XX que leen AR_ADJUSTMENTS_ALL
SELECT owner||'.'||name||' | '||type
  FROM all_dependencies
 WHERE referenced_name IN ('AR_ADJUSTMENTS_ALL','AR_ADJUSTMENTS')
   AND name LIKE 'XX%'
 ORDER BY name;

PROMPT >>> 5. Lineas con AR_ADJUSTMENTS en XX_AP_AR_IMP_CTA_UNIF_PK
SELECT type||' '||LPAD(line,5)||': '||RTRIM(text,CHR(10))
  FROM all_source
 WHERE name = 'XX_AP_AR_IMP_CTA_UNIF_PK'
   AND UPPER(text) LIKE '%ADJUST%'
 ORDER BY type, line;

PROMPT >>> 6. Package body XX_AP_AR_IMP_CTA_UNIF_PK completo
SELECT LPAD(line,5)||': '||RTRIM(text,CHR(10))
  FROM all_source
 WHERE name = 'XX_AP_AR_IMP_CTA_UNIF_PK'
   AND type = 'PACKAGE BODY'
 ORDER BY line;

PROMPT ===== FIN =====
SPOOL OFF
