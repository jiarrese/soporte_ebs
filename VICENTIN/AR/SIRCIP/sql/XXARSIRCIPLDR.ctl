-- SIRCIP - Vicentin: carga del padron COMARB (TXT 7 campos) a staging
-- Ubicacion: $XBOL_TOP/bin/XXARSIRCIPLDR.ctl
-- Carga cada linea completa; el parseo y la validacion los hace
-- XX_SIRCIP_PKG.PROCESO_PADRON (la razon social puede traer comas).
OPTIONS (ERRORS=0)
LOAD DATA
REPLACE
INTO TABLE XX_SIRCIP_PADRON_STG
TRAILING NULLCOLS
(
  linea          CHAR(4000) TERMINATED BY X'1E' "RTRIM(:linea, CHR(13))",
  nro            RECNUM,
  creation_date  SYSDATE
)
