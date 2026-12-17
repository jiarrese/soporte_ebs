CREATE OR REPLACE PACKAGE BOLINF.xx_ap_ar_imp_cta_unif_pk AUTHID CURRENT_USER AS
/*
MONEDA_ORIG   M0NEDA_APLIC  IMP_ORIG_PESOS  IMP_ORIG_US       IMP_PESOS(funciones calcular_imp_pesos y calcular_exch_rate_imp_pesos)
---------------------------------------------------------------------------
$ o P$U         $ o P$U           $             0                ($ o P$U) * 1
$ o P$U           X               0             X                ($ o P$U) * 1
---------------------------------------------------------------------------
   X            $ o P$U           $             0                ($ o P$U) * COTIZACION_APLIC
   X              X               0             X                ($ o P$U) * COTIZACION_ORIGINAL
---------------------------------------------------------------------------
                          X: cualquier moneda <> $ y P$U
*/
FUNCTION calcular_imp_orig_pesos (p_currency_code IN  VARCHAR2, p_currency_code_aplic IN  VARCHAR2, p_exchange_rate IN NUMBER, p_exchange_rate_aplic IN NUMBER, p_amount IN NUMBER) RETURN NUMBER;
FUNCTION calcular_imp_orig_pesos2 (p_currency_code IN  VARCHAR2, p_currency_code_aplic IN  VARCHAR2, p_exchange_rate IN NUMBER, p_exchange_rate_aplic IN NUMBER, p_amount IN NUMBER, p_type_d IN VARCHAR2) RETURN NUMBER;
FUNCTION calcular_imp_orig_dolares (p_currency_code IN  VARCHAR2, p_currency_code_aplic IN  VARCHAR2, p_exchange_rate IN NUMBER, p_exchange_rate_aplic IN NUMBER, p_amount IN NUMBER) RETURN NUMBER;
FUNCTION calcular_imp_orig_dol_uni_cuit (p_currency_code IN  VARCHAR2, p_currency_code_aplic IN  VARCHAR2, p_exchange_rate IN NUMBER, p_exchange_rate_aplic IN NUMBER, p_amount IN NUMBER) RETURN NUMBER;   -- 18/02/2020
FUNCTION calcular_imp_orig_eur_uni_cuit (p_currency_code IN  VARCHAR2, p_currency_code_aplic IN  VARCHAR2, p_exchange_rate IN NUMBER, p_exchange_rate_aplic IN NUMBER, p_amount IN NUMBER) RETURN NUMBER;   -- 18/02/2020
FUNCTION calcular_imp_orig_otr_uni_cuit (p_currency_code IN  VARCHAR2, p_currency_code_aplic IN  VARCHAR2, p_exchange_rate IN NUMBER, p_exchange_rate_aplic IN NUMBER, p_amount IN NUMBER) RETURN NUMBER;   -- 18/02/2020
FUNCTION calcular_imp_orig_dolares_ACCI (p_currency_code IN  VARCHAR2, p_currency_code_aplic IN  VARCHAR2, p_exchange_rate IN NUMBER, p_exchange_rate_aplic IN NUMBER, p_amount IN NUMBER, p_cuit_type IN VARCHAR2, p_trx_date IN DATE) return NUMBER;
FUNCTION calcular_imp_pesos (p_currency_code IN  VARCHAR2, p_currency_code_aplic IN  VARCHAR2, p_exchange_rate IN NUMBER, p_exchange_rate_aplic IN NUMBER, p_amount IN NUMBER) RETURN NUMBER;
FUNCTION calcular_imp_pesos_pais (p_currency_code IN  VARCHAR2, p_currency_code_aplic IN  VARCHAR2, p_exchange_rate IN NUMBER, p_exchange_rate_aplic IN NUMBER, p_amount IN NUMBER, p_pais IN VARCHAR2) RETURN NUMBER;
FUNCTION calcular_exch_rate_imp_pesos (p_currency_code IN  VARCHAR2, p_currency_code_aplic IN  VARCHAR2, p_exchange_rate IN NUMBER, p_exchange_rate_aplic IN NUMBER, p_amount IN NUMBER) RETURN NUMBER;
FUNCTION cargar_tabla_temp (p_fecha_hasta IN VARCHAR2, p_site_desde IN VARCHAR2, p_site_hasta IN VARCHAR2, p_org_id IN VARCHAR2) RETURN BOOLEAN;
FUNCTION cargar_tabla_temp_pais (p_fecha_hasta IN VARCHAR2, p_site_desde IN VARCHAR2, p_site_hasta IN VARCHAR2, p_org_id IN VARCHAR2, p_pais IN VARCHAR2) RETURN BOOLEAN;
FUNCTION aplicar_o_no_exch_rate (p_exchange_rate IN NUMBER, p_amount IN NUMBER, p_fecha_mov IN DATE) RETURN NUMBER;
PROCEDURE cargar_t_ap_ar_aux (p_fecha_hasta IN VARCHAR2, p_org_id VARCHAR2);
PROCEDURE cargar_t_ctacte_cuit (p_fecha_hasta IN VARCHAR2, p_org_id VARCHAR2);
PROCEDURE cargar_t_ctacte_cuit_uni_cuit (p_fecha_hasta IN VARCHAR2, p_org_id VARCHAR2);   -- 18/02/2020
PROCEDURE cargar_t_fid_ctacte_cuit (p_fecha_hasta IN VARCHAR2, p_org_id VARCHAR2);
PROCEDURE cargar_t_fid_cta_cuit_uni_cuit (p_fecha_hasta IN VARCHAR2, p_org_id VARCHAR2);    -- 18/02/2020
END xx_ap_ar_imp_cta_unif_pk;
/