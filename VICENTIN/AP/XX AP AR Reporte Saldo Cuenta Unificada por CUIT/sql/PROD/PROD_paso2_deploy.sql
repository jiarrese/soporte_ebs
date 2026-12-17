-- =====================================================================
-- PROD_paso2_deploy.sql - correr en PRODUCCION (despues del OK del PROD_paso1)
-- 1) Backup fuente package  -> BOLINF.BKP_XX_AP_AR_CTA_UNIF_PROD
-- 2) ALTER GTT (si da ORA-14450 hay un reporte corriendo: esperar y reintentar)
--      XX_AP_AR_AUX              + CONCURSO
--      XX_AP_AR_CTACTE_CUIT      + IMP_CONC_DOLARES, IMP_CONC_PESOS
--      XX_AP_AR_FID_CTACTE_CUIT  + IMP_CONC_DOLARES, IMP_CONC_PESOS
-- 3) Body final BOLINF.XX_AP_AR_IMP_CTA_UNIF_PK (= TEST, version v2)
-- 4) Validacion
-- Rollback: PROD_paso9_rollback.sql
-- Salida: salidas\PROD_paso2_deploy.txt
-- =====================================================================
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET PAGESIZE 50000
SET LINESIZE 400
WHENEVER SQLERROR CONTINUE
SPOOL "D:\soporte_ebs\VICENTIN\AP\XX AP AR Reporte Saldo Cuenta Unificada por CUIT\salidas\PROD_paso2_deploy.txt"

PROMPT >>> 0. Base
SELECT name db_name FROM v$database;

PROMPT >>> 1. Backup fuente package
CREATE TABLE bolinf.bkp_xx_ap_ar_cta_unif_prod AS
SELECT * FROM dba_source WHERE owner = 'BOLINF' AND name = 'XX_AP_AR_IMP_CTA_UNIF_PK';
SELECT type, COUNT(*) lineas_backup FROM bolinf.bkp_xx_ap_ar_cta_unif_prod GROUP BY type;

PROMPT >>> 2. ALTER tablas temporarias
ALTER TABLE bolinf.xx_ap_ar_aux             ADD (concurso VARCHAR2(1));
ALTER TABLE bolinf.xx_ap_ar_ctacte_cuit     ADD (imp_conc_dolares NUMBER, imp_conc_pesos NUMBER);
ALTER TABLE bolinf.xx_ap_ar_fid_ctacte_cuit ADD (imp_conc_dolares NUMBER, imp_conc_pesos NUMBER);
SELECT table_name, column_id, column_name, data_type FROM dba_tab_columns
 WHERE owner = 'BOLINF'
   AND table_name IN ('XX_AP_AR_AUX','XX_AP_AR_CTACTE_CUIT','XX_AP_AR_FID_CTACTE_CUIT')
   AND column_name IN ('CONCURSO','IMP_CONC_DOLARES','IMP_CONC_PESOS')
 ORDER BY 1,2;

PROMPT >>> 3. Body BOLINF.XX_AP_AR_IMP_CTA_UNIF_PK
ALTER SESSION SET CURRENT_SCHEMA = BOLINF;
CREATE OR REPLACE PACKAGE BODY xx_ap_ar_imp_cta_unif_pk AS

-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
FUNCTION calcular_imp_orig_pesos (p_currency_code IN  VARCHAR2, p_currency_code_aplic IN  VARCHAR2, p_exchange_rate IN NUMBER, p_exchange_rate_aplic IN NUMBER, p_amount IN NUMBER) return NUMBER
-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
IS
l_importe number;
BEGIN
    l_importe:=0;
    IF Nvl(p_currency_code_aplic,Nvl(p_currency_code,'PES'))<>'PES' AND  Nvl(p_currency_code_aplic,Nvl(p_currency_code,'PES'))<>'P$U' THEN
        l_importe := 0;
    ELSE
      IF Nvl(p_currency_code,'PES')<>'PES' AND  Nvl(p_currency_code,'PES')<>'P$U' THEN
        l_importe := NVL(p_amount,0) * Nvl(p_exchange_rate_aplic,Nvl(p_exchange_rate,1));
      ELSE
        l_importe := NVL(p_amount,0);
      END IF;
    END IF;
 	return l_importe;
END calcular_imp_orig_pesos;


-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
FUNCTION calcular_imp_orig_pesos2 (p_currency_code IN  VARCHAR2, p_currency_code_aplic IN  VARCHAR2, p_exchange_rate IN NUMBER, p_exchange_rate_aplic IN NUMBER, p_amount IN NUMBER, p_type_d IN VARCHAR2) RETURN NUMBER
-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
IS
l_importe number;
BEGIN
    l_importe:=0;
    IF Nvl(p_type_d,'x')='DIF_CBIO_NO_VA' THEN     -- 2022/08/209 Fit0
      return l_importe;
    END IF;

    IF Nvl(p_currency_code_aplic,Nvl(p_currency_code,'PES'))<>'PES' AND  Nvl(p_currency_code_aplic,Nvl(p_currency_code,'PES'))<>'P$U' THEN
        l_importe := 0;
    ELSE
      IF Nvl(p_currency_code,'PES')<>'PES' AND  Nvl(p_currency_code,'PES')<>'P$U' THEN
        l_importe := NVL(p_amount,0) * Nvl(p_exchange_rate_aplic,Nvl(p_exchange_rate,1));
      ELSE
        l_importe := NVL(p_amount,0);
      END IF;
    END IF;
 	return l_importe;
END calcular_imp_orig_pesos2;



---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
FUNCTION calcular_imp_orig_dolares (p_currency_code IN  VARCHAR2, p_currency_code_aplic IN  VARCHAR2, p_exchange_rate IN NUMBER, p_exchange_rate_aplic IN NUMBER, p_amount IN NUMBER) return NUMBER
---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
IS
l_importe number;
BEGIN
    l_importe:=0;
    IF Nvl(p_currency_code_aplic,Nvl(p_currency_code,'PES'))<>'PES' AND  Nvl(p_currency_code_aplic,Nvl(p_currency_code,'PES'))<>'P$U' THEN
      l_importe := NVL(p_amount,0)/NVL(p_exchange_rate_aplic,1) ;
    ELSE
      l_importe := 0;
    END IF;
 	return l_importe;
END calcular_imp_orig_dolares;

---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
FUNCTION calcular_imp_orig_dol_uni_cuit (p_currency_code IN  VARCHAR2, p_currency_code_aplic IN  VARCHAR2, p_exchange_rate IN NUMBER, p_exchange_rate_aplic IN NUMBER, p_amount IN NUMBER) RETURN NUMBER  -- 18/02/2020
---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
IS
l_importe number;
BEGIN
    l_importe:=0;
    IF Nvl(p_currency_code_aplic,Nvl(p_currency_code,'PES'))<>'PES' AND  Nvl(p_currency_code_aplic,Nvl(p_currency_code,'PES'))<>'P$U'
       AND Nvl(p_currency_code_aplic,Nvl(p_currency_code,'PES'))='USD' THEN
      l_importe := NVL(p_amount,0)/NVL(p_exchange_rate_aplic,1) ;
    ELSE
      l_importe := 0;
    END IF;
 	return l_importe;
END calcular_imp_orig_dol_uni_cuit;

---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
FUNCTION calcular_imp_orig_eur_uni_cuit (p_currency_code IN  VARCHAR2, p_currency_code_aplic IN  VARCHAR2, p_exchange_rate IN NUMBER, p_exchange_rate_aplic IN NUMBER, p_amount IN NUMBER) RETURN NUMBER  -- 18/02/2020
---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
IS
l_importe number;
BEGIN
    l_importe:=0;
    IF Nvl(p_currency_code_aplic,Nvl(p_currency_code,'PES'))<>'PES' AND  Nvl(p_currency_code_aplic,Nvl(p_currency_code,'PES'))<>'P$U'
       AND Nvl(p_currency_code_aplic,Nvl(p_currency_code,'PES'))='EUR' THEN
      l_importe := NVL(p_amount,0)/NVL(p_exchange_rate_aplic,1) ;
    ELSE
      l_importe := 0;
    END IF;
 	return l_importe;
END calcular_imp_orig_eur_uni_cuit;

---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
FUNCTION calcular_imp_orig_otr_uni_cuit (p_currency_code IN  VARCHAR2, p_currency_code_aplic IN  VARCHAR2, p_exchange_rate IN NUMBER, p_exchange_rate_aplic IN NUMBER, p_amount IN NUMBER) RETURN NUMBER  -- 18/02/2020
---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
IS
l_importe number;
BEGIN
    l_importe:=0;
    IF Nvl(p_currency_code_aplic,Nvl(p_currency_code,'PES'))<>'PES' AND  Nvl(p_currency_code_aplic,Nvl(p_currency_code,'PES'))<>'P$U'
       AND Nvl(p_currency_code_aplic,Nvl(p_currency_code,'PES'))<>'USD' AND Nvl(p_currency_code_aplic,Nvl(p_currency_code,'PES'))<>'EUR' THEN
      l_importe := NVL(p_amount,0)/NVL(p_exchange_rate_aplic,1) ;
    ELSE
      l_importe := 0;
    END IF;
 	return l_importe;
END calcular_imp_orig_otr_uni_cuit;


-- SI ES ACCIONISTA (cuit_type = ACCIONISTA) Y LA MONEDA DEL MOVIMIENTO ES PES ==> APLICAR LA CONVERSION QUE ESTA EN LA CUENTA CORRIENTE UNIFICADA para que todos los movimientos de ACCIONISTA se reflejen en USD
---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
FUNCTION calcular_imp_orig_dolares_ACCI (p_currency_code IN  VARCHAR2, p_currency_code_aplic IN  VARCHAR2, p_exchange_rate IN NUMBER, p_exchange_rate_aplic IN NUMBER, p_amount IN NUMBER, p_cuit_type IN VARCHAR2, p_trx_date IN DATE) return NUMBER
---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
IS
  l_importe number;
  l_tipo_cambio number;
