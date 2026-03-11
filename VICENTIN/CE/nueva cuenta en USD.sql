BEGIN
    dbms_session.set_nls ('NLS_TERRITORY', '"ARGENTINA"');
    dbms_session.set_nls ('NLS_LANGUAGE', '"LATIN AMERICAN SPANISH"');
    mo_global.set_policy_context ('S', 83);
END;

XX_CE_MOV_BANCARIOS_PKG
XX_CE_MOV_BANCARIOS_PKG

select *
from XX_CE_DATANET_INICIAL
where org_id = 1717

--UPDATE  (
select x.*, x.rowid
FROM XX_CE_DATANET_HISTORICO_all x
WHERE TIPO_REGISTRO = 'H'
and codigo_banco = '191' -- banco supervielle
AND ORG_ID = 1717
and status = 'NEW'
--and fecha = to_date('01/03/2025', 'dd/mm/yyyy')
--AND CREATION_DATE LIKE SYSDATE
--
--order by fecha ASC
--
AND CREATION_DATE like sysdate
--) set status = 'NEW', ATTRIBUTE15 = NULL, ATTRIBUTE2 = NULL

order by fecha desc


--update (
SELECT X.*, X.ROWID
from XX_CE_DATANET_MOVIMIENTOS_ALL X
WHERE TIPO_REGISTRO = 'M'
and codigo_banco = '254' -- banco supervielle
AND ORG_ID = 1717
--and codigo_operacion = '0'
--and fecha_movimiento = to_date('01/02/2025', 'dd/mm/yyyy')
and status = 'NEW'
--AND CODIGO_OPERACION IS NULL
order by fecha_movimiento asc
--
--AND CREATION_DATE  like sysdate
--) set status = 'NEW', ATTRIBUTE15 = NULL



XX_CE_AUTO_CONCILIATION_PK

xx_ce_statements_pk.get_existant_stmt


SELECT statement_number
--                INTO   x_statement_number
                FROM   ce_statement_headers_int cshia,
                       ce_bank_accounts             abaa,
                       hr_organization_information  hoi
                WHERE  1=1--cshia.statement_date = :p_statement_date
                       AND abaa.bank_account_id = :p_bank_account_id
                       AND cshia.bank_account_num = abaa.bank_account_num
                       AND cshia.org_id = hoi.organization_id
                       AND abaa.account_owner_org_id = hoi.org_information2
                       AND hoi.org_information_context = 'Operating Unit Information'
                       AND cshia.record_status_flag = 'N';
                       
                       
SELECT statement_number
--                                INTO   x_statement_number
                                FROM   ce_statement_headers
                                WHERE  bank_account_id = :p_bank_account_id
                                
                                AND    statement_date = p_statement_date;

                                -- Found it in the Standard Table
                                x_table_type := 'STANDARD';                       

SELECT control_begin_balance
              ,control_end_balance
              ,statement_date
              ,control_total_dr
              ,control_total_cr
--            INTO   x_last_begin_balance
--                  ,x_last_end_balance
--                  ,x_last_statement_date
--                  ,x_last_total_dr
--                  ,x_last_total_cr
            FROM   ce_statement_headers
            WHERE  bank_account_id = :p_bank_account_id
              AND  statement_date = :p_fecha;

23/6/2025	1717	64356	28716549.77	42926026.62	34975	35041
24/6/2025	1717	64356	95946944.92	89423487.49	34857	34975

--update (
select x.*, x.rowid
from XX_CE_MOVIMIENTOS_BANCO x
where creation_date like sysdate
and fecha = to_Date('01032025','ddmmyyyy')
order by id asc


SELECT TRUNC (FECHA) fecha,
                     ORG_ID,
                     BANK_ACCOUNT_ID,
                     SUM (DEBITO) debito,
                     SUM (CREDITO) credito,
                     MIN (ID)    minid,
                     MAX (ID)+1  maxid  -- saldo del dia anterior
                FROM XX_CE_MOVIMIENTOS_BANCO X
               WHERE ORG_ID = FND_GLOBAL.ORG_ID AND STATUS = 'ERROR'
               and creation_date like sysdate
            GROUP BY TRUNC (FECHA), ORG_ID, BANK_ACCOUNT_ID
            ORDER BY TRUNC (FECHA) ASC;

SELECT *
                FROM XX_CE_MOVIMIENTOS_BANCO X
               WHERE ORG_ID = FND_GLOBAL.ORG_ID --AND STATUS = 'NEW'
and fecha = to_date('01032025', 'ddmmyyyy')

and status = 'NEW'
--) set status = 'ERROR'


