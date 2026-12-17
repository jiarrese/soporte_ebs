SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET LINESIZE 300
WHENEVER SQLERROR CONTINUE
SPOOL "D:\soporte_ebs\VICENTIN\INV\Error en ajustes de INV\salidas\org_103.txt"
PROMPT >>> Organizacion de inventario 103
SELECT mp.organization_id, mp.organization_code, hou.name org_inventario
  FROM mtl_parameters mp
  JOIN hr_all_organization_units hou ON hou.organization_id = mp.organization_id
 WHERE mp.organization_id = 103;
PROMPT ===== FIN =====
SPOOL OFF