BEGIN
  l_importe:=0;
  IF Nvl(p_cuit_type,'x')<>'ACCIONISTA' AND Nvl(p_cuit_type,'x')<>'ACCIONISTAS' THEN
    IF Nvl(p_currency_code_aplic,Nvl(p_currency_code,'PES'))<>'PES' AND  Nvl(p_currency_code_aplic,Nvl(p_currency_code,'PES'))<>'P$U' THEN
      l_importe := NVL(p_amount,0)/NVL(p_exchange_rate_aplic,1);
    ELSE
      l_importe := 0;
    END IF;
 	  return l_importe;

  ELSE
    IF p_currency_code = 'PES' THEN
      BEGIN
       SELECT conversion_rate
         INTO l_tipo_cambio
         FROM gl_daily_rates_v gdr
        WHERE from_currency   = p_currency_code
          AND to_currency     = 'USD'
          AND conversion_date = p_trx_date
          AND conversion_type = '1000';
      EXCEPTION
         WHEN others THEN
              BEGIN
                 SELECT conversion_rate
                   INTO l_tipo_cambio
                   FROM gl_daily_rates_v gdr
                  WHERE gdr.from_currency   = p_currency_code
                    AND gdr.to_currency     = 'USD'
                    AND gdr.conversion_type = '1000'
                    AND gdr.conversion_date =
                      ( SELECT max(gdr1.conversion_date)
                          FROM gl_daily_rates_v gdr1
                         WHERE gdr1.from_currency   = gdr.from_currency
                           AND gdr1.conversion_type = gdr.conversion_type
                           AND gdr1.conversion_date < p_trx_date ) ;
              EXCEPTION
                   WHEN others THEN
                        l_tipo_cambio:=0;
              END;
      END;
      l_importe := NVL(p_amount,0)*NVL(l_tipo_cambio,1);
   	  return l_importe;
    ELSE
      RETURN(p_amount);

    END IF;
  END IF;
END calcular_imp_orig_dolares_ACCI;


-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
FUNCTION calcular_imp_pesos (p_currency_code IN  VARCHAR2, p_currency_code_aplic IN  VARCHAR2, p_exchange_rate IN NUMBER, p_exchange_rate_aplic IN NUMBER, p_amount IN NUMBER) return NUMBER
-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
IS
l_importe number;
l_aux_exchange_rate_aplic NUMBER;
BEGIN
--    IF Nvl(p_exchange_rate_aplic,1) = 1 THEN
-- este mamarracho es porque hay un comprobante mal cargado y no hay otra forma de cerrar el balance

    IF Nvl(p_exchange_rate_aplic,1) = 1  AND  NOT(Nvl(p_exchange_rate,1)=3.042 AND Nvl(p_exchange_rate_aplic,1)=1 AND Nvl(p_amount,0)=(-588)) THEN
      l_aux_exchange_rate_aplic := NULL;
    ELSE
      l_aux_exchange_rate_aplic := p_exchange_rate_aplic;
    END IF;

    l_importe:=0;
    IF Nvl(p_currency_code,'PES')='PES' OR Nvl(p_currency_code,'PES')='P$U' THEN
      l_importe := NVL(p_amount,0);
    ELSE
      l_importe := NVL(p_amount,0) * Nvl(l_aux_exchange_rate_aplic,Nvl(p_exchange_rate,1));
/*
      IF Nvl(p_currency_code,'A') = Nvl(p_currency_code_aplic,'B') THEN
        l_importe := NVL(p_amount,0) * Nvl(p_exchange_rate,1);
      ELSE
        l_importe := NVL(p_amount,0) * Nvl(l_aux_exchange_rate_aplic,Nvl(p_exchange_rate,1));
      END IF;
*/
    END IF;
 	  return l_importe;
END calcular_imp_pesos;


-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
FUNCTION calcular_imp_pesos_pais (p_currency_code IN  VARCHAR2, p_currency_code_aplic IN  VARCHAR2, p_exchange_rate IN NUMBER, p_exchange_rate_aplic IN NUMBER, p_amount IN NUMBER, p_pais IN VARCHAR2) RETURN NUMBER
-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
IS
l_importe number;
l_aux_exchange_rate_aplic NUMBER;
BEGIN
    IF Nvl(p_exchange_rate_aplic,1) = 1  AND  NOT(Nvl(p_exchange_rate,1)=3.042 AND Nvl(p_exchange_rate_aplic,1)=1 AND Nvl(p_amount,0)=(-588)) THEN
      l_aux_exchange_rate_aplic := NULL;
    ELSE
      l_aux_exchange_rate_aplic := p_exchange_rate_aplic;
    END IF;

    l_importe:=0;
    IF p_pais='AR' OR p_pais IS NULL THEN
      IF Nvl(p_currency_code,'PES')='PES' OR Nvl(p_currency_code,'PES')='P$U' THEN
        l_importe := NVL(p_amount,0);
      ELSE
        l_importe := NVL(p_amount,0) * Nvl(l_aux_exchange_rate_aplic,Nvl(p_exchange_rate,1));
      END IF;
    ELSE
      IF NOT(Nvl(p_currency_code,'PES')='PES' OR Nvl(p_currency_code,'PES')='P$U') THEN
        l_importe := NVL(p_amount,0);
      ELSE
        --l_importe := NVL(p_amount,0) * (1/Nvl(l_aux_exchange_rate_aplic,Nvl(p_exchange_rate,1)));
        l_importe := NVL(p_amount,0) * Nvl(l_aux_exchange_rate_aplic,Nvl(p_exchange_rate,1));
      END IF;

    END IF;
 	  return l_importe;
END calcular_imp_pesos_pais;



-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
FUNCTION calcular_exch_rate_imp_pesos (p_currency_code IN  VARCHAR2, p_currency_code_aplic IN  VARCHAR2, p_exchange_rate IN NUMBER, p_exchange_rate_aplic IN NUMBER, p_amount IN NUMBER) return NUMBER
-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
IS
l_importe number;
l_aux_exchange_rate_aplic NUMBER;
BEGIN
--    IF Nvl(p_exchange_rate_aplic,1) = 1 THEN
-- este mamarracho es porque hay un comprobante mal cargado y no hay otra forma de cerrar el balance
    IF Nvl(p_exchange_rate_aplic,1) = 1  AND  NOT(Nvl(p_exchange_rate,1)=3.042 AND Nvl(p_exchange_rate_aplic,1)=1 AND Nvl(p_amount,0)=(-588)) THEN
      l_aux_exchange_rate_aplic := NULL;
    ELSE
      l_aux_exchange_rate_aplic := p_exchange_rate_aplic;
    END IF;

    l_importe:=0;
    IF Nvl(p_currency_code,'PES')='PES' OR Nvl(p_currency_code,'PES')='P$U' THEN
      l_importe := 1;
    ELSE
      l_importe := Nvl(l_aux_exchange_rate_aplic,Nvl(p_exchange_rate,1));
/*
      IF Nvl(p_currency_code,'A') = Nvl(p_currency_code_aplic,'B') THEN
        l_importe := Nvl(p_exchange_rate,1);
      ELSE
        l_importe := Nvl(p_exchange_rate_aplic,Nvl(p_exchange_rate,1));
      END IF;
*/
    END IF;
 	  return l_importe;
END calcular_exch_rate_imp_pesos;

-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
FUNCTION cargar_tabla_temp (p_fecha_hasta IN VARCHAR2, p_site_desde IN VARCHAR2, p_site_hasta IN VARCHAR2, p_org_id IN VARCHAR2) RETURN BOOLEAN
-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
IS
l_date_date DATE;               -- 19/08/2015 ELIMINAR EL TRUNC
l_cuit_mal_anulado VARCHAR2(20);
l_importe NUMBER;
l_saldo NUMBER;

CURSOR xx_cursor(p_fecha_hasta VARCHAR2, p_site_desde VARCHAR2, p_site_hasta VARCHAR2, p_org_id VARCHAR2)
IS
  -- Comprobantes de clientes-proveedores en general
  SELECT
         Nvl(doc.cuit,' ') AS cuit
        ,doc.SITE_PAGO_CORREDOR                                    AS site
        ,NULL                                                      AS fideicomiso_name
        ,Nvl(doc.currency_code_aplic,nvl(doc.currency_code,'PES')) AS currency_cod
        ,Max(doc.trx_date)                                         AS ult_mov              -- 06/04/2016
        -- Importe correspondiente a las diferentes monedas
        ,Sum(Decode(
	              Nvl(doc.currency_code_aplic,Nvl(doc.currency_code,'PES')),'PES', Decode(Nvl(doc.currency_code_aplic,'PES'),'PES', Nvl(doc.amount,0)*Nvl(doc.exchange_rate_aplic,Nvl(doc.exchange_rate,1))
                                                                                                                          ,'P$U', Nvl(doc.amount,0)*Nvl(doc.exchange_rate_aplic,Nvl(doc.exchange_rate,1))
																						                                                                              , 0)
	                                                                       ,'P$U', Decode(Nvl(doc.currency_code_aplic,'PES'),'PES', Nvl(doc.amount,0)*Nvl(doc.exchange_rate_aplic,Nvl(doc.exchange_rate,1))
                                                                                                                          ,'P$U', Nvl(doc.amount,0)*Nvl(doc.exchange_rate_aplic,Nvl(doc.exchange_rate,1))
																						                                                                              , 0)
                                                                         , Nvl(doc.amount,0)/Nvl(doc.exchange_rate_aplic,1))) AS importe
        -- Importe correspondiente al saldo del la cuenta (siempre convertido a $)
        --,sum(decode(Nvl(doc.currency_code,'PES'), 'PES', NVL(doc.amount,0), 'P$U', NVL(doc.amount,0), NVL(doc.amount,0) * Nvl(doc.exchange_rate_aplic,Nvl(doc.exchange_rate,1)))) as saldo
        ,Sum(decode(Nvl(doc.currency_code,'PES'), 'PES', NVL(doc.amount,0)
		                                     , 'P$U', NVL(doc.amount,0)
											 ,  NVL(doc.amount,0) * DECODE(Nvl(doc.exchange_rate_aplic,1)
											                                 , 1, Nvl(doc.exchange_rate,1)
 																                          , doc.exchange_rate_aplic))) as saldo
  FROM  xx_ap_ar_cta_cte_unif_v doc
  WHERE    Nvl(doc.documento_interno,' ')    <> 'Y'
        --(Nvl(doc.documento_interno,' ')<> 'Y'   OR  (doc.trx_id=3697983 and doc.site_id=1822660))  -- VIC - Toma el comprobante interno del 28/11/2019 a AGROINSUMOS ANATUYA S.R.L. un arreglo de Mario G.
        AND NOT (doc.trx_id=3688430 and doc.site_id=799868)                                            -- VIC - Saca el comprobante de pago del 13/11/2019 a TECNOMYL S.A. un arreglo de Mario G.
        --AND Trunc(doc.trx_date)           <= P_FECHA_HASTA          -- 19/08/2015 ELIMINAR EL TRUNC
        AND doc.trx_date                  <  P_FECHA_HASTA            -- 19/08/2015 ELIMINAR EL TRUNC
        AND doc.SITE_PAGO_CORREDOR        >= Nvl(P_SITE_DESDE,0)
        AND doc.SITE_PAGO_CORREDOR        <= Nvl(P_SITE_HASTA,0)
        AND doc.org_id                    =  P_ORG_ID
        AND bolinf.xx_ap_ar_site_pk.es_fideicomiso(doc.cuit_id) <> 'S'   -- esto saca los comprobantes que son por fideicomiso
  GROUP BY
           Nvl(doc.cuit,' ')
          ,doc.SITE_PAGO_CORREDOR
          ,nvl(doc.currency_code_aplic,nvl(doc.currency_code,'PES'))