SELECT TRUNC (FECHA) fecha,
                     ORG_ID,
                     BANK_ACCOUNT_ID,
                     SUM (DEBITO) debito,
                     SUM (CREDITO) credito,
                     MIN (ID)    minid,
                     MAX (ID)+1  maxid  -- saldo del dia anterior
                FROM XX_CE_MOVIMIENTOS_BANCO X
               WHERE ORG_ID = FND_GLOBAL.ORG_ID and fecha = to_date('01022025', 'ddmmyyyy')
            GROUP BY TRUNC (FECHA), ORG_ID, BANK_ACCOUNT_ID
            ORDER BY TRUNC (FECHA) ASC;

75027	75031


1/2/2025	1717	64356	8019.13	420334	75027	75031

SELECT SALDO
--              INTO cSaldo
              FROM XX_CE_MOVIMIENTOS_BANCO
             WHERE ORG_ID = FND_GLOBAL.ORG_ID AND STATUS = 'NEW' AND ID =75027

22093561.88 = 21681247.01 -8019.13 +	420334

SELECT control_begin_balance
              ,control_end_balance
              ,statement_date
              ,control_total_dr
              ,control_total_cr
--              INTO   x_last_begin_balance
--                  ,x_last_end_balance
--                  ,x_last_statement_date
--                  ,x_last_total_dr
--                  ,x_last_total_cr
            FROM   ce_statement_headers
            WHERE  bank_account_id = :p_bank_account_id
              AND  statement_date = :p_fecha;


9030988.3	21681247.01	31/1/2025	2898966.59	15549225.3


SELECT TRUNC (FECHA) fecha,
                     ORG_ID,
                     BANK_ACCOUNT_ID,
                     SUM (DEBITO) debito,
                     SUM (CREDITO) credito,
                     MIN (ID)    minid,
                     MAX (ID)+1  maxid  -- saldo del dia anterior
                FROM XX_CE_MOVIMIENTOS_BANCO X
               WHERE ORG_ID = FND_GLOBAL.ORG_ID AND STATUS = 'NEW'
            GROUP BY TRUNC (FECHA), ORG_ID, BANK_ACCOUNT_ID
            ORDER BY TRUNC (FECHA) ASC;


SELECT ID,
                     TRUNC (FECHA) fecha,
                     ORG_ID,
                     BANK_ACCOUNT_ID,
                     DEBITO,
                     CREDITO,
                     SALDO,
                     CONCEPTO,
                     DETALLE,
                     STATUS
                FROM XX_CE_MOVIMIENTOS_BANCO X
               WHERE ORG_ID = FND_GLOBAL.ORG_ID AND STATUS = 'NEW'  
                 AND TRUNC(FECHA) = p_fecha          
            ORDER BY ID ASC;

where id in (34857)


SELECT *
--control_begin_balance
--              ,control_end_balance
--              ,statement_date
--              ,control_total_dr
--              ,control_total_cr
--            INTO   x_last_begin_balance
--                  ,x_last_end_balance
--                  ,x_last_statement_date
--                  ,x_last_total_dr
--                  ,x_last_total_cr
            FROM   ce_statement_headers
            WHERE  bank_account_id = 64356
            and statement_date = :p_fecha
            
            
            AND    statement_header_id = ( SELECT MAX(sh.statement_header_id)
                                           FROM   ce_statement_headers         sh
                                           WHERE  sh.bank_account_id = 64356
                                          );

21681247.01

SELECT TRUNC (FECHA) fecha,
                     ORG_ID,
                     BANK_ACCOUNT_ID,
                     SUM (DEBITO) debito,
                     SUM (CREDITO) credito,
                     MIN (ID)    minid, 
                     MAX (ID)+1   minid1
                FROM XX_CE_MOVIMIENTOS_BANCO X
               WHERE ORG_ID = 1717
               and creation_date like sysdate-1
            GROUP BY TRUNC (FECHA), ORG_ID, BANK_ACCOUNT_ID
            ORDER BY TRUNC (FECHA) ASC;

