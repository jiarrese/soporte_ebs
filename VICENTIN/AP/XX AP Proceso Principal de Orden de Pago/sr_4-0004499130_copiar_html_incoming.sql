-- =====================================================================
-- SR 4-0004499130 - Copia el HTML del analyzer a la carpeta incoming
-- (/interface/j_aaaa/TAAA1I/incoming), accesible desde el server de app.
-- Usa UTL_FILE.FCOPY entre dos rutas del utl_file_dir. TEST, APPS. F5.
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
SET SERVEROUTPUT ON SIZE UNLIMITED
WHENEVER SQLERROR CONTINUE
SPOOL "D:\soporte_ebs\VICENTIN\AP\XX AP Proceso Principal de Orden de Pago\sr_4-0004499130_copiar_html_incoming.txt"

PROMPT >>> 1. Copia del HTML y del LOG
BEGIN
  UTL_FILE.FCOPY('/u01/app/oracle/appltmp', 'IBYFD_Analyzer_TAAA1I_2026-12-10_17_28.html',
                 '/interface/j_aaaa/TAAA1I/incoming', 'IBYFD_Analyzer_TAAA1I_2026-12-10_17_28.html');
  UTL_FILE.FCOPY('/u01/app/oracle/appltmp', 'IBYFD_Analyzer_TAAA1I_2026-12-10_17_28.log',
                 '/interface/j_aaaa/TAAA1I/incoming', 'IBYFD_Analyzer_TAAA1I_2026-12-10_17_28.log');
END;
/

PROMPT >>> 2. Verificacion en destino (existe / tamano en bytes)
DECLARE
  l_ex BOOLEAN; l_len NUMBER; l_bs BINARY_INTEGER;
BEGIN
  UTL_FILE.FGETATTR('/interface/j_aaaa/TAAA1I/incoming',
                    'IBYFD_Analyzer_TAAA1I_2026-12-10_17_28.html', l_ex, l_len, l_bs);
  IF l_ex THEN
    RAISE_APPLICATION_ERROR(-20000, 'OK - copiado, bytes=' || l_len);
  ELSE
    RAISE_APPLICATION_ERROR(-20001, 'NO SE ENCONTRO EL ARCHIVO EN DESTINO');
  END IF;
END;
/

PROMPT ===== FIN =====
SPOOL OFF