UNION ALL
  -- Comprobantes de fideicomisos
  SELECT  Nvl(doc.cuit,' ') AS cuit
         ,doc.cuit                                                  AS site
         ,doc.cuit_name                                             AS fideicomiso_name
         ,nvl(doc.currency_code_aplic,nvl(doc.currency_code,'PES')) AS currency_cod
         ,Max(doc.trx_date)                                         AS ult_mov                      -- 06/04/2016
         --,SUM(DECODE( NVL(doc.currency_code_aplic,NVL(doc.currency_code,'PES')),'PES',NVL(doc.amount,0),  NVL(doc.currency_code_aplic,'PES'),'PES',NVL(doc.amount,0)*Nvl(doc.exchange_rate_aplic,Nvl(doc.exchange_rate,1)),  NVL(doc.currency_code_aplic,NVL(doc.currency_code,'P$U')),'P$U',NVL(doc.amount,0),    NVL(doc.currency_code_aplic,'P$U'),'P$U',NVL(doc.amount,0)*Nvl(doc.exchange_rate_aplic,Nvl(doc.exchange_rate,1))  ,  (NVL(doc.amount,0)/NVL(doc.exchange_rate_aplic,1))))     AS importe
         ,Sum(Decode(
	              Nvl(doc.currency_code_aplic,Nvl(doc.currency_code,'PES')),'PES', Decode(Nvl(doc.currency_code_aplic,'PES'),'PES', Nvl(doc.amount,0)*Nvl(doc.exchange_rate_aplic,Nvl(doc.exchange_rate,1))
                                                                                                                          ,'P$U', Nvl(doc.amount,0)*Nvl(doc.exchange_rate_aplic,Nvl(doc.exchange_rate,1))
																						                                                                              , 0)
	                                                                       ,'P$U', Decode(Nvl(doc.currency_code_aplic,'PES'),'PES', Nvl(doc.amount,0)*Nvl(doc.exchange_rate_aplic,Nvl(doc.exchange_rate,1))
                                                                                                                          ,'P$U', Nvl(doc.amount,0)*Nvl(doc.exchange_rate_aplic,Nvl(doc.exchange_rate,1))
																						                                                                              , 0)
                                                                         , Nvl(doc.amount,0)/Nvl(doc.exchange_rate_aplic,1))) AS importe
         ,Sum(Nvl(doc.amount,0) * Nvl(doc.exchange_rate,1))         AS saldo
  FROM xx_ap_ar_cta_cte_unif_v doc
  WHERE Nvl(doc.documento_interno,' ') <> 'Y'
          --AND Trunc(doc.trx_date)       <= P_FECHA_HASTA                      -- 19/08/2015 ELIMINAR EL TRUNC
          AND doc.trx_date                < P_FECHA_HASTA                       -- 19/08/2015 ELIMINAR EL TRUNC
          AND doc.org_id                 = P_ORG_ID
          AND bolinf.xx_ap_ar_site_pk.es_fideicomiso(doc.cuit_id) = 'S'
  GROUP BY Nvl(doc.cuit,' ')
          ,doc.cuit
          ,doc.cuit_name
          ,Nvl(doc.currency_code_aplic,Nvl(doc.currency_code,'PES'));
BEGIN
  BEGIN

    l_date_date:= Nvl(To_Date(p_fecha_hasta), Trunc(SYSDATE))+1;                -- 19/08/2015 ELIMINAR EL TRUNC
    --FOR x IN xx_cursor(p_fecha_hasta, p_site_desde, p_site_hasta, p_org_id)   -- 19/08/2015 ELIMINAR EL TRUNC
    FOR x IN xx_cursor(l_date_date, p_site_desde, p_site_hasta, p_org_id)       -- 19/08/2015 ELIMINAR EL TRUNC
    LOOP
				BEGIN
          INSERT INTO BOLINF.XX_AP_AR_IMPORTE_POR_MONEDA
						( CUIT,
              SITE,
              FIDEICOMISO_NAME,
              CURRENCY_CODE,
              ULT_MOV,            -- 06/04/2016
              IMPORTE,
              SALDO)
					VALUES
						( x.cuit,
              x.site,
              x.fideicomiso_name,
              x.currency_cod,
              x.ult_mov,          -- 06/04/2016
              x.importe,
              x.saldo);
				EXCEPTION
     			WHEN OTHERS THEN
			 			RETURN(FALSE);
				END;
    END LOOP;

    -- VIC - Saca el comprobante de pago del 28/11/2019 a AGROINSUMOS ANATUYA S.R.L. un arreglo de Mario G.
/*
    IF p_org_id=83 AND l_date_date<=To_Date('20/11/2019','dd/mm/yyyy') AND p_site_desde<='22001913' AND p_site_hasta>='22001913' THEN
      BEGIN
        SELECT cuit, Nvl(importe,0), Nvl(saldo,0)
        INTO l_cuit_mal_anulado, l_importe, l_saldo
        FROM BOLINF.XX_AP_AR_IMPORTE_POR_MONEDA
        WHERE cuit='30707745327'
              AND site = '22001913'
              AND currency_code='PES';
      EXCEPTION
        WHEN No_Data_Found THEN
          INSERT INTO BOLINF.XX_AP_AR_IMPORTE_POR_MONEDA
						( CUIT,
              SITE,
              FIDEICOMISO_NAME,
              CURRENCY_CODE,
              ULT_MOV,            -- 06/04/2016
              IMPORTE,
              SALDO)
					VALUES
						( '30707745327',
              '22001913',
               NULL,
              'PES',
              To_Date('20/11/2019','dd/mm/yyyy'),
              -3558574.47,
              -3558574.47);
      END;

      IF l_cuit_mal_anulado='30707745327' THEN
        UPDATE BOLINF.XX_AP_AR_IMPORTE_POR_MONEDA
        SET IMPORTE=l_importe-3558574.47,
            SALDO=l_saldo-3558574.47
        WHERE cuit='30707745327'
              AND site = '22001913'
              AND currency_code='PES';
      END IF;
    END IF;
*/

    RETURN(TRUE);
  EXCEPTION
   WHEN others THEN
      RETURN(FALSE);
  END;
END;

-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
FUNCTION cargar_tabla_temp_pais (p_fecha_hasta IN VARCHAR2, p_site_desde IN VARCHAR2, p_site_hasta IN VARCHAR2, p_org_id IN VARCHAR2, p_pais IN VARCHAR2) RETURN BOOLEAN
-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
IS
l_date_date DATE;               -- 19/08/2015 ELIMINAR EL TRUNC
l_cuit_mal_anulado VARCHAR2(20);
l_importe NUMBER;
l_saldo NUMBER;

CURSOR xx_cursor(p_fecha_hasta VARCHAR2, p_site_desde VARCHAR2, p_site_hasta VARCHAR2, p_org_id VARCHAR2)
IS
  -- Comprobantes de clientes-proveedores en general
  SELECT
         Nvl(doc.cuit,' ') AS cuit
        ,doc.SITE_PAGO_CORREDOR                                    AS site
        ,NULL                                                      AS fideicomiso_name
        ,Nvl(doc.currency_code_aplic,nvl(doc.currency_code,'PES')) AS currency_cod
        ,Max(doc.trx_date)                                         AS ult_mov              -- 06/04/2016
        -- Importe correspondiente a las diferentes monedas
        ,Sum(Decode(
	              Nvl(doc.currency_code_aplic,Nvl(doc.currency_code,'PES')),'PES', Decode(Nvl(doc.currency_code_aplic,'PES'),'PES', Nvl(doc.amount,0)*Nvl(doc.exchange_rate_aplic,Nvl(doc.exchange_rate,1))
                                                                                                                          ,'P$U', Nvl(doc.amount,0)*Nvl(doc.exchange_rate_aplic,Nvl(doc.exchange_rate,1))
																						                                                                              , 0)
	                                                                       ,'P$U', Decode(Nvl(doc.currency_code_aplic,'PES'),'PES', Nvl(doc.amount,0)*Nvl(doc.exchange_rate_aplic,Nvl(doc.exchange_rate,1))
                                                                                                                          ,'P$U', Nvl(doc.amount,0)*Nvl(doc.exchange_rate_aplic,Nvl(doc.exchange_rate,1))
																						                                                                              , 0)
                                                                         , Nvl(doc.amount,0)/Nvl(doc.exchange_rate_aplic,1))) AS importe
        -- Importe correspondiente al saldo del la cuenta (siempre convertido a $)
        ,Sum(decode(Nvl(doc.currency_code,'PES'), 'PES', NVL(doc.amount,0)
		                                     , 'P$U', NVL(doc.amount,0)
											 ,  NVL(doc.amount,0) * DECODE(Nvl(doc.exchange_rate_aplic,1)
											                                 , 1, Nvl(doc.exchange_rate,1)
 																                          , doc.exchange_rate_aplic))) as saldo
  FROM  xx_ap_ar_cta_cte_unif_v doc
  WHERE    Nvl(doc.documento_interno,' ')    <> 'Y'
        AND NOT (doc.trx_id=3688430 and doc.site_id=799868)                                            -- VIC - Saca el comprobante de pago del 13/11/2019 a TECNOMYL S.A. un arreglo de Mario G.
        AND doc.trx_date                  <  P_FECHA_HASTA            -- 19/08/2015 ELIMINAR EL TRUNC
        AND doc.SITE_PAGO_CORREDOR        >= Nvl(P_SITE_DESDE,0)
        AND doc.SITE_PAGO_CORREDOR        <= Nvl(P_SITE_HASTA,0)
        AND doc.org_id                    =  P_ORG_ID
        AND bolinf.xx_ap_ar_site_pk.es_fideicomiso(doc.cuit_id) <> 'S'   -- esto saca los comprobantes que son por fideicomiso
  GROUP BY
           Nvl(doc.cuit,' ')
          ,doc.SITE_PAGO_CORREDOR
          ,nvl(doc.currency_code_aplic,nvl(doc.currency_code,'PES'))
