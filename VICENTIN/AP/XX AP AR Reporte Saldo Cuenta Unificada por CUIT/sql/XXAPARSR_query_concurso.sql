-- XXAPARSR (XX AP AR Reporte Saldo Cuenta Unificada por CUIT - Archivo)
-- Query Q_1 nueva: +2 columnas al final (SALDO CONCURSO USD | SALDO CONCURSO CONV)
-- y filtro WHERE para que no se pierdan los CUIT que solo tienen saldo de concurso.
SELECT  
   'CUIT'                   CUIT,
   'RAZON'                  RAZON,
   'SALDO PESOS'            SALDO_PESOS,
   'SALDO DOLARES'          SALDO_DOLARES,
   'SALDO EURO'             SALDO_EURO,
   'SALDO OTRO'             SALDO_OTRO,
   'SALDO CLI-PROV'         SALDO_CLI_PROV,
   'SALDO CONCURSO USD'     SALDO_CONC_USD,
   'SALDO CONCURSO CONV'    SALDO_CONC_CONV
FROM DUAL
UNION ALL
SELECT 
    cuit                                    CUIT
   ,cuit_name                        RAZON
   ,ltrim(rtrim(TO_CHAR((imp_orig_pesos),'999999999990D00')))             SALDO_PESOS
   ,ltrim(rtrim(TO_CHAR((imp_orig_dolares),'999999999990D00')))           SALDO_DOLARES
   ,ltrim(rtrim(TO_CHAR((imp_orig_eur),'999999999990D00')))                 SALDO_EURO
   ,ltrim(rtrim(TO_CHAR((imp_orig_otro),'999999999990D00')))                SALDO_OTRO
   ,ltrim(rtrim(TO_CHAR((TRUNC(imp_pesos,2)),'999999999990D00')))   SALDO_CLI_PROV
   ,ltrim(rtrim(TO_CHAR((NVL(imp_conc_dolares,0)),'999999999990D00')))          SALDO_CONC_USD
   ,ltrim(rtrim(TO_CHAR((TRUNC(NVL(imp_conc_pesos,0),2)),'999999999990D00')))   SALDO_CONC_CONV
FROM    BOLINF.XX_AP_AR_CTACTE_CUIT
WHERE (imp_pesos<>0 OR NVL(imp_conc_pesos,0)<>0)
    UNION ALL
SELECT 
    cuit                                   CUIT
   ,cuit_name                         RAZON
   ,ltrim(rtrim(TO_CHAR((imp_orig_pesos),'999999999990D00')))             SALDO_PESOS
   ,ltrim(rtrim(TO_CHAR((imp_orig_dolares),'999999999990D00')))           SALDO_DOLARES
   ,ltrim(rtrim(TO_CHAR((imp_orig_eur),'999999999990D00')))                 SALDO_EURO
   ,ltrim(rtrim(TO_CHAR((imp_orig_otro),'999999999990D00')))                SALDO_OTRO
   ,ltrim(rtrim(TO_CHAR((TRUNC(imp_pesos,2)),'999999999990D00')))   SALDO_CLI_PROV
   ,ltrim(rtrim(TO_CHAR((NVL(imp_conc_dolares,0)),'999999999990D00')))          SALDO_CONC_USD
   ,ltrim(rtrim(TO_CHAR((TRUNC(NVL(imp_conc_pesos,0),2)),'999999999990D00')))   SALDO_CONC_CONV
FROM    BOLINF.XX_AP_AR_FID_CTACTE_CUIT
WHERE (imp_pesos<>0 OR NVL(imp_conc_pesos,0)<>0)