32893321.01 s
44210446.85 c
45057540.37 d


--update (
SELECT *
FROM XX_CE_MOVIMIENTOS_BANCO
WHERE CREATION_DATE LIKE SYSDATE

order by id asc

--) set status = 'NEW'

SELECT REGEXP_SUBSTR(:detalle, 'DOCUMENTO: *[0-9]+') AS documento_raw,
       REGEXP_SUBSTR(:detalle, '[0-9]+', 1, 1, NULL, 0) AS documento_num
FROM dual
       

SELECT distinct concepto, case when debito != 0 then 'D' else 'C' end,
(SELECT DESCRIPTION 
    FROM FND_LOOKUP_VALUES_VL FLV
   WHERE FLV.LOOKUP_TYPE = 'XX_CE_COD_MOV_BANCARIO'
         AND (FLV.VIEW_APPLICATION_ID = 260)
         AND meaning = concepto) codigo
FROM XX_CE_MOVIMIENTOS_BANCO
WHERE CREATION_DATE LIKE SYSDATE
order by 1, 2

SELECT MEANING, DESCRIPTION 
    FROM FND_LOOKUP_VALUES_VL FLV
   WHERE FLV.LOOKUP_TYPE = 'XX_CE_COD_MOV_BANCARIO'
         AND (FLV.VIEW_APPLICATION_ID = 260)
         AND meaning = 


2366233.93

APPS.XTR_COF_P

020000604681001
--and importe = 1279.62
order by fecha_movimiento desc

/* REVISAR EN LA INTERFACE ATTRIBUTE2 Y ATTRIBUTE15 */

select *
from XX_CE_DATANET_MOVIMIENTOS_ALL
WHERE TIPO_REGISTRO = 'V'
and codigo_banco = '027' -- banco supervielle
AND ORG_ID = 1717
--and fecha_movimiento = to_date('05/05/2025', 'dd/mm/yyyy')
order by fecha_movimiento desc


select *
from XX_CE_DATANET_FINAL_ALL
where ORG_ID = 1717


Owner	Type	Name	Status
BOLINF	PACKAGE BODY	XX_CE_PRESTMT_INT_PK	VALID


select *
from XX_CE_DATANET_INICIAL_ALL
WHERE ORG_ID = 1717
order by creation_date desc

select *
from hr_OPERATING_units

where upper(name) like '%SOTTANO%'





select *
from CE_STATEMENT_LINES_V
where trx_code_id_dsp like 'S40%'


xx_ce_statements_pk


select 
TO_NUMBER(REPLACE(REPLACE(:DEBITO,'.', ''), ',', ''))/100}
                   			from dual
                   			
                   			


SELECT *
FROM XX_CE_MOVIMIENTOS_BANCO
ORDER BY 1 DESC



SELECT FND_GLOBAL.ORG_ID FROM DUAL


xx_ce_statements_pk.Insert_Interface_Lines


select *
from po_vendors
where vendor_name like '%QUIROGA%'

select *
from ce_statement_headers_int


SELECT distinct branch_party_id, statement_number, statement_date, bac.BANK_ACCOUNT_ID
          FROM ce_statement_headers_int cshi
             , ce_bank_branches_v           abb
             , ce_bank_accounts  bac
         WHERE cshi.bank_name        = abb.bank_name
           AND cshi.bank_branch_name = abb.bank_branch_name
           AND bac.BANK_ACCOUNT_NUM = cshi.BANK_ACCOUNT_NUM
--           AND nvl(cshi.record_status_flag, 'X') != 'E'

xx_ce_statements_pk.get_existant_stmt


xx_debug_pk


xx_ce_statements_pk.execute_concurrent


SELECT control_begin_balance
              ,control_end_balance
              ,statement_date
              ,control_total_dr
              ,control_total_cr
--            INTO   x_last_begin_balance
--                  ,x_last_end_balance
--                  ,x_last_statement_date
--                  ,x_last_total_dr
--                  ,x_last_total_cr
            FROM   ce_statement_headers
            WHERE  bank_account_id = :p_bank_account_id
            AND    statement_header_id = ( SELECT MAX(sh.statement_header_id)
                                           FROM   ce_statement_headers         sh
                                           WHERE  sh.bank_account_id = :p_bank_account_id
                                          );
             
