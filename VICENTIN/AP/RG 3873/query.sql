select *
from XX_AP_REG_HACIENDA_TEMP
where cuit = '33711819059'

select *
from XX_AP_REG_HACIENDA_AUX

  SELECT
     substr(registro, 1, instr(registro, ';')-1) as cuit
    ,substr(registro, instr(registro, ';')+1, instr(registro, ';',1,2)-instr(registro, ';')-1) as razon_social
    ,reverse(substr(reverse(registro), instr(reverse(registro), ';', 1, 5)+1, (instr(reverse(registro), ';', 1, 6)-1- instr(reverse(registro), ';', 1, 5)))) as categoria
    ,reverse(substr(reverse(registro), instr(reverse(registro), ';', 1, 4)+1, (instr(reverse(registro), ';', 1, 5)-1- instr(reverse(registro), ';', 1, 4)))) as situacion
    ,to_date(reverse(substr(reverse(registro), instr(reverse(registro), ';', 1, 3)+1, (instr(reverse(registro), ';', 1, 4)-1- instr(reverse(registro), ';', 1, 3)))),'dd/mm/yyyy','NLS_DATE_LANGUAGE = American') as fecha_inclusion
    ,to_date(reverse(substr(reverse(registro), instr(reverse(registro), ';', 1, 2)+1, (instr(reverse(registro), ';', 1, 3)-1- instr(reverse(registro), ';', 1, 2)))),'dd/mm/yyyy','NLS_DATE_LANGUAGE = American') as fecha_baja
    ,reverse(substr(reverse(registro), instr(reverse(registro), ';')+1, (instr(reverse(registro), ';', 1, 2)-1- instr(reverse(registro), ';')))) as cbu
    ,to_date(reverse(substr(reverse(registro), 1                                    ,  instr(reverse(registro), ';')-1)), 'dd/mm/yyyy','NLS_DATE_LANGUAGE = American')                                      as fecha_actualizacion_cbu
  FROM XX_AP_REG_HACIENDA_AUX
  WHERE translate(substr(nvl(registro,'x'), 1, 1) ,'0123456789', ' ') IS NULL
  ORDER BY registro;


bolinf.xx_ap_ar_rg3873_pk.actualiza_archivo

select *
from ap_suppliers
where vendor_id = 86517

select *
from XX_AP_VENDOR_HIST_AFIP
--where nro_cuit = '20005894582'
order by creation_date desc

select distinct bank_name
from iby_payee_assigned_bankacct_v

select *
from iby_ext_bank_accounts_dfv;

select *
from all_source
where upper(text) like '%XX_AP_DATANET_OP_HACIENDA%'


XX_AP_SUPPLIERS_INTERFACE_PK


select *
from bolinf.XX_AP_BANK_ACCOUNTS_ALL_INT
order by creation_date desc;


select *
FROM XX_AP_VENDOR_HIST_AFIP x
where creation_date like sysdate -1

where nro_cuit = '33711819059'
order by creation_date desc

WHERE CUSTOMER_ID = -1
AND ATTRIBUTE_CATEGORY = 'RG3873'


ORDER BY CREATION_DATE DESC


SELECT *
FROM XX_AP_REG_HACIENDA_TEMP