UNION ALL
  -- Comprobantes de fideicomisos
  SELECT  Nvl(doc.cuit,' ') AS cuit
         ,doc.cuit                                                  AS site
         ,doc.cuit_name                                             AS fideicomiso_name
         ,nvl(doc.currency_code_aplic,nvl(doc.currency_code,'PES')) AS currency_cod
         ,Max(doc.trx_date)                                         AS ult_mov                      -- 06/04/2016
         ,Sum(Decode(
	              Nvl(doc.currency_code_aplic,Nvl(doc.currency_code,'PES')),'PES', Decode(Nvl(doc.currency_code_aplic,'PES'),'PES', Nvl(doc.amount,0)*Nvl(doc.exchange_rate_aplic,Nvl(doc.exchange_rate,1))
                                                                                                                          ,'P$U', Nvl(doc.amount,0)*Nvl(doc.exchange_rate_aplic,Nvl(doc.exchange_rate,1))
																						                                                                              , 0)
	                                                                       ,'P$U', Decode(Nvl(doc.currency_code_aplic,'PES'),'PES', Nvl(doc.amount,0)*Nvl(doc.exchange_rate_aplic,Nvl(doc.exchange_rate,1))
                                                                                                                          ,'P$U', Nvl(doc.amount,0)*Nvl(doc.exchange_rate_aplic,Nvl(doc.exchange_rate,1))
																						                                                                              , 0)
                                                                         , Nvl(doc.amount,0)/Nvl(doc.exchange_rate_aplic,1))) AS importe
         ,Sum(Nvl(doc.amount,0) * Nvl(doc.exchange_rate,1))         AS saldo
  FROM xx_ap_ar_cta_cte_unif_v doc
  WHERE Nvl(doc.documento_interno,' ') <> 'Y'
          AND doc.trx_date                < P_FECHA_HASTA                       -- 19/08/2015 ELIMINAR EL TRUNC
          AND doc.org_id                 = P_ORG_ID
          AND bolinf.xx_ap_ar_site_pk.es_fideicomiso(doc.cuit_id) = 'S'
  GROUP BY Nvl(doc.cuit,' ')
          ,doc.cuit
          ,doc.cuit_name
          ,Nvl(doc.currency_code_aplic,Nvl(doc.currency_code,'PES'));


CURSOR xx_cursor_no_ar(p_fecha_hasta VARCHAR2, p_site_desde VARCHAR2, p_site_hasta VARCHAR2, p_org_id VARCHAR2)
IS
  -- Comprobantes de clientes-proveedores en general
  SELECT
         Nvl(doc.cuit,' ') AS cuit
        ,doc.SITE_PAGO_CORREDOR                                    AS site
        ,NULL                                                      AS fideicomiso_name
        ,Nvl(doc.currency_code_aplic,nvl(doc.currency_code,'PES')) AS currency_cod
        ,Max(doc.trx_date)                                         AS ult_mov              -- 06/04/2016
        -- Importe correspondiente a las diferentes monedas
        --,Sum(Decode(
	              --Nvl(doc.currency_code_aplic,Nvl(doc.currency_code,'PES')),'PES', Decode(Nvl(doc.currency_code_aplic,'PES'),'PES', Nvl(doc.amount,0)*Nvl(doc.exchange_rate_aplic,Nvl(doc.exchange_rate,1))
                --                                                                                                          ,'P$U', Nvl(doc.amount,0)*Nvl(doc.exchange_rate_aplic,Nvl(doc.exchange_rate,1))
								--														                                                                              , 0)
	              --                                                         ,'P$U', Decode(Nvl(doc.currency_code_aplic,'PES'),'PES', Nvl(doc.amount,0)*Nvl(doc.exchange_rate_aplic,Nvl(doc.exchange_rate,1))
                --                                                                                                          ,'P$U', Nvl(doc.amount,0)*Nvl(doc.exchange_rate_aplic,Nvl(doc.exchange_rate,1))
								--														                                                                              , 0)
                --                                                         , Nvl(doc.amount,0)/Nvl(doc.exchange_rate_aplic,1))) AS importe
        ,Sum(Decode(
	              Nvl(doc.currency_code_aplic,Nvl(doc.currency_code,'PES')),'PES', Nvl(doc.amount,0)
	                                                                       ,'P$U', Nvl(doc.amount,0)
                                                                         --,'UYU', Nvl(doc.amount,0)
                                                                         , Nvl(doc.amount,0)/Nvl(doc.exchange_rate_aplic,1))) AS importe        -- Importe correspondiente al saldo del la cuenta (siempre convertido a $)
        --,Sum(decode(Nvl(doc.currency_code,'PES'), 'PES', NVL(doc.amount,0)
		    --                                        , 'P$U', NVL(doc.amount,0)
				--							                                 , NVL(doc.amount,0) * DECODE(Nvl(doc.exchange_rate_aplic,1), 1, Nvl(doc.exchange_rate,1), doc.exchange_rate_aplic))) as saldo
        ,Sum(decode(Nvl(doc.currency_code,'PES'), 'PES', NVL(doc.amount,0) * DECODE(Nvl(doc.exchange_rate_aplic,1), 1, Nvl(doc.exchange_rate,1), doc.exchange_rate_aplic)
		                                            , 'P$U', NVL(doc.amount,0) * DECODE(Nvl(doc.exchange_rate_aplic,1), 1, Nvl(doc.exchange_rate,1), doc.exchange_rate_aplic)
                                                , 'UYU', NVL(doc.amount,0) * DECODE(Nvl(doc.exchange_rate_aplic,1), 1, Nvl(doc.exchange_rate,1), doc.exchange_rate_aplic)    -- + Fit0 2021/10/25
                                                , 'EUR', NVL(doc.amount,0) * DECODE(Nvl(doc.exchange_rate_aplic,1), 1, Nvl(doc.exchange_rate,1), doc.exchange_rate_aplic)    -- + Fit0 2021/10/25
											                                 , NVL(doc.amount,0) )) as saldo
  FROM  xx_ap_ar_cta_cte_unif_v doc
  WHERE    Nvl(doc.documento_interno,' ')    <> 'Y'
        AND NOT (doc.trx_id=3688430 and doc.site_id=799868)           -- VIC - Saca el comprobante de pago del 13/11/2019 a TECNOMYL S.A. un arreglo de Mario G.
        AND doc.trx_date                  <  P_FECHA_HASTA            -- 19/08/2015 ELIMINAR EL TRUNC
        AND doc.SITE_PAGO_CORREDOR        >= Nvl(P_SITE_DESDE,0)
        AND doc.SITE_PAGO_CORREDOR        <= Nvl(P_SITE_HASTA,0)
        AND doc.org_id                    =  P_ORG_ID
        AND bolinf.xx_ap_ar_site_pk.es_fideicomiso(doc.cuit_id) <> 'S'   -- esto saca los comprobantes que son por fideicomiso
  GROUP BY
           Nvl(doc.cuit,' ')
          ,doc.SITE_PAGO_CORREDOR
          ,nvl(doc.currency_code_aplic,nvl(doc.currency_code,'PES'))
UNION ALL
  -- Comprobantes de fideicomisos
  SELECT  Nvl(doc.cuit,' ') AS cuit
         ,doc.cuit                                                  AS site
         ,doc.cuit_name                                             AS fideicomiso_name
         ,nvl(doc.currency_code_aplic,nvl(doc.currency_code,'PES')) AS currency_cod
         ,Max(doc.trx_date)                                         AS ult_mov                      -- 06/04/2016
         ,Sum(Decode(
	              Nvl(doc.currency_code_aplic,Nvl(doc.currency_code,'PES')),'PES', Decode(Nvl(doc.currency_code_aplic,'PES'),'PES', Nvl(doc.amount,0)*Nvl(doc.exchange_rate_aplic,Nvl(doc.exchange_rate,1))
                                                                                                                          ,'P$U', Nvl(doc.amount,0)*Nvl(doc.exchange_rate_aplic,Nvl(doc.exchange_rate,1))
																						                                                                              , 0)
	                                                                       ,'P$U', Decode(Nvl(doc.currency_code_aplic,'PES'),'PES', Nvl(doc.amount,0)*Nvl(doc.exchange_rate_aplic,Nvl(doc.exchange_rate,1))
                                                                                                                          ,'P$U', Nvl(doc.amount,0)*Nvl(doc.exchange_rate_aplic,Nvl(doc.exchange_rate,1))
																						                                                                              , 0)
                                                                         , Nvl(doc.amount,0)/Nvl(doc.exchange_rate_aplic,1))) AS importe
         ,Sum(Nvl(doc.amount,0) * Nvl(doc.exchange_rate,1))         AS saldo
  FROM xx_ap_ar_cta_cte_unif_v doc
  WHERE Nvl(doc.documento_interno,' ') <> 'Y'
          AND doc.trx_date                < P_FECHA_HASTA                       -- 19/08/2015 ELIMINAR EL TRUNC
          AND doc.org_id                 = P_ORG_ID
          AND bolinf.xx_ap_ar_site_pk.es_fideicomiso(doc.cuit_id) = 'S'
  GROUP BY Nvl(doc.cuit,' ')
          ,doc.cuit
          ,doc.cuit_name
          ,Nvl(doc.currency_code_aplic,Nvl(doc.currency_code,'PES'));


BEGIN
  BEGIN

    l_date_date:= Nvl(To_Date(p_fecha_hasta), Trunc(SYSDATE))+1;

    IF p_pais='AR' OR p_pais IS NULL THEN
      FOR x IN xx_cursor(l_date_date, p_site_desde, p_site_hasta, p_org_id)
      LOOP
				BEGIN
          INSERT INTO BOLINF.XX_AP_AR_IMPORTE_POR_MONEDA
						( CUIT,
              SITE,
              FIDEICOMISO_NAME,
              CURRENCY_CODE,
              ULT_MOV,            -- 06/04/2016
              IMPORTE,
              SALDO)
					VALUES
						( x.cuit,
              x.site,
              x.fideicomiso_name,
              x.currency_cod,
              x.ult_mov,          -- 06/04/2016
              x.importe,
              x.saldo);
				EXCEPTION
     			WHEN OTHERS THEN
			 			RETURN(FALSE);
				END;
      END LOOP;

    ELSE
      FOR x IN xx_cursor_no_ar(l_date_date, p_site_desde, p_site_hasta, p_org_id)       -- 19/08/2015 ELIMINAR EL TRUNC
      LOOP
				BEGIN
          INSERT INTO BOLINF.XX_AP_AR_IMPORTE_POR_MONEDA
						( CUIT,
              SITE,
              FIDEICOMISO_NAME,
              CURRENCY_CODE,
              ULT_MOV,            -- 06/04/2016
              IMPORTE,
              SALDO)
					VALUES
						( x.cuit,
              x.site,
              x.fideicomiso_name,
              x.currency_cod,
              x.ult_mov,          -- 06/04/2016
              x.importe,
              x.saldo);
				EXCEPTION
     			WHEN OTHERS THEN
			 			RETURN(FALSE);
				END;
      END LOOP;
    END IF;

    RETURN(TRUE);
  EXCEPTION
   WHEN others THEN
      RETURN(FALSE);
  END;