11586.25	607310
         

select *
from XX_CE_MOVIMIENTOS_BANCO                    
                                          
SELECT TRUNC (FECHA) fecha,
                     ORG_ID,
                     BANK_ACCOUNT_ID,
                     SUM (DEBITO) debito,
                     SUM (CREDITO) credito,
                     MIN (ID)    minid,
                     MAX (ID)+1  maxid  -- saldo del dia anterior
                FROM XX_CE_MOVIMIENTOS_BANCO X
               WHERE ORG_ID = 1717 AND STATUS = 'NEW'
            GROUP BY TRUNC (FECHA), ORG_ID, BANK_ACCOUNT_ID
            ORDER BY TRUNC (FECHA) ASC;                                          
            
            
select *
from ce_statement_headers
where creation_date >= trunc(sysdate)-10            
and auto_loaded_flag = 'Y'


select *
from ce_statement_lines
where creation_date >= trunc(sysdate)-10
and statement_line_id != 21568911
            

select x.*, x.rowid
from XX_CE_MOVIMIENTOS_BANCO x
WHERE ORG_ID = FND_GLOBAL.ORG_ID --AND STATUS = 'NEW'
               and fecha >= to_date('01032025', 'ddmmyyyy')
               and creation_date like sysdate

SELECT *                  
--                     ,SUM (DEBITO) debito,
--                     SUM (CREDITO) credito,
--                     MIN (ID)    minid,
--                     MAX (ID)  maxid  -- saldo del dia anterior
                FROM XX_CE_MOVIMIENTOS_BANCO X
                
               WHERE ORG_ID = FND_GLOBAL.ORG_ID --AND STATUS = 'NEW'
               and fecha = to_date('01022025', 'ddmmyyyy')
            --GROUP BY TRUNC (FECHA), ORG_ID, BANK_ACCOUNT_ID
            ORDER BY TRUNC (FECHA) ASC;
            
            
XX_CE_STATEMENTS_PK            


select x.*, x.rowid
from ce_bank_accounts x
where bank_account_id in (64356, 63375)





select *--distinct concepto, case when debito != 0 then 'D' else 'C' end TIPO_MOVIMIENTO
from XX_CE_MOVIMIENTOS_BANCO
where status = 'NEW'



select *
from XX_CE_DATANET_INICIAL_ALL


select x.*, x.rowid
FROM XX_CE_DATANET_HISTORICO_all x
WHERE TIPO_REGISTRO = 'H'
ORDER BY CREATION_DATE DESC

SELECT X.*, X.ROWID
from XX_CE_DATANET_MOVIMIENTOS_ALL X
WHERE TIPO_REGISTRO = 'M'
AND STATUS = 'NEW'


ORDER BY CREATION_DATE DESC


select x.*, x.rowid
FROM XX_CE_DATANET_HISTORICO_all x
WHERE TIPO_REGISTRO = 'H'
AND CREATION_DATE LIKE SYSDATE - 1

and status = 'NEW'


xx_ce_statements_pk.get_existant_stmt



    SELECT statement_number
--                INTO   x_statement_number
    FROM   ce_statement_headers_int cshia,
           ce_bank_accounts             abaa,
           hr_organization_information  hoi
    WHERE  cshia.statement_date = :p_statement_date
           AND abaa.bank_account_id = :p_bank_account_id
           AND cshia.bank_account_num = abaa.bank_account_num
           AND cshia.org_id = hoi.organization_id
           AND abaa.account_owner_org_id = hoi.org_information2
           AND hoi.org_information_context = 'Operating Unit Information'
--           AND cshia.record_status_flag = 'N'


SELECT statement_number
--INTO   x_statement_number
FROM   ce_statement_headers
WHERE  bank_account_id = :p_bank_account_id
AND    statement_date = :p_statement_date;           
           
           SELECT *
           FROM hr_organization_information
           
           
SELECT  adh.codigo_banco
        , adh.nro_cuenta_corto
        , adh.nro_cuenta_largo
        , ba.bank_account_id   
        , adh.fecha fecha_inicio
        , adh.saldo
        , adh.marca_debito_credito
  FROM  xx_ce_datanet_accounts_v  ba
        ,xx_ce_datanet_historico_all adh
 WHERE  adh.attribute15 = :p_control 
