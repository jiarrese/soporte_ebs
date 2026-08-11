

bolinf.xx_ar_facturas_por_mail_pk.send_mail_fact_cae_auto


select *
from XX_AR_COMP_MAIL_ALL
where org_id = 824
and fecha_enviado is not null
order by fecha_enviado desc



INS_XX_AR_COMP_MAIL_ALL	


select *
from all_source
where upper(text) like '%CARGAR_TABLA_COMPROBANTES_VEND%'