END;

-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
FUNCTION aplicar_o_no_exch_rate (p_exchange_rate IN NUMBER, p_amount IN NUMBER, p_fecha_mov IN DATE) RETURN NUMBER
-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
IS
l_importe number;
BEGIN
    l_importe:=0;
    IF Trunc(p_fecha_mov) >= To_Date('2010/09/20','YYYY/MM/DD') THEN
        l_importe := Nvl(p_amount,0)*Nvl(p_exchange_rate,1);
    ELSE
        l_importe := Nvl(p_amount,0);
    END IF;
 	  return l_importe;
END aplicar_o_no_exch_rate;



-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
PROCEDURE cargar_t_ap_ar_aux (p_fecha_hasta IN VARCHAR2, p_org_id VARCHAR2 )
-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
IS CURSOR xx_cursor(p_fecha_hasta VARCHAR2, p_org_id VARCHAR2)
IS
  SELECT
    rc.orig_system_reference            CUIT,
	  rc.customer_id                      CUIT_ID,
  	rc.customer_name                    CUIT_NAME,
	  sum(amount_due_original )           AMOUNT,
  	c.batch_date                        TRX_DATE ,
	  c.currency_code                     CURRENCY_CODE,
  	c_dfv.xx_ar_moneda_aplic            CURRENCY_CODE_APLIC,
	  nvl(c.exchange_rate,1)              EXCHANGE_RATE,
  	c_dfv.xx_ar_tipo_cambio_aplic       EXCHANGE_RATE_APLIC,
	  aps.org_id                          ORG_ID,
    ' '                                 TYPE_D
      ,'N'                                CONCURSO   -- 28/10/2026 concurso
  FROM  fnd_lookup_values_vl  flv,
        XX_RA_CUSTOMERS rc,
	    ar_payment_schedules_all aps,
        ar_cash_Receipts_all rec,
	    ar_cash_receipt_history_all b,
	    ar_batches_all_dfv c_dfv,
	    ar_batches_all c,
	    ar_batch_sources_all d
  WHERE c_dfv.row_id = c.rowid
      AND flv.lookup_type = 'CUSTOMER CLASS'
      AND CLASS LIKE 'PMT'
      AND rec.cash_Receipt_id not in
	  	 (SELECT hist.cash_Receipt_id FROM ar_cash_receipt_history_all hist
		  	WHERE  HIST.CASH_rECEIPT_ID = REC.CASH_RECEIPT_ID AND
			         HIST.STATUS = 'REVERSED' AND
			         CURRENT_RECORD_FLAG = 'Y')
      AND flv.lookup_code = rc.customer_class_code
      AND rc.customer_id = aps.customer_id
      AND b.first_posted_record_flag = 'Y'
      AND rec.cash_receipt_id = aps.cash_receipt_id
      AND d.BATCH_SOURCE_ID = c.BATCH_SOURCE_ID
      AND b.cash_receipt_id = aps.cash_receipt_id
      AND b.batch_id  = c.batch_id
      AND c.TYPE like 'MANUAL%'
	    AND aps.org_id = P_ORG_ID
  	  AND c.batch_date <= P_FECHA_HASTA
      --AND rc.orig_system_reference = '30504005085'
  GROUP BY
    rc.orig_system_reference,
	  rc.customer_id,
	  rc.customer_name,
	  c.batch_date,
  	c.currency_code,
	  c_dfv.xx_ar_moneda_aplic,
  	c.exchange_rate,
	  c_dfv.xx_ar_tipo_cambio_aplic,
	  aps.org_id
  UNION ALL
  SELECT
    rc.orig_system_reference            CUIT,
  	rc.customer_id                      CUIT_ID,
	  rc.customer_name                    CUIT_NAME,
  	apl.amount_applied                  AMOUNT,
	  apl.apply_date                      TRX_DATE ,
    decode( c.currency_code
            , 'P$U',XX_AP_CTACTE_PK.get_moneda_funcional
            , c.currency_code)         CURRENCY_CODE,
    decode( c.currency_code
            , 'P$U',XX_AP_CTACTE_PK.get_moneda_funcional
            , c.currency_code)         CURRENCY_CODE_APLIC, -- c_dfv.xx_ar_moneda_aplic            CURRENCY_CODE_APLIC,
	  c.exchange_rate                     EXCHANGE_RATE,
	  c.exchange_rate                     EXCHANGE_RATE_APLIC, -- c_dfv.xx_ar_tipo_cambio_aplic       EXCHANGE_RATE_APLIC,
	  aps.org_id                          ORG_ID,
    ' '                                 TYPE_D
      ,'N'                                CONCURSO   -- 28/10/2026 concurso
  FROM ar_receivable_applications_ALL apl
      ,ar_payment_schedules_ALL       aps
      ,ar_cash_receipts_ALL           cheq
    	, XX_RA_CUSTOMERS                  rc
      ,ar_cash_receipt_history_ALL    hist
      ,ar_batches_ALL                 c
      ,fnd_lookup_values_vl           flv
  WHERE apl.payment_schedule_id = aps.payment_schedule_id
        AND aps.cash_receipt_id = cheq.cash_receipt_id
        AND hist.cash_receipt_id = cheq.cash_receipt_id
        AND c.batch_id = hist.batch_id
        AND rc.customer_id = aps.customer_id
        AND flv.lookup_code = rc.customer_class_code
        AND flv.lookup_type = 'CUSTOMER CLASS'
        AND hist.first_posted_record_flag = 'Y'
  	    AND apl.display = 'Y'
	      AND apl.status = 'ACTIVITY'
    	  AND aps.org_id = p_org_id
  	    AND apl.apply_date <= P_FECHA_HASTA
        --AND rc.orig_system_reference = '30504005085'
  UNION ALL
-----------------------------------------------------------------------------------------------------------------------------------------------
-- no tomar diferencias de cambio ni ajustes que no van a cuenta corriente
SELECT rc.orig_system_reference            CUIT,
       rc.customer_id                      CUIT_ID,
       rc.customer_name                    CUIT_NAME,
       amount_due_original                 AMOUNT,
       aps.trx_date                            TRX_DATE ,
       aps.invoice_currency_code               CURRENCY_CODE,
       NULL                                    CURRENCY_CODE_APLIC,
       aps.exchange_rate                       EXCHANGE_RATE,
       NULL                                    EXCHANGE_RATE_APLIC,
       aps.org_id                          ORG_ID,
       ' '                          TYPE_D
      ,'N'                                CONCURSO   -- 28/10/2026 concurso
  FROM fnd_lookup_values_vl  flv,
       XX_RA_CUSTOMERS rc,
  	   ra_cust_trx_types_all type,
-- ajustes ini
       --ra_customer_trx_all trx,
       --25/11/2016 ra_customer_trx_all trx left OUTER JOIN ar_adjustments_all adj ON trx.customer_trx_id=adj.customer_trx_id and adj.type<>'LINE' and Nvl(adj.status,'x')='A' left OUTER JOIN ar_receivables_trx_all rec ON adj.receivables_trx_id=rec.receivables_trx_id,
       ra_customer_trx_all trx left outer join (select distinct adj.customer_trx_id, rec.type, rec.attribute4 from ar_adjustments_all adj  left OUTER JOIN ar_receivables_trx_all rec ON adj.receivables_trx_id=rec.receivables_trx_id where adj.type<>'LINE' and Nvl(adj.status,'x')='A') rec on trx.customer_trx_id=rec.customer_trx_id,
-- ajustes fin
       ar_payment_schedules_all aps
 WHERE flv.lookup_type = 'CUSTOMER CLASS'
       AND flv.lookup_code = rc.customer_class_code
       AND aps.customer_trx_id = trx.customer_trx_id
       AND trx.cust_trx_type_id = type.cust_trx_type_id
       AND class != 'PMT'
       AND rc.customer_id = aps.customer_id
       AND aps.org_id = p_org_id
       AND aps.trx_date <= P_FECHA_HASTA
       --AND rc.orig_system_reference = '30504005085'