--        AND adh.status                     = 'ERROR' 
        AND ba.datanet_long_account_num    = adh.nro_cuenta_largo
        --AND ba.datanet_short_account_num   = adh.nro_cuenta_corto  -- a partir del 18/07/2016 InterBanking ya no informara este dato, link con banco y nro de cuenta largo solamente
        AND ba.datanet_bank_code           = adh.codigo_banco
        AND fecha                          = ( SELECT  min(fecha)
                                                 FROM  xx_ce_datanet_historico_all
					                                      WHERE  attribute15 = :p_control
					                                             and status = 'ERROR'
						                                           and codigo_banco = adh.codigo_banco
						                                           --and nro_cuenta_corto = adh.nro_cuenta_corto    -- a partir del 18/07/2016 InterBanking ya no informara este dato, link con banco y nro de cuenta largo solamente
						                                           and nro_cuenta_largo = adh.nro_cuenta_largo )
ORDER BY  adh.codigo_banco
         ,adh.nro_cuenta_largo;           
         
         
         
SELECT *
FROM xx_ce_datanet_accounts_v
where datanet_bank_code = '254'

WHERE datanet_long_account_num = '00000000000051240'

00000000000051240
00000000000051240


SELECT bb.branch_party_id                  BANK_BRANCH_ID,
           bb.BANK_NAME                        BANK_NAME,
           bb.BANK_BRANCH_NAME                 BANK_BRANCH_NAME,
           bb.BANK_NUMBER                      DATANET_BANK_CODE,
           ba.BANK_ACCOUNT_ID                  BANK_ACCOUNT_ID,
           ba.BANK_ACCOUNT_NAME                BANK_ACCOUNT_NAME,
           ba.BANK_ACCOUNT_NUM                 BANK_ACCOUNT_NUM,
           badfv.XX_CE_DATANET_CUENTA_BANCARIA DATANET_LONG_ACCOUNT_NUM, -- ,ba.BANK_ACCOUNT_NUM  DATANET_LONG_ACCOUNT_NUM
           ba.CHECK_DIGITS                     DATANET_SHORT_ACCOUNT_NUM,
           ba.DESCRIPTION                      DESCRIPTION,
           ba.CURRENCY_CODE                    CURRENCY_CODE,
           ba.CHECK_DIGITS                     CHECK_DIGITS,
           ba.BANK_ACCOUNT_TYPE                BANK_ACCOUNT_TYPE,
           ba.end_date                         INACTIVE_DATE,
           --hoi.organization_id ORG_ID
           bau.org_id                          ORG_ID -- 02/07/2020 Leo - Maria Garcia Truyol - AGREGO ESTE CAMPO
      FROM ce_bank_branches_v           bb,
           ce_bank_accounts             ba,
           ce_bank_accounts_dfv         badfv,
           hr_organization_information  hoi,
           ce_bank_acct_uses_all        bau -- 02/07/2020 Leo - Maria Garcia Truyol - agrego esta tabla
     WHERE     bb.branch_party_id = ba.bank_branch_id
           AND badfv.ROWID = ba.ROWID
           AND TRUNC (NVL (ba.start_date, SYSDATE)) >= TRUNC (SYSDATE)
           AND TRUNC (NVL (ba.end_date, SYSDATE)) <= TRUNC (SYSDATE)
           AND TRUNC (NVL (bb.start_date, SYSDATE)) <= TRUNC (SYSDATE)
           AND TRUNC (NVL (bb.end_date, SYSDATE)) >= TRUNC (SYSDATE)
--           AND ba.check_digits IS NOT NULL -- Es una CUENTA IMPORTADA O EXPORTADA A TRAVES DE DATANET
           AND ba.account_classification = 'INTERNAL'        -- Cuenta Interna
           AND hoi.org_information_context = 'Operating Unit Information'
           --  AND hoi.org_information2 = ba.account_owner_org_id   -- 02/07/2020 Leo - Maria Garcia Truyol
           AND bau.org_id = hoi.organization_id -- 02/07/2020 Leo - Maria Garcia Truyol - NUEVA RELACION
           AND ba.bank_account_id = bau.bank_account_id -- 02/