SELECT   distinct aba.currency_code Moneda 
                ,adh.codigo_banco
                ,adh.nro_cuenta_largo                         nro_cuenta_largo 
                ,NVL(TO_NUMBER(adh.attribute3),0) cabeceras        
                ,NVL(TO_NUMBER(adh.attribute4),0) lineas           
                ,NVL(TO_NUMBER(adh.attribute5),0) cabeceras_adj    
                ,NVL(TO_NUMBER(adh.attribute6),0) lineas_adj       
                ,decode(adh.status,'NEW','Cuenta no Registrada',adh.attribute2)   error   
                ,adh.status
FROM      (SELECT  aba1.currency_code currency_code, aba1.datanet_long_account_num datanet_long_account_num
                    FROM  xx_ce_datanet_accounts_v    aba1) aba 
                ,xx_ce_datanet_historico_all adh
WHERE  adh.attribute15 = :CP_RETORNO_SECUENCIA
                AND  adh.nro_cuenta_largo = aba.datanet_long_account_num
UNION
SELECT  aba.currency_code            Moneda
                ,abb.bank_number              codigo_banco
                ,aba.datanet_long_account_num  nro_cuenta_largo
	,0 cabeceras
	,0 lineas
	,0 cabeceras_adj
	,0 lineas_adj
	,'Sin Informacion - Ultimo Extracto Cargado: ' || TO_CHAR(csh.statement_date,'DD/MM/YYYY') error
	,'ERROR' status
FROM      ce_statement_headers   csh
                ,ce_bank_branches_v           abb
                ,xx_ce_datanet_accounts_v     aba
WHERE  aba.bank_branch_id = abb.branch_party_id
                AND  aba.bank_account_id = csh.bank_account_id
                AND  statement_date = ( select max(statement_date)
                                                          from  ce_statement_headers
                                                       where  bank_account_id = aba.bank_account_id )
                AND  NOT EXISTS ( SELECT   1
                                                     FROM   xx_ce_datanet_historico_all
                                                  WHERE  attribute15 = :CP_RETORNO_SECUENCIA
                                                         and  nro_cuenta_largo = aba.datanet_long_account_num )
ORDER BY    Moneda
                      ,status
                      ,error


select *
from xx_ce_datanet_historico_all
where attribute15 = '39836'