----- 27/10/2016 INICIO suspendemos la implementacion porque genera otros errores (hay que reemplazar la condicion siguiente por el bloque que esta comentado
       --and not( type.name like '%DIF CBIO%'	 AND aps.invoice_currency_code='PES')  -- 04/05/2012 - no tomar las nc nd por diferencia de cambio
       AND NOT
      (
        (TYPE.name LIKE '%DIF CBIO%' AND aps.invoice_currency_code='PES')   -- 07/05/2012  SACAR LOS COMPROBANTES POR DIFERENCIA DE CAMBIO DEL imp_orig_pesos
         OR
        (nvl(rec.type,'x')='ADJUST'  AND   nvl(rec.attribute4,'x')<>'S')    -- SACAR LOS COMPROBANTES ajustados cuando el ajuste no va a cuenta corriente                    -- 27/09/2016  SACAR LOS COMPROBANTES ajustados cuando el ajuste no va a cuenta corriente
      )
-----------------------------------------------------------------------------------------------------------------------------------------------
-- toma las diferencias de cambio y los comprobantes manuales y ajustados cuyo ajuste no va a cta cte y los marca para que no sean sumadas en la columna SALDO PESOS
  UNION ALL
SELECT rc.orig_system_reference            CUIT,
       rc.customer_id                      CUIT_ID,
       rc.customer_name                    CUIT_NAME,
       amount_due_original                 AMOUNT,
       aps.trx_date                            TRX_DATE ,
       aps.invoice_currency_code               CURRENCY_CODE,
       NULL                                    CURRENCY_CODE_APLIC,
       aps.exchange_rate                       EXCHANGE_RATE,
       NULL                                    EXCHANGE_RATE_APLIC,
       aps.org_id                          ORG_ID,
       --'DIF_CBIO'                          TYPE_D
       /*CASE WHEN NOT (Nvl(rec.type,'x')='ADJUST'  AND Nvl(rec.attribute4,'x')<>'S')
            THEN 'DIF_CBIO'
            ELSE 'DIF_CBIO_NO_VA'
       END  TYPE_D*/
       CASE                                                                     -- Fit0
            WHEN (TYPE.name LIKE '%DIF CBIO%' AND aps.invoice_currency_code='PES') AND (Nvl(rec.type,'x')='ADJUST'  AND Nvl(rec.attribute4,'x')<>'S') THEN 'DIF_CBIO_NO_VA'
            WHEN (TYPE.name LIKE '%DIF CBIO%' AND aps.invoice_currency_code='PES') THEN 'DIF_CBIO'
            WHEN (Nvl(rec.type,'x')='ADJUST'  AND Nvl(rec.attribute4,'x')<>'S') THEN 'ADJUST'
            ELSE '4'
       END  TYPE_D
      ,'N'                                CONCURSO   -- 28/10/2026 concurso
  FROM fnd_lookup_values_vl  flv,
       XX_RA_CUSTOMERS rc,
  	   ra_cust_trx_types_all type,
-- ajustes ini
       --ra_customer_trx_all trx,
       --25/11/2016 ra_customer_trx_all trx left OUTER JOIN ar_adjustments_all adj ON trx.customer_trx_id=adj.customer_trx_id  and adj.type<>'LINE' and Nvl(adj.status,'x')='A' left OUTER JOIN ar_receivables_trx_all rec ON adj.receivables_trx_id=rec.receivables_trx_id,
       ra_customer_trx_all trx left outer join (select distinct adj.customer_trx_id, rec.type, rec.attribute4 from ar_adjustments_all adj  left OUTER JOIN ar_receivables_trx_all rec ON adj.receivables_trx_id=rec.receivables_trx_id where adj.type<>'LINE' and Nvl(adj.status,'x')='A') rec on trx.customer_trx_id=rec.customer_trx_id,
-- ajustes ini
       ar_payment_schedules_all aps
 WHERE flv.lookup_type = 'CUSTOMER CLASS'
       AND flv.lookup_code = rc.customer_class_code
       AND aps.customer_trx_id = trx.customer_trx_id
       AND trx.cust_trx_type_id = type.cust_trx_type_id
       AND class != 'PMT'
       AND rc.customer_id = aps.customer_id
       AND aps.org_id = p_org_id
       AND aps.trx_date <= P_FECHA_HASTA
       --AND rc.orig_system_reference = '30504005085'
----- 27/10/2016 INICIO suspendemos la implementacion porque genera otros errores (hay que reemplazar la condicion siguiente por el bloque que esta comentado
       --and ( type.name like '%DIF CBIO%'	 AND aps.invoice_currency_code='PES')   -- LEO 07/05/2012  SACAR LOS COMPROBANTES POR DIFERENCIA DE CAMBIO DEL imp_orig_pesos
       AND
      (
        (TYPE.name LIKE '%DIF CBIO%' AND aps.invoice_currency_code='PES')   -- 07/05/2012  SACAR LOS COMPROBANTES POR DIFERENCIA DE CAMBIO DEL imp_orig_pesos
         OR
        (nvl(rec.type,'x')='ADJUST'  AND   nvl(rec.attribute4,'x')<>'S')    -- SACAR LOS COMPROBANTES ajustados cuando el ajuste no va a cuenta corriente            -- 27/09/2016  SACAR LOS COMPROBANTES ajustados cuando el ajuste no va a cuenta corriente
      )
-----------------------------------------------------------------------------------------------------------------------------------------------
UNION ALL
SELECT rc.orig_system_reference            CUIT,
       rc.customer_id                      CUIT_ID,
       rc.customer_name                    CUIT_NAME,
       amount                              AMOUNT,
       apply_date                          TRX_DATE,
       invoice_currency_code               CURRENCY_CODE,
       null                                CURRENCY_CODE_APLIC,
       exchange_rate                       EXCHANGE_RATE,
       null                                EXCHANGE_RATE_APLIC,
       aps.org_id                          ORG_ID,
       ' '                          TYPE_D
      ,'N'                                CONCURSO   -- 28/10/2026 concurso
  FROM fnd_lookup_values_vl     flv,
       XX_RA_CUSTOMERS          rc,
       ar_adjustments_all       aa,
       ar_payment_schedules_all aps,
       ar_receivables_trx_all act,
       ar_receivables_trx_all_dfv actff
 WHERE flv.lookup_type = 'CUSTOMER CLASS'
   AND flv.lookup_code = rc.customer_class_code
   AND rc.customer_id          = aps.customer_id
   AND aps.payment_schedule_id = aa.payment_schedule_id
   AND aa.receivables_trx_id = act.receivables_trx_id
   AND actff.rowid = act.rowid
   AND NVL(act.attribute4,'N') = 'S'
   AND aps.org_id=p_org_id
   AND apply_date <= P_FECHA_HASTA
   --AND rc.orig_system_reference = '30504005085'
UNION ALL
SELECT pv.segment1                         CUIT,
       pv.vendor_id                        CUIT_ID,
       pv.vendor_name                      CUIT_NAME,
       ai.invoice_amount * (-1)            AMOUNT,
       ai.invoice_date                     TRX_DATE,
       ai.invoice_currency_code            CURRENCY_CODE,
       null                                CURRENCY_CODE_APLIC,
       ai.exchange_rate                    EXCHANGE_RATE,
       null                                EXCHANGE_RATE_APLIC,
       ai.org_id                           ORG_ID,
       ' '                          TYPE_D
      ,DECODE(ss_conc.attribute6,'CONCURSO','S','N')  CONCURSO   -- 28/10/2026 concurso
  FROM po_lookup_codes plc,
       ap_invoices_all ai,
       fnd_lookup_values_vl fnd,
       AP_SUPPLIERS      pv,
       AP_SUPPLIER_SITES_ALL ss_conc   -- 28/10/2026 concurso
  WHERE plc.lookup_code = pv.vendor_type_lookup_code
        AND plc.lookup_type = 'VENDOR TYPE'
        AND fnd.lookup_type = 'JLAR_LEGAL_TRX_CATEGORY'
        AND fnd.lookup_code = ai.global_Attribute11
        AND ai.vendor_id    = pv.vendor_id
        AND ss_conc.vendor_site_id(+) = ai.vendor_site_id   -- 28/10/2026 concurso
        AND ai.org_id = P_ORG_ID
        AND ai.invoice_date <= P_FECHA_HASTA
        --AND pv.segment1 = '30504005085'
 UNION ALL
 SELECT
       pv.segment1                         CUIT,
       pv.vendor_id                        CUIT_ID,
       pv.vendor_name                      CUIT_NAME,
       ac.amount + (nvl(xadr.transaction_currency,0) * (-1))              AMOUNT,
       ac.check_date                       TRX_DATE,
       ac.currency_code                    CURRENCY_CODE,
       null                                CURRENCY_CODE_APLIC,
       ac.exchange_rate                    EXCHANGE_RATE,
       null                                EXCHANGE_RATE_APLIC,
       ac.org_id                           ORG_ID,
       ' '                          TYPE_D
      ,DECODE(ss_conc.attribute6,'CONCURSO','S','N')  CONCURSO   -- 28/10/2026 concurso
  FROM ( SELECT v.check_id
              , sum(v.transaction_currency) transaction_currency
         FROM xx_ap_detalle_retenciones_v v,
		        ap_checks_all a
  		   WHERE v.vendor_id = a.vendor_id
		         and a.check_id = v.check_id
         GROUP BY v.check_id
       ) xadr,
       po_lookup_codes plc,
       ap_checks_all   ac,
       AP_SUPPLIERS      pv,
       AP_SUPPLIER_SITES_ALL ss_conc   -- 28/10/2026 concurso
  WHERE xadr.check_id(+)        = ac.check_id
   AND plc.lookup_code         = pv.vendor_type_lookup_code
   AND plc.lookup_type         = 'VENDOR TYPE'
   AND ac.vendor_id            = pv.vendor_id
   AND ss_conc.vendor_site_id(+) = ac.vendor_site_id   -- 28/10/2026 concurso
   AND ac.status_lookup_code   <> 'VOIDED'
   AND ac.org_id               = P_ORG_ID
   AND ac.check_date           <=P_FECHA_HASTA
   --AND pv.segment1 = '30504005085'
   ;

BEGIN
  BEGIN
    FOR x IN xx_cursor(p_fecha_hasta, p_org_id)
    LOOP
				BEGIN
          INSERT INTO BOLINF.XX_AP_AR_AUX
						( cuit,
              cuit_id,
              cuit_name,
              amount,
              trx_date,
              currency_code,
              currency_code_aplic,
              exchange_rate,
              exchange_rate_aplic,
              org_id,
              type_d,
              concurso)   -- 28/10/2026 concurso
					VALUES
						( x.cuit,
              x.cuit_id,
              x.cuit_name,
              x.amount,
              x.trx_date,
              x.currency_code,
              x.currency_code_aplic,
              x.exchange_rate,
              x.exchange_rate_aplic,
              x.org_id,
              x.type_d,
              x.concurso);   -- 28/10/2026 concurso
				EXCEPTION
     			WHEN OTHERS THEN
			 			RETURN;
				END;
    END LOOP;
    RETURN;
  EXCEPTION
   WHEN others THEN
      RETURN;
  END;
END; -- cargar_t_ap_ar_aux (p_fecha_hasta IN VARCHAR2, p_org_id VARCHAR2)


-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
PROCEDURE cargar_t_ctacte_cuit (p_fecha_hasta IN VARCHAR2, p_org_id VARCHAR2)
-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
IS CURSOR xx_cursor(p_fecha_hasta VARCHAR2, p_org_id VARCHAR2)
IS
      SELECT
           doc.cuit
          ,doc.cuit_name
          -- LEO 07/05/2012  SACAR LOS COMPROBANTES POR DIFERENCIA DE CAMBIO DEL imp_orig_pesos
          --,SUM((bolinf.xx_ap_ar_imp_cta_unif_pk.calcular_imp_orig_pesos (doc.currency_code, doc.currency_code_aplic, doc.exchange_rate, doc.exchange_rate_aplic, doc.amount))) AS imp_orig_pesos
-- 04/01/2016 INICIO
          --SACO EL DECODE Y DEJO EL IMPORTE PORQUE LOS AJUSTES QUE NO VAN SON ELIMINADOS AL CARGAR LA TABLA XX_AP_AR_AUX
          --,SUM((bolinf.xx_ap_ar_imp_cta_unif_pk.calcular_imp_orig_pesos (doc.currency_code, doc.currency_code_aplic, doc.exchange_rate, doc.exchange_rate_aplic, decode(doc.type_d,'DIF_CBIO',0,doc.amount)))) AS imp_orig_pesos
          --,SUM((bolinf.xx_ap_ar_imp_cta_unif_pk.calcular_imp_orig_pesos (doc.currency_code, doc.currency_code_aplic, doc.exchange_rate, doc.exchange_rate_aplic, doc.amount))) AS imp_orig_pesos                                  -- 24/10/2019 suma diferencias de cambio que no corresponde sumar
          ,SUM((bolinf.xx_ap_ar_imp_cta_unif_pk.calcular_imp_orig_pesos2(doc.currency_code, doc.currency_code_aplic, doc.exchange_rate, doc.exchange_rate_aplic, DECODE(doc.concurso,'S',0,doc.amount), doc.type_d))) AS imp_orig_pesos                                  -- 24/10/2019 suma diferencias de cambio que no corresponde sumar  -- 28/10/2026 sin concurso
-- 04/01/2016 FIN
          ,SUM((bolinf.xx_ap_ar_imp_cta_unif_pk.calcular_imp_orig_dolares (doc.currency_code, doc.currency_code_aplic, doc.exchange_rate, doc.exchange_rate_aplic, DECODE(doc.concurso,'S',0,doc.amount)))) AS imp_orig_dolares  -- 28/10/2026 sin concurso
          ,SUM((bolinf.xx_ap_ar_imp_cta_unif_pk.calcular_imp_pesos (doc.currency_code, doc.currency_code_aplic, doc.exchange_rate, doc.exchange_rate_aplic, DECODE(doc.concurso,'S',0,doc.amount)))) AS imp_pesos                                              -- 24/10/2019 EST? SUMANDO LAS DIFERENCIAS DE CAMBIO  -- 28/10/2026 sin concurso
          ,SUM((bolinf.xx_ap_ar_imp_cta_unif_pk.calcular_imp_orig_dolares (doc.currency_code, doc.currency_code_aplic, doc.exchange_rate, doc.exchange_rate_aplic, DECODE(doc.concurso,'S',doc.amount,0)))) AS imp_conc_dolares   -- 28/10/2026 concurso
          ,SUM((bolinf.xx_ap_ar_imp_cta_unif_pk.calcular_imp_pesos (doc.currency_code, doc.currency_code_aplic, doc.exchange_rate, doc.exchange_rate_aplic, DECODE(doc.concurso,'S',doc.amount,0)))) AS imp_conc_pesos   -- 28/10/2026 concurso
          --,SUM((bolinf.xx_ap_ar_imp_cta_unif_pk.calcular_imp_pesos (doc.currency_code, doc.currency_code_aplic, doc.exchange_rate, doc.exchange_rate_aplic, Decode(Nvl(doc.type_d,'X'),'DIF_CBIO',0,doc.amount) ))) AS imp_pesos  -- 24/10/2019 EST? SUMANDO LAS DIFERENCIAS DE CAMBIO
      --FROM xx_prueba_ap_ar_cta_cte_unif_v doc
      FROM BOLINF.XX_AP_AR_AUX doc
      WHERE
                    --TRUNC(doc.trx_date)                        <= P_FECHA_HASTA    -- 19/08/2015 ELIMINAR EL TRUNC
                    doc.trx_date                                <  P_FECHA_HASTA     -- 19/08/2015 ELIMINAR EL TRUNC
                    AND doc.org_id                              =  P_ORG_ID
                    AND bolinf.xx_ap_ar_site_pk.es_fideicomiso(doc.cuit_id) <> 'S'   -- esto saca los comprobantes que son por fideicomiso
      GROUP BY cuit
              ,cuit_name;
              l_date_date DATE;            -- 19/08/2015 ELIMINAR EL TRUNC

BEGIN
  BEGIN
    l_date_date:= Nvl(To_Date(p_fecha_hasta), Trunc(SYSDATE))+1;     -- 19/08/2015 ELIMINAR EL TRUNC
    --FOR x IN xx_cursor(p_fecha_hasta, p_org_id)                    -- 19/08/2015 ELIMINAR EL TRUNC
    FOR x IN xx_cursor(l_date_date, p_org_id)                        -- 19/08/2015 ELIMINAR EL TRUNC
    LOOP
				BEGIN
          INSERT INTO BOLINF.XX_AP_AR_CTACTE_CUIT
						( cuit,
	            cuit_name,
	            imp_orig_pesos,
	            imp_orig_dolares,
	            imp_pesos,
              imp_conc_dolares,
              imp_conc_pesos)   -- 28/10/2026 concurso
					VALUES
						( x.cuit,
	            x.cuit_name,
	            x.imp_orig_pesos,
	            x.imp_orig_dolares,
	            x.imp_pesos,
              x.imp_conc_dolares,
              x.imp_conc_pesos);   -- 28/10/2026 concurso
				EXCEPTION
     			WHEN OTHERS THEN
			 			RETURN;
				END;
    END LOOP;
    RETURN;
  EXCEPTION
   WHEN others THEN
      RETURN;
  END;
END; -- cargar_tabla_cta_cte_cuit (p_fecha_hasta IN VARCHAR2, p_org_id VARCHAR2)) RETURN BOOLEAN


-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
PROCEDURE cargar_t_ctacte_cuit_uni_cuit (p_fecha_hasta IN VARCHAR2, p_org_id VARCHAR2)   -- 18/02/2020
-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
IS CURSOR xx_cursor(p_fecha_hasta VARCHAR2, p_org_id VARCHAR2)
IS
      SELECT
           doc.cuit
          ,doc.cuit_name
          ,SUM((bolinf.xx_ap_ar_imp_cta_unif_pk.calcular_imp_orig_pesos2(doc.currency_code, doc.currency_code_aplic, doc.exchange_rate, doc.exchange_rate_aplic, DECODE(doc.concurso,'S',0,doc.amount), doc.type_d))) AS imp_orig_pesos                                  -- 24/10/2019 suma diferencias de cambio que no corresponde sumar  -- 28/10/2026 sin concurso
          --,SUM((bolinf.xx_ap_ar_imp_cta_unif_pk.calcular_imp_orig_dolares (doc.currency_code, doc.currency_code_aplic, doc.exchange_rate, doc.exchange_rate_aplic, doc.amount))) AS imp_orig_dolares
          ,SUM((bolinf.xx_ap_ar_imp_cta_unif_pk.calcular_imp_orig_dol_uni_cuit (doc.currency_code, doc.currency_code_aplic, doc.exchange_rate, doc.exchange_rate_aplic, DECODE(doc.concurso,'S',0,doc.amount)))) AS imp_orig_dolares  -- 28/10/2026 sin concurso
          ,SUM((bolinf.xx_ap_ar_imp_cta_unif_pk.calcular_imp_orig_eur_uni_cuit (doc.currency_code, doc.currency_code_aplic, doc.exchange_rate, doc.exchange_rate_aplic, DECODE(doc.concurso,'S',0,doc.amount)))) AS imp_orig_eur  -- 28/10/2026 sin concurso
          ,SUM((bolinf.xx_ap_ar_imp_cta_unif_pk.calcular_imp_orig_otr_uni_cuit (doc.currency_code, doc.currency_code_aplic, doc.exchange_rate, doc.exchange_rate_aplic, DECODE(doc.concurso,'S',0,doc.amount)))) AS imp_orig_otro  -- 28/10/2026 sin concurso
          ,SUM((bolinf.xx_ap_ar_imp_cta_unif_pk.calcular_imp_pesos (doc.currency_code, doc.currency_code_aplic, doc.exchange_rate, doc.exchange_rate_aplic, DECODE(doc.concurso,'S',0,doc.amount)))) AS imp_pesos                                              -- 24/10/2019 EST? SUMANDO LAS DIFERENCIAS DE CAMBIO  -- 28/10/2026 sin concurso
          ,SUM((bolinf.xx_ap_ar_imp_cta_unif_pk.calcular_imp_orig_dol_uni_cuit (doc.currency_code, doc.currency_code_aplic, doc.exchange_rate, doc.exchange_rate_aplic, DECODE(doc.concurso,'S',doc.amount,0)))) AS imp_conc_dolares   -- 28/10/2026 concurso
          ,SUM((bolinf.xx_ap_ar_imp_cta_unif_pk.calcular_imp_pesos (doc.currency_code, doc.currency_code_aplic, doc.exchange_rate, doc.exchange_rate_aplic, DECODE(doc.concurso,'S',doc.amount,0)))) AS imp_conc_pesos   -- 28/10/2026 concurso
      FROM BOLINF.XX_AP_AR_AUX doc
      WHERE
                    doc.trx_date                                <  P_FECHA_HASTA
                    AND doc.org_id                              =  P_ORG_ID
                    AND bolinf.xx_ap_ar_site_pk.es_fideicomiso(doc.cuit_id) <> 'S'
      GROUP BY cuit
              ,cuit_name;
              l_date_date DATE;

BEGIN
  BEGIN
    l_date_date:= Nvl(To_Date(p_fecha_hasta), Trunc(SYSDATE))+1;
    FOR x IN xx_cursor(l_date_date, p_org_id)
    LOOP
				BEGIN
          INSERT INTO BOLINF.XX_AP_AR_CTACTE_CUIT
						( cuit,
	            cuit_name,
	            imp_orig_pesos,
	            imp_orig_dolares,
              imp_orig_eur,
              imp_orig_otro,
	            imp_pesos,
              imp_conc_dolares,
              imp_conc_pesos)   -- 28/10/2026 concurso
					VALUES
						( x.cuit,
	            x.cuit_name,
	            x.imp_orig_pesos,
	            x.imp_orig_dolares,
              x.imp_orig_eur,
              x.imp_orig_otro,
	            x.imp_pesos,
              x.imp_conc_dolares,
              x.imp_conc_pesos);   -- 28/10/2026 concurso
				EXCEPTION
     			WHEN OTHERS THEN
			 			RETURN;
				END;
    END LOOP;
    RETURN;
  EXCEPTION
   WHEN others THEN
      RETURN;
  END;
END;


-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
PROCEDURE cargar_t_fid_ctacte_cuit (p_fecha_hasta IN VARCHAR2, p_org_id VARCHAR2)
-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
IS CURSOR xx_cursor(p_fecha_hasta VARCHAR2, p_org_id VARCHAR2)
IS
     SELECT
           doc.cuit
          ,doc.cuit_name
					--,SUM((bolinf.xx_ap_ar_imp_cta_unif_pk.calcular_imp_orig_pesos (doc.currency_code, doc.currency_code_aplic, doc.exchange_rate, doc.exchange_rate_aplic, doc.amount))) AS imp_orig_pesos                -- 24/10/2019 suma diferencias de cambio que no corresponde sumar
          ,SUM((bolinf.xx_ap_ar_imp_cta_unif_pk.calcular_imp_orig_pesos2(doc.currency_code, doc.currency_code_aplic, doc.exchange_rate, doc.exchange_rate_aplic, DECODE(doc.concurso,'S',0,doc.amount), doc.type_d))) AS imp_orig_pesos      -- 24/10/2019 suma diferencias de cambio que no corresponde sumar  -- 28/10/2026 sin concurso
  				,SUM((bolinf.xx_ap_ar_imp_cta_unif_pk.calcular_imp_orig_dolares (doc.currency_code, doc.currency_code_aplic, doc.exchange_rate, doc.exchange_rate_aplic, DECODE(doc.concurso,'S',0,doc.amount)))) AS imp_orig_dolares  -- 28/10/2026 sin concurso
  				,SUM((bolinf.xx_ap_ar_imp_cta_unif_pk.calcular_imp_pesos (doc.currency_code, doc.currency_code_aplic, doc.exchange_rate, doc.exchange_rate_aplic, DECODE(doc.concurso,'S',0,doc.amount)))) AS imp_pesos  -- 28/10/2026 sin concurso
          ,SUM((bolinf.xx_ap_ar_imp_cta_unif_pk.calcular_imp_orig_dolares (doc.currency_code, doc.currency_code_aplic, doc.exchange_rate, doc.exchange_rate_aplic, DECODE(doc.concurso,'S',doc.amount,0)))) AS imp_conc_dolares   -- 28/10/2026 concurso
          ,SUM((bolinf.xx_ap_ar_imp_cta_unif_pk.calcular_imp_pesos (doc.currency_code, doc.currency_code_aplic, doc.exchange_rate, doc.exchange_rate_aplic, DECODE(doc.concurso,'S',doc.amount,0)))) AS imp_conc_pesos   -- 28/10/2026 concurso
      --FROM xx_prueba_ap_ar_cta_cte_unif_v doc
      FROM BOLINF.XX_AP_AR_AUX doc
      WHERE
                    --TRUNC(doc.trx_date)                      <= P_FECHA_HASTA         -- 19/08/2015 ELIMINAR EL TRUNC
                    doc.trx_date                               <  P_FECHA_HASTA         -- 19/08/2015 ELIMINAR EL TRUNC
                    AND doc.org_id                              =  P_ORG_ID
                    AND bolinf.xx_ap_ar_site_pk.es_fideicomiso(doc.cuit_id) = 'S'   -- esto saca los comprobantes que son por fideicomiso
      GROUP BY cuit
              ,cuit_name;
      l_date_date DATE;                                             -- 19/08/2015 ELIMINAR EL TRUNC

BEGIN
  BEGIN
    l_date_date:= Nvl(To_Date(p_fecha_hasta), Trunc(SYSDATE))+1;    -- 19/08/2015 ELIMINAR EL TRUNC
    --FOR x IN xx_cursor(p_fecha_hasta, p_org_id)                   -- 19/08/2015 ELIMINAR EL TRUNC
    FOR x IN xx_cursor(l_date_date, p_org_id)                       -- 19/08/2015 ELIMINAR EL TRUNC
    LOOP
				BEGIN
          INSERT INTO BOLINF.XX_AP_AR_FID_CTACTE_CUIT
						( cuit,
	            cuit_name,
	            imp_orig_pesos,
	            imp_orig_dolares,
	            imp_pesos,
              imp_conc_dolares,
              imp_conc_pesos)   -- 28/10/2026 concurso
					VALUES
						( x.cuit,
	            x.cuit_name,
	            x.imp_orig_pesos,
	            x.imp_orig_dolares,
	            x.imp_pesos,
              x.imp_conc_dolares,
              x.imp_conc_pesos);   -- 28/10/2026 concurso
				EXCEPTION
     			WHEN OTHERS THEN
			 			RETURN;
				END;
    END LOOP;
    RETURN;
  EXCEPTION
   WHEN others THEN
      RETURN;
  END;
END; -- cargar_tabla_fid_cta_cte_cuit (p_fecha_hasta IN VARCHAR2, p_org_id VARCHAR2)) RETURN BOOLEAN

