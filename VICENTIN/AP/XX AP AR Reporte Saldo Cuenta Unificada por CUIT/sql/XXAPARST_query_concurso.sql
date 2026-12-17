-- XXAPARST (XX AP AR Reporte Saldo Cuenta Unificada por CUIT)
-- Query nueva: +2 columnas numericas al final (imp_conc_dolares, imp_conc_pesos)
-- y WHERE para no perder los CUIT que solo tienen saldo de concurso.
-- Las columnas existentes quedan con el mismo nombre/tipo (los CS_ siguen validos).
SELECT 
   cuit as codigo
   ,cuit_name 
   ,imp_orig_pesos 
   ,imp_orig_dolares 
   ,TRUNC(imp_pesos,2) as imp_pesos 
   ,NVL(imp_conc_dolares,0) as imp_conc_dolares 
   ,TRUNC(NVL(imp_conc_pesos,0),2) as imp_conc_pesos 
FROM    BOLINF.XX_AP_AR_CTACTE_CUIT
WHERE (imp_pesos<>0 OR NVL(imp_conc_pesos,0)<>0)
    UNION ALL
SELECT 
   cuit as codigo
  ,cuit_name 
  ,imp_orig_pesos 
  ,imp_orig_dolares 
  ,TRUNC(imp_pesos,2) as imp_pesos 
  ,NVL(imp_conc_dolares,0) as imp_conc_dolares 
  ,TRUNC(NVL(imp_conc_pesos,0),2) as imp_conc_pesos 
FROM    BOLINF.XX_AP_AR_FID_CTACTE_CUIT
WHERE (imp_pesos<>0 OR NVL(imp_conc_pesos,0)<>0)
