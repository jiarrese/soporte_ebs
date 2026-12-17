-- perf1_plan_c_comp.sql
-- Custom Dif. de Cambio -> cuentas de ingreso de las facturas aplicadas (Vicentin, org 83)
-- Correr en TAAA1I con F5 (Ejecutar secuencia de comandos) en TOAD.
-- Compara el plan del cursor c_comp de Genera_ND_o_Nc: original vs con filtro por lote dentro de LIN. Correr DESPUES de que termine Generar ND/NC.
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET LINESIZE 300
SET PAGESIZE 5000
WHENEVER SQLERROR CONTINUE
SPOOL "D:\soporte_ebs\VICENTIN\AR\Custom Dif de Cambio\salidas\perf1_plan_c_comp.txt"

BEGIN
  dbms_session.set_nls('NLS_TERRITORY','"ARGENTINA"');
  dbms_session.set_nls('NLS_LANGUAGE','"LATIN AMERICAN SPANISH"');
  mo_global.set_policy_context('S', 83);
END;
/

PROMPT >>> 1. Plan ORIGINAL (rama con IVA del cursor c_comp)
EXPLAIN PLAN SET STATEMENT_ID = 'CCOMP_OLD' FOR
select  lin.tax_rate tax_rate,
        sign(a.exchange_gain_loss) as signo,
        Round(sum(a.exchange_gain_loss),2) difcam
from  xx_ar_trans_to_Apply_v a,
         (select distinct l.customer_trx_id,
                          l.tax_rate
          from ra_customer_trx_lines l,
               ar_vat_tax t,
               jl_zz_ar_tx_categry_v cat
          where 1=1
                and line_type='TAX'
                and l.vat_tax_id = t.vat_tax_id
                and nvl(l.extended_amount,0)<>0
                and t.tax_type='VAT'
                and nvl(t.global_attribute1,-1)=cat.tax_category_id
                and cat.tax_category='VAT'
          ) lin
where   1=1
        and lin.customer_trx_id = a.customer_trx_id
        and a.batch_id = 1464234
group by lin.tax_rate, sign(a.exchange_gain_loss);
SELECT plan_table_output FROM TABLE(DBMS_XPLAN.DISPLAY('PLAN_TABLE','CCOMP_OLD','BASIC +COST +ROWS'));

PROMPT >>> 2. Plan NUEVO (con filtro por lote dentro de LIN)
EXPLAIN PLAN SET STATEMENT_ID = 'CCOMP_NEW' FOR
select  lin.tax_rate tax_rate,
        sign(a.exchange_gain_loss) as signo,
        Round(sum(a.exchange_gain_loss),2) difcam
from  xx_ar_trans_to_Apply_v a,
         (select distinct l.customer_trx_id,
                          l.tax_rate
          from ra_customer_trx_lines l,
               ar_vat_tax t,
               jl_zz_ar_tx_categry_v cat
          where 1=1
                and line_type='TAX'
                and l.vat_tax_id = t.vat_tax_id
                and nvl(l.extended_amount,0)<>0
                and t.tax_type='VAT'
                and nvl(t.global_attribute1,-1)=cat.tax_category_id
                and cat.tax_category='VAT'
                and l.customer_trx_id in (select x.customer_trx_id from xx_ar_trans_to_apply_v x where x.batch_id = 1464234)
          ) lin
where   1=1
        and lin.customer_trx_id = a.customer_trx_id
        and a.batch_id = 1464234
group by lin.tax_rate, sign(a.exchange_gain_loss);
SELECT plan_table_output FROM TABLE(DBMS_XPLAN.DISPLAY('PLAN_TABLE','CCOMP_NEW','BASIC +COST +ROWS'));

PROMPT >>> 3. Ejecucion de la version NUEVA (tiempo en segundos al final)
VARIABLE t0 NUMBER
EXEC :t0 := DBMS_UTILITY.GET_TIME;
select  lin.tax_rate tax_rate,
        sign(a.exchange_gain_loss) as signo,
        Round(sum(a.exchange_gain_loss),2) difcam
from  xx_ar_trans_to_Apply_v a,
         (select distinct l.customer_trx_id,
                          l.tax_rate
          from ra_customer_trx_lines l,
               ar_vat_tax t,
               jl_zz_ar_tx_categry_v cat
          where 1=1
                and line_type='TAX'
                and l.vat_tax_id = t.vat_tax_id
                and nvl(l.extended_amount,0)<>0
                and t.tax_type='VAT'
                and nvl(t.global_attribute1,-1)=cat.tax_category_id
                and cat.tax_category='VAT'
                and l.customer_trx_id in (select x.customer_trx_id from xx_ar_trans_to_apply_v x where x.batch_id = 1464234)
          ) lin
where   1=1
        and lin.customer_trx_id = a.customer_trx_id
        and a.batch_id = 1464234
group by lin.tax_rate, sign(a.exchange_gain_loss);
SELECT ROUND((DBMS_UTILITY.GET_TIME - :t0)/100,2) segundos_version_nueva FROM dual;

PROMPT ===== FIN =====
SPOOL OFF