-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
PROCEDURE cargar_t_fid_cta_cuit_uni_cuit (p_fecha_hasta IN VARCHAR2, p_org_id VARCHAR2)    -- 18/02/2020
-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
IS CURSOR xx_cursor(p_fecha_hasta VARCHAR2, p_org_id VARCHAR2)
IS
     SELECT
           doc.cuit
          ,doc.cuit_name
          ,SUM((bolinf.xx_ap_ar_imp_cta_unif_pk.calcular_imp_orig_pesos2(doc.currency_code, doc.currency_code_aplic, doc.exchange_rate, doc.exchange_rate_aplic, DECODE(doc.concurso,'S',0,doc.amount), doc.type_d))) AS imp_orig_pesos  -- 28/10/2026 sin concurso
  				--,SUM((bolinf.xx_ap_ar_imp_cta_unif_pk.calcular_imp_orig_dolares (doc.currency_code, doc.currency_code_aplic, doc.exchange_rate, doc.exchange_rate_aplic, doc.amount))) AS imp_orig_dolares
          ,SUM((bolinf.xx_ap_ar_imp_cta_unif_pk.calcular_imp_orig_dol_uni_cuit (doc.currency_code, doc.currency_code_aplic, doc.exchange_rate, doc.exchange_rate_aplic, DECODE(doc.concurso,'S',0,doc.amount)))) AS imp_orig_dolares  -- 28/10/2026 sin concurso
          ,SUM((bolinf.xx_ap_ar_imp_cta_unif_pk.calcular_imp_orig_eur_uni_cuit (doc.currency_code, doc.currency_code_aplic, doc.exchange_rate, doc.exchange_rate_aplic, DECODE(doc.concurso,'S',0,doc.amount)))) AS imp_orig_eur  -- 28/10/2026 sin concurso
          ,SUM((bolinf.xx_ap_ar_imp_cta_unif_pk.calcular_imp_orig_otr_uni_cuit (doc.currency_code, doc.currency_code_aplic, doc.exchange_rate, doc.exchange_rate_aplic, DECODE(doc.concurso,'S',0,doc.amount)))) AS imp_orig_otro  -- 28/10/2026 sin concurso
          ,SUM((bolinf.xx_ap_ar_imp_cta_unif_pk.calcular_imp_pesos (doc.currency_code, doc.currency_code_aplic, doc.exchange_rate, doc.exchange_rate_aplic, DECODE(doc.concurso,'S',0,doc.amount)))) AS imp_pesos  -- 28/10/2026 sin concurso
          ,SUM((bolinf.xx_ap_ar_imp_cta_unif_pk.calcular_imp_orig_dol_uni_cuit (doc.currency_code, doc.currency_code_aplic, doc.exchange_rate, doc.exchange_rate_aplic, DECODE(doc.concurso,'S',doc.amount,0)))) AS imp_conc_dolares   -- 28/10/2026 concurso
          ,SUM((bolinf.xx_ap_ar_imp_cta_unif_pk.calcular_imp_pesos (doc.currency_code, doc.currency_code_aplic, doc.exchange_rate, doc.exchange_rate_aplic, DECODE(doc.concurso,'S',doc.amount,0)))) AS imp_conc_pesos   -- 28/10/2026 concurso
      FROM BOLINF.XX_AP_AR_AUX doc
      WHERE
                    doc.trx_date                               <  P_FECHA_HASTA
                    AND doc.org_id                             =  P_ORG_ID
                    AND bolinf.xx_ap_ar_site_pk.es_fideicomiso(doc.cuit_id) = 'S'
      GROUP BY cuit
              ,cuit_name;
      l_date_date DATE;

BEGIN
  BEGIN
    l_date_date:= Nvl(To_Date(p_fecha_hasta), Trunc(SYSDATE))+1;
    FOR x IN xx_cursor(l_date_date, p_org_id)
    LOOP
				BEGIN
          INSERT INTO BOLINF.XX_AP_AR_FID_CTACTE_CUIT
						( cuit,
	            cuit_name,
	            imp_orig_pesos,
	            imp_orig_dolares,
              imp_orig_eur,
              imp_orig_otro,
	            imp_pesos,
              imp_conc_dolares,
              imp_conc_pesos)   -- 28/10/2026 concurso
					VALUES
						( x.cuit,
	            x.cuit_name,
	            x.imp_orig_pesos,
	            x.imp_orig_dolares,
	            x.imp_orig_eur,
	            x.imp_orig_otro,
	            x.imp_pesos,
              x.imp_conc_dolares,
              x.imp_conc_pesos);   -- 28/10/2026 concurso
				EXCEPTION
     			WHEN OTHERS THEN
			 			RETURN;
				END;
    END LOOP;
    RETURN;
  EXCEPTION
   WHEN others THEN
      RETURN;
  END;
END;


END;  -- package
/
ALTER SESSION SET CURRENT_SCHEMA = APPS;

PROMPT >>> 4. Estado de objetos (todo VALID)
SELECT owner, object_name, object_type, status, TO_CHAR(last_ddl_time,'DD-MM-YYYY HH24:MI') last_ddl
  FROM dba_objects
 WHERE object_name IN ('XX_AP_AR_IMP_CTA_UNIF_PK','XX_AP_AR_CIRCULARIZA_PK') AND owner IN ('BOLINF','PUBLIC')
 ORDER BY 1,2,3;

PROMPT >>> 5. Errores de compilacion (debe estar vacio)
SELECT owner, name, type, line, position, text FROM dba_errors
 WHERE owner = 'BOLINF' AND name IN ('XX_AP_AR_IMP_CTA_UNIF_PK','XX_AP_AR_CIRCULARIZA_PK') ORDER BY 1,2,3,4;

PROMPT >>> 6. Marcas del cambio en el body (debe dar > 0)
SELECT COUNT(*) lineas_concurso FROM dba_source
 WHERE owner = 'BOLINF' AND name = 'XX_AP_AR_IMP_CTA_UNIF_PK' AND type = 'PACKAGE BODY' AND text LIKE '%28/10/2026 concurso%';

PROMPT ===== FIN =====
SPOOL OFF
