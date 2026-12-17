-- =====================================================================
-- TPR - SC UDM Pallet - PASO 4
-- Personalizacion descartada (reglas 2760/2761 apagadas, sigue Pallet).
-- Busca en el codigo PL/SQL de la base lo que CUSTOM.pll pueda llamar
-- para POXRQERQ / Pallet / UDM de la solicitud.
-- Solo SELECTs. F5 en TOAD. Salida: salidas\diag_uom_pallet_sc_paso4.txt
-- =====================================================================
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET LINESIZE 1000
SET PAGESIZE 50000
WHENEVER SQLERROR CONTINUE
SPOOL "D:\soporte_ebs\TPR\PO\Cambio unidad de medida en SC\salidas\diag_uom_pallet_sc_paso4.txt"

PROMPT >>> 1. Codigo custom (no Oracle) que menciona Pallet / POXRQERQ / UDM de lineas de SC
SELECT s.owner || '.' || s.name || ' (' || s.type || ') L' || s.line || ': ' || TRIM(s.text) linea
  FROM dba_source s
 WHERE s.owner IN ('APPS', 'BOLINF', 'XX', 'XXCUS')
   AND (s.name LIKE 'XX%' OR s.owner <> 'APPS')
   AND (   UPPER(s.text) LIKE '%PALLET%'
        OR UPPER(s.text) LIKE '%POXRQERQ%'
        OR UPPER(s.text) LIKE '%UNIT_MEAS_LOOKUP_CODE_TL%'
        OR UPPER(s.text) LIKE '%''PAL''%')
 ORDER BY s.owner, s.name, s.type, s.line;

PROMPT >>> 2. Objetos custom modificados alrededor de jun/2022 (cuando se creo la regla PC%)
SELECT o.owner || '.' || o.object_name || ' (' || o.object_type || ') creado=' || TO_CHAR(o.created, 'DD/MM/YYYY')
       || ' modif=' || TO_CHAR(o.last_ddl_time, 'DD/MM/YYYY') || ' ' || o.status linea
  FROM dba_objects o
 WHERE o.object_name LIKE 'XX%P%O%'
   AND o.object_type IN ('PACKAGE', 'PACKAGE BODY', 'FUNCTION', 'PROCEDURE')
   AND o.last_ddl_time BETWEEN TO_DATE('01/03/2022', 'DD/MM/YYYY') AND TO_DATE('31/12/2022', 'DD/MM/YYYY')
 ORDER BY o.last_ddl_time;

PROMPT ===== FIN =====
SPOOL OFF
