BEGIN
    dbms_session.set_nls ('NLS_TERRITORY', '"ARGENTINA"');
    dbms_session.set_nls ('NLS_LANGUAGE', '"LATIN AMERICAN SPANISH"');
    mo_global.set_policy_context ('S', 83);
    fnd_global.apps_initialize(6545,56339,7004);    
END;


select *
from all_directories
where directory_name in (
'XX_AR_FESUP_OUT_TMP_DIR', 
'XX_AR_FESUP_OUT_PRC_DIR'
)

select *
from XX_intout_headers
where interface_id = 1


select x.*, x.rowid
from XX_intout_records x
where interface_id = 1
order by sequence asc

where creation_date like sysdate-3

where 


select *
from XX_intout_columns
where interface_id = 1

and record_id = 539

select xx.*, xx.rowid
from ra_customer_trx_all xx
where customer_trx_id in ( 
4472044,
4472718
)

/*
ATTRIBUTE_CATEGORY  ==> XXRG4540
attribute1 ==> 01
attribute5 ==> PE
attribute5 ==> JUN-21
*/



SELECT xitt.row_id
      ,xitt.key_value
--      ,xitt.order_by_value || '-020'   order_by
      ,xitt.column1 column1
      ,xitt.column2 column2
      ,xitt.column3 column3
      ,xitt.column4 column4
      ,xitt.column13 column5
--      ,xitt.column14 column6
      ,'020' column7
      ,'RE' column8
      ,SubStr(rct.interface_header_attribute4, 3, 4) column9
      ,SubStr(rct.interface_header_attribute4, 8, 8) column10
FROM ra_customer_trx      rct
    ,(SELECT rct.rowid row_id
      ,LPAD(rct.customer_trx_id,15,'0') key_value
      ,TO_CHAR(rct.trx_date,'YYYYMMDD') || '-' || rct.trx_number || '-' || LPAD(rct.customer_trx_id,15,'0') order_by
      ,rct.customer_trx_id column1
      ,hp.party_name column2
      ,rctt.type column3
      ,rct.trx_number column4
      ,TO_CHAR(rct.trx_date,'DD-MM-YYYY') column5
      ,rbs.batch_source_id column6
      ,rbs.name column7
      ,rbs.global_attribute20 column8
      ,caft.transaction_id column9
      ,ROW_NUMBER() OVER (ORDER BY rct.trx_date, rct.trx_number, rct.customer_trx_id) column10
      ,ROW_NUMBER() OVER (PARTITION BY rbs.batch_source_id ORDER BY rbs.batch_source_id, rct.trx_date, rct.trx_number, rct.customer_trx_id) column11
      ,FLOOR(ROW_NUMBER() OVER (ORDER BY rct.trx_date, rct.trx_number, rct.customer_trx_id)/DECODE(:p_char1,'PLANEXWARE',1,'FPLUS',50,100000000))+DECODE(:p_char1,'PLANEXWARE',0,'FPLUS',1,1) column12
      ,:p_char3 column13
      ,SUBSTR(rct.trx_number,1,1) column15
      ,:p_char4 column16
      ,(SELECT  dgi_code
          FROM  jl_ar_ap_trx_dgi_codes jaatd
         WHERE  jaatd.trx_category = rctt.type
           AND  jaatd.trx_letter   = SUBSTR(rct.trx_number,1,1)
               ) dgi_code
  FROM xx_ar_super_trx          caft
      ,hz_parties            hp
      ,hz_cust_accounts      hca
      ,ra_cust_trx_types     rctt
      ,ra_batch_sources      rbs
      ,ra_customer_trx       rct
      ,ra_customer_trx_all3_dfv    rct_dfv
 WHERE rct.trx_number             >= nvl(:p_char5,rct.trx_number)
   AND rct.trx_number             <= nvl(:p_char6,rct.trx_number)
   and rct.rowid = rct_dfv.row_id   
   AND rct_dfv.cai_number IS NOT NULL
   AND SUBSTR(rct.trx_number,1,1)  = NVL(:p_char7, SUBSTR(rct.trx_number,1,1))
   AND rct.batch_source_id         = rbs.batch_source_id
   AND rbs.global_attribute20 IS NOT NULL
   AND rct.cust_trx_type_id        = rctt.cust_trx_type_id
   AND rct.bill_to_customer_id     = hca.cust_account_id
   AND hca.party_id                = hp.party_id
   AND rct.customer_trx_id         = caft.customer_trx_id(+)
   AND NVL(rct.complete_flag, 'N') = 'Y'  --sg061210a
   and nvl(caft.status,'X')       != 'EN'
   --AND (rbs.global_attribute20 = 'CAE EXPORTACION' OR rbs.global_attribute20 = 'CAE LOCAL' OR rbs.global_attribute20 = 'CAE MATRIX' OR rbs.global_attribute20 = 'CAEA') 
   and rctt.type = nvl(:p_char10, rctt.type)
   and hca.account_name is not null
   and hp.party_id = nvl(:p_char11,hp.party_id)
   and rct.trx_date >= nvl(to_date(:p_char12,'YYYY/MM/DD HH24:MI:SS'), rct.trx_date) 
   and rct.trx_date <= nvl(to_date(:p_char13,'YYYY/MM/DD HH24:MI:SS'), rct.trx_date) 
   AND NOT EXISTS
       (SELECT 1
          FROM xx_ar_super_trx caft1
         WHERE rct.customer_trx_id = caft1.customer_trx_id
           AND caft1.status        = 'AC'
       )
       )  xitt
WHERE 1=1
--and xitt.interface_id          = :p_interface_id
--  AND xitt.record_code           = 'MAIN'
--  AND xitt.record_type           = 'S'
--  AND xitt.request_id            = fnd_global.conc_request_id
  AND TO_NUMBER(xitt.column1)    = rct.customer_trx_id
  AND NVL(xitt.column3,'X') NOT IN ('CM','DM')
  

select ROW_NUMBER() OVER (ORDER BY rct.trx_date, rct.trx_number, rct.customer_trx_id)
from ra_customer_trx rct
where customer_trx_id in (
4472718,
4472044)
  
select *
from xx_intout_trxs_temp  



SELECT rct.rowid row_id
      ,LPAD(rct.customer_trx_id,15,'0') key_value
      ,TO_CHAR(rct.trx_date,'YYYYMMDD') || '-' || rct.trx_number || '-' || LPAD(rct.customer_trx_id,15,'0') order_by
      ,rct.customer_trx_id column1
      ,hp.party_name column2
      ,rctt.type column3
      ,rct.trx_number column4
      ,TO_CHAR(rct.trx_date,'DD-MM-YYYY') column5
      ,rbs.batch_source_id column6
      ,rbs.name column7
      ,rbs.global_attribute20 column8
      ,caft.transaction_id column9
      ,ROW_NUMBER() OVER (ORDER BY rct.trx_date, rct.trx_number, rct.customer_trx_id) column10
      ,ROW_NUMBER() OVER (PARTITION BY rbs.batch_source_id ORDER BY rbs.batch_source_id, rct.trx_date, rct.trx_number, rct.customer_trx_id) column11
      ,FLOOR(ROW_NUMBER() OVER (ORDER BY rct.trx_date, rct.trx_number, rct.customer_trx_id)/DECODE(:p_char1,'PLANEXWARE',1,'FPLUS',50,100000000))+DECODE(:p_char1,'PLANEXWARE',0,'FPLUS',1,1) column12
      ,:p_char3 column13
      ,SUBSTR(rct.trx_number,1,1) column15
      ,:p_char4 column16
      ,(SELECT  dgi_code
          FROM  jl_ar_ap_trx_dgi_codes jaatd
         WHERE  jaatd.trx_category = rctt.type
           AND  jaatd.trx_letter   = SUBSTR(rct.trx_number,1,1)
               ) dgi_code
  FROM xx_ar_super_trx          caft
      ,hz_parties            hp
      ,hz_cust_accounts      hca
      ,ra_cust_trx_types     rctt
      ,ra_batch_sources      rbs
      ,ra_customer_trx       rct
      ,ra_customer_trx_all3_dfv    rct_dfv
 WHERE rct.trx_number             >= nvl(:p_char5,rct.trx_number)
   AND rct.trx_number             <= nvl(:p_char6,rct.trx_number)
   and rct.rowid = rct_dfv.row_id   
   AND rct_dfv.cai_number IS NOT NULL
   AND SUBSTR(rct.trx_number,1,1)  = NVL(:p_char7, SUBSTR(rct.trx_number,1,1))
   AND rct.batch_source_id         = rbs.batch_source_id
   AND rbs.global_attribute20 IS NOT NULL
   AND rct.cust_trx_type_id        = rctt.cust_trx_type_id
   AND rct.bill_to_customer_id     = hca.cust_account_id
   AND hca.party_id                = hp.party_id
   AND rct.customer_trx_id         = caft.customer_trx_id(+)
   AND NVL(rct.complete_flag, 'N') = 'Y'  --sg061210a
   and nvl(caft.status,'X')       != 'EN'
   --AND (rbs.global_attribute20 = 'CAE EXPORTACION' OR rbs.global_attribute20 = 'CAE LOCAL' OR rbs.global_attribute20 = 'CAE MATRIX' OR rbs.global_attribute20 = 'CAEA') 
   and rctt.type = nvl(:p_char10, rctt.type)
   and hca.account_name is not null
   and hp.party_id = nvl(:p_char11,hp.party_id)
   and rct.trx_date >= nvl(to_date(:p_char12,'YYYY/MM/DD HH24:MI:SS'), rct.trx_date) 
   and rct.trx_date <= nvl(to_date(:p_char13,'YYYY/MM/DD HH24:MI:SS'), rct.trx_date) 
   AND NOT EXISTS
       (SELECT 1
          FROM xx_ar_super_trx caft1
         WHERE rct.customer_trx_id = caft1.customer_trx_id
           AND caft1.status        = 'AC'
       )
--where to_number(a.column10) <= decode(:p_char1,'FPLUS',50,100000000)
       
select *
from xx_ar_super_trx
where customer_trx_id = 4668268

       
select 
,xitt.row_id
,xitt.key_value || '-010' key_value
,xitt.order_by_value || '-010' order_by
,xitt.column1 column1
,xitt.column2 column2
,xitt.column3 column3
,xitt.column4 column4
,xitt.column13 column5
,xitt.column14 column6
,'010' column7
,DECODE(xitt.column8, 'CAE FCE', rctt.attribute7, jaatdc.dgi_code) column8
,SUBSTR(rct.trx_number,8,8) column9
,SUBSTR(rct.trx_number,8,8) column10
,SUBSTR(rct.trx_number,3,6) column11
,TO_CHAR(rct.trx_date,:p_date_format) column12
,TO_CHAR(NVL(rct.term_due_date,rct.trx_date),:p_date_format) column13
,NULL column14
,NULL column15
,NULL column16
,RCT_DFV.CAI_NUMBER column17
,To_char(RCT_DFV.CAI_DUE_DATE, 'YYYYMMDD') column18
,NULL column19
,NULL column20
,NULL column21
,NULL column22
,NULL column23
,NULL column24
,SUBSTR(rct.trx_number,1,1) column25
,NULL column26
,NULL column27
,NULL column28
,NULL column29
,NULL column30
,TO_CHAR(RCT.TRX_DATE,:P_DATE_FORMAT) COLUMN31
,NULL COLUMN32       
 FROM dual
    ,jl_ar_ap_trx_dgi_codes      jaatdc
    ,ra_cust_trx_types           rctt
    ,RA_CUSTOMER_TRX             RCT
    ,RA_CUSTOMER_TRX_ALL3_DFV    RCT_DFV
    ,XX_INTOUT_TRXS_TEMP  XITT       
 WHERE xitt.interface_id        = :p_interface_id
  AND xitt.record_code         = 'MAIN'
  AND xitt.record_type         = 'S'
  AND XITT.REQUEST_ID          = FND_GLOBAL.CONC_REQUEST_ID
  --AND xitt.column8             IN ('CAE EXPORTACION', 'CAEA')
  AND TO_NUMBER(xitt.column1)  = rct.customer_trx_id
  AND rct.cust_trx_type_id     = rctt.cust_trx_type_id
  AND xitt.column3             = jaatdc.trx_category(+)
  AND SUBSTR(xitt.column4,1,1) = jaatdc.trx_letter(+)
  AND RCT.ROWID                = RCT_DFV.ROW_ID
    
  
select *
from ra_customer_trx_all
where customer_trx_id = 4478890 



select *
from xx_ar_super_trx
where 1=1--send_request_id = 105774691
and customer_trx_id = 4422688

select xx.*, xx.rowid
from XX_AR_FE_TRX xx
where customer_trx_id = 4668268;

SELECT 
--xitt.row_id
--,xitt.key_value ||'-020'||MAX(rct2.customer_trx_id) key_value
--,xitt.order_by_value ||'-020'||MAX(rct2.customer_trx_id)  order_by
--,xitt.column1 column1
--,xitt.column2 column2
--,xitt.column3 column3
--,xitt.column4 column4
--,xitt.column13 column5
--,xitt.column14 column6
'020' column7
,LTRIM(DECODE(SUBSTR(RCT2.trx_number,1,1),'B', TO_CHAR(ty.attribute7 +5,'000'), ty.attribute7)) column8
,SUBSTR(rct2.trx_number, 3, 4) column9
,SUBSTR(rct2.trx_number, 8, 8) column10
,to_char(rct2.trx_date, 'YYYYMMDD') column11
,hl.global_attribute11 || hl.global_attribute12 column12
FROM ra_customer_trx rct
--,xx_intout_trxs_temp xitt
,oe_order_lines oel 
,ra_customer_trx_lines ractl     
,ra_customer_trx rct2 left outer join ra_cust_trx_types ty on rct2.cust_trx_type_id=ty.cust_trx_type_id
,hr_organization_units hou
,hr_locations hl
WHERE 1=1
--and xitt.interface_id = :p_interface_id
--AND xitt.record_code = 'MAIN'
--AND xitt.record_type = 'S'
--AND xitt.request_id = fnd_global.conc_request_id
--AND TO_NUMBER(xitt.column1) = rct.customer_trx_id
--AND NVL(xitt.column3,'X') IN ('CM')
--AND NVL(xitt.column8,'X') <> 'CAE FCE'
AND rct.INTERFACE_HEADER_ATTRIBUTE6 = OEL.LINE_ID
AND OEL.REFERENCE_CUSTOMER_TRX_LINE_ID = RACTL.CUSTOMER_TRX_LINE_ID
AND rct2.CUSTOMER_TRX_ID = RACTL.CUSTOMER_TRX_ID
AND rct2.org_id = hou.organization_id
AND hou.location_id = hl.location_id
and rct.customer_trx_id = 4478890
GROUP BY 
--xitt.row_id,xitt.key_value,xitt.order_by_value,xitt.column1,xitt.column2,xitt.column3,xitt.column4,xitt.column13,xitt.column14
'020'
,LTRIM(DECODE(SUBSTR(RCT2.trx_number,1,1),'B', TO_CHAR(ty.attribute7 +5,'000'), ty.attribute7))
,SUBSTR(rct2.trx_number, 3, 4)
,SUBSTR(rct2.trx_number, 8, 8)
,to_char(rct2.trx_date, 'YYYYMMDD')
,hl.global_attribute11 || hl.global_attribute12


update (
select REFERENCE_CUSTOMER_TRX_LINE_ID
from oe_order_lines_all
where line_id = 33023434
) set REFERENCE_CUSTOMER_TRX_LINE_ID = 188717036


select *
from oe_order_lines_all
where header_id = 3082062


UNION ALL
SELECT xitt.row_id
,xitt.key_value ||'-020'||MAX(rct.customer_trx_id) key_value
,xitt.order_by_value ||'-020'||MAX(rct.customer_trx_id) order_by
,xitt.column1 column1
,xitt.column2 column2
,xitt.column3 column3
,xitt.column4 column4
,xitt.column13 column5
,xitt.column14 column6
,'020' column7
,RCT.attribute5 column8
,RCT.attribute6 column9
,RCT.attribute7 column10
,to_char(GLP.START_DATE,'yyyymmdd') column11
,null column12
FROM ra_customer_trx rct
,xx_intout_trxs_temp xitt
,ra_batch_sources_all arb     
,hr_organization_units hou
,hr_locations hl
,GL_LEDGERS GLL
,GL_PERIODS GLP
WHERE xitt.interface_id = :p_interface_id
AND xitt.record_code = 'MAIN'
AND xitt.record_type = 'S'
AND xitt.request_id = fnd_global.conc_request_id
AND TO_NUMBER(xitt.column1) = rct.customer_trx_id
AND NVL(xitt.column3,'X') IN ('CM','DM')
AND NVL(xitt.column8,'X') <> 'CAE FCE'  
AND rct.batch_source_id = arb.batch_source_id
AND RCT.attribute5 IS NOT NULL
AND RCT.attribute5 in ('01','02','03','06','07','08', 'PE', 'AC', 'P02', 'P03')
AND ((RCT.attribute6 IS NOT NULL AND RCT.attribute7 IS NOT NULL) OR (RCT.attribute8 IS NOT NULL))      
AND hou.location_id = hl.location_id
AND GLL.LEDGER_ID = rct.SET_OF_BOOKS_ID
AND GLP.PERIOD_SET_NAME (+) = GLL.PERIOD_SET_NAME
AND GLP.PERIOD_NAME (+) = rct.attribute8
GROUP BY xitt.row_id,xitt.key_value,xitt.order_by_value,xitt.column1,xitt.column2,xitt.column3,xitt.column4,xitt.column13,xitt.column14
,'020'
,RCT.attribute5
,RCT.attribute6
,RCT.attribute7
,to_char(GLP.START_DATE,'yyyymmdd')



select *
from xx_ar_super_trx
where trx_number_original = 'A-0020-00004253'


select xx.*, xx.rowid
from ra_customer_trx_all xx
where customer_trx_id = 4551026


update (
select *
from oe_order_headers_all
where order_number in (
'1119882'
)
) set CUST_PO_NUMBER = '4500001043'


Pedido 1119882 (OC Vital 4500001043)

update (
select *
from oe_order_lines_all
where header_id in (
3088339
)
) set CUST_PO_NUMBER = '4500001043'




select
b.row_id
,b.key_value
,b.order_by
,b.column1
,b.column2
,b.column3
,b.column4
,b.column5
,b.column6
,b.column7
,b.column8
,b.column9
,b.column10
,b.column11
,b.column12
,b.column13
,b.column14
,b.column15
,b.column16
,b.column17
,b.column18
,b.column19
,b.column20
,b.column21
,b.column22
,b.column23
,b.column24
,b.column25
,b.column26
,b.column27
,b.column28
,b.column29
,b.column30
--,b.column31
--,b.column32
FROM (
SELECT
 a.row_id
,a.key_value || '-100-' || LPAD(a.line_customer_trx_line_id,15,'0') key_value
,a.order_by_value || '-100' || LPAD(a.line_customer_trx_line_id,15,'0') order_by
,a.column1 column1
,a.column2 column2
,a.column3 column3
,a.column4 column4
,a.column5 column5
,a.column6 column6
,a.column7 column7
,a.line_line_number column8
,a.line_inventory_item_code column9
,NULL column10
,a.line_description column11
,ABS(FLOOR(a.line_quantity*100000)) column12
,a.line_uom_code column13
,a.line_uom_desc column14
,DECODE(A.trx_letter, 'B'
       ,ABS(FLOOR(SUM(NVL(a.line_extended_amount+a.extended_vat_tax_amount, 0))/a.line_quantity*100))
       ,ABS(FLOOR(SUM(NVL(a.line_unit_price,0))*100)))column15
,ABS(FLOOR(MAX(DECODE(a.tax_category,'VAT',DECODE(NVL(a.extended_vat_tax_amount,0),0,0,NVL(a.tax_rate,0)),0))*100)) column16 --sg061210d
,ABS(FLOOR(SUM(DECODE(a.tax_category,'VAT',NVL(a.tax_extended_amount,0),0))*100)) column17
,DECODE(A.trx_letter, 'B'
,ABS(FLOOR(SUM(NVL(a.line_extended_amount+a.extended_vat_tax_amount, 0))*100))
,ABS(FLOOR(SUM(NVL(a.line_extended_amount, 0))*100))) column18
,NULL column19
,NULL column20
,DECODE(SUM(DECODE(a.tax_category,'VAT',NVL(a.extended_vat_tax_amount,0),0)),0,'N','G') column21 --sg061210d
,NULL column22
,NULL column23
,NULL column24
,NULL column25
,NULL column26
,NULL column27
,NULL column28
,NULL column29
,NULL column30
--,1 column31
--,NVL(a.gtin, a.cross_reference) column32
FROM (
SELECT xitt.row_id
,xitt.key_value
,xitt.order_by_value
,xitt.column1 column1
,xitt.column2 column2
,xitt.column3 column3
,xitt.column4 column4
,xitt.column13 column5
,xitt.column14 column6
,'100' column7
,xitt.column8
,rct.customer_trx_id
,SUBSTR(rct.trx_number,1,1) trx_letter
,rctll.customer_trx_line_id line_customer_trx_line_id
,rctll.line_number line_line_number
,ROUND(DECODE(rctll.customer_trx_line_id
,LAG(rctll.customer_trx_line_id) OVER (ORDER BY rct.customer_trx_id, rctll.customer_trx_line_id),0
,rctll.extended_amount
)*DECODE(xitt.column8,'CAE LOCAL',NVL(rct.exchange_rate,1),1),2) line_extended_amount
,rctll.inventory_item_id line_inventory_item_id
,rctll.warehouse_id line_warehouse_id
,NVL(NVL(msi.concatenated_segments,NVL(aml.global_attribute19,TO_CHAR(aml.memo_line_id))),'0') line_inventory_item_code
,rctll.description line_description
,NVL(NVL(rctll.quantity_invoiced, rctll.quantity_credited),1) line_quantity
,NVL(rctll.uom_code,:p_char9) line_uom_code
,DECODE(opa.price_adjustment_id, NULL, flvu.meaning, '99') line_uom_desc
,ROUND(DECODE(rctll.customer_trx_line_id
,LAG(rctll.customer_trx_line_id) OVER (ORDER BY rct.customer_trx_id, rctll.customer_trx_line_id),0
,NVL(rctll.unit_selling_price,rctll.extended_amount)
)*DECODE(xitt.column8,'CAE LOCAL',NVL(rct.exchange_rate,1),1),2) line_unit_price
,rctlt.customer_trx_line_id tax_customer_trx_line_id
,rctlt.line_number tax_line_number
,ROUND(DECODE(jzatc.tax_category,'VAT',ROUND(rctlt.extended_amount/DECODE(NVL(NVL(rctll.quantity_invoiced,rctll.quantity_credited),0),0,1,NVL(rctll.quantity_invoiced,rctll.quantity_credited)),2),0)*DECODE(xitt.column8,'CAE LOCAL',NVL(rct.exchange_rate,1),1),2) unit_vat_tax_amount --sg061210h
,ROUND(DECODE(jzatc.tax_category, 'VAT', rctlt.extended_amount, 0)*DECODE(xitt.column8,'CAE LOCAL',NVL(rct.exchange_rate,1),1),2) extended_vat_tax_amount
,ROUND(rctlt.extended_amount*DECODE(xitt.column8,'CAE LOCAL',NVL(rct.exchange_rate,1),1),2) tax_extended_amount
,rctlt.tax_rate tax_rate
,jzatc.tax_category tax_category
,jzatc.tax_regime tax_regime
,aml.global_attribute20 gtin
,TO_NUMBER(mcr.cross_reference) cross_reference
           FROM jl_zz_ar_tx_categry jzatc
,ar_vat_tax avt
,ra_customer_trx_lines rctlt
,fnd_lookup_values_vl flvu
,mtl_system_items_vl msi
,ar_memo_lines_all_b aml
,ra_customer_trx_lines rctll
,ra_customer_trx rct
,oe_price_adjustments opa
,qp_list_headers qlh
,qp_list_headers_b_dfv qlhd
,mtl_cross_references mcr
,xx_intout_trxs_temp xitt
WHERE xitt.interface_id = :p_interface_id
AND xitt.record_code = 'MAIN'
AND xitt.record_type = 'S'
AND xitt.request_id = fnd_global.conc_request_id
AND xitt.column8 IN ('CAE LOCAL', 'CAE FCE')
AND TO_NUMBER(xitt.column1) = rct.customer_trx_id
AND rct.customer_trx_id = rctll.customer_trx_id
AND rctll.line_type = 'LINE'
AND rctll.memo_line_id = aml.memo_line_id(+)
AND to_number(rctll.interface_line_attribute11) = opa.price_adjustment_id(+)
AND opa.list_header_id = qlh.list_header_id(+)
AND qlh.row_id = qlhd.row_id(+)
--AND (NVL(qlhd.xxar_oe_imprime_descuento, 'SI') = 'SI' OR (NVL(qlhd.xxar_oe_imprime_descuento, 'NO') = 'NO' AND rctll.interface_line_attribute6 IS NULL))
AND rctll.inventory_item_id = msi.inventory_item_id(+)
AND rctll.warehouse_id = msi.organization_id(+)
AND rctll.inventory_item_id = mcr.inventory_item_id(+)
AND UPPER(NVL(rctll.uom_code,:p_char9)) = mcr.uom_code(+)
AND mcr.cross_reference_type(+) = 'GTIN'
AND UPPER(NVL(rctll.uom_code,:p_char9)) = flvu.lookup_code(+)
AND flvu.lookup_type(+) = 'XX_AR_FE_UOM'
AND rctll.customer_trx_id = rctlt.customer_trx_id(+)
AND rctll.customer_trx_line_id = rctlt.link_to_cust_trx_line_id(+)
AND rctlt.line_type(+) = 'TAX'
AND rctlt.vat_tax_id = avt.vat_tax_id(+)
AND avt.global_attribute1 = jzatc.tax_category_id(+)
AND xitt.column8  = 'CAE EXPORTACION'
UNION ALL
SELECT xitt.row_id
,xitt.key_value
,xitt.order_by_value
,xitt.column1 column1
,xitt.column2 column2
,xitt.column3 column3
,xitt.column4 column4
,xitt.column13 column5
,xitt.column14 column6
,'100' column7
,xitt.column8
,rct.customer_trx_id
,SUBSTR(rct.trx_number,1,1) trx_letter
,rctll.customer_trx_line_id line_customer_trx_line_id
,rctll.line_number line_line_number
,ROUND(DECODE(rctl0.customer_trx_line_id
,LAG(rctl0.customer_trx_line_id) OVER (ORDER BY rct.customer_trx_id, rctl0.customer_trx_line_id),0
,rctl0.extended_amount
)*DECODE(xitt.column8,'CAE LOCAL',NVL(rct.exchange_rate,1),1),2) line_extended_amount
,rctll.inventory_item_id line_inventory_item_id
,rctll.warehouse_id line_warehouse_id
,NVL(NVL(msi.concatenated_segments,NVL(aml1.global_attribute19,TO_CHAR(aml1.memo_line_id))),'0') line_inventory_item_code
,rctll.description line_description
,NVL(NVL(rctll.quantity_invoiced, rctll.quantity_credited),1) line_quantity
,NVL(rctll.uom_code,:p_char9) line_uom_code
,DECODE(opa1.price_adjustment_id, NULL, flvu.meaning, '99') line_uom_desc
,ROUND(DECODE(rctl0.customer_trx_line_id
,LAG(rctl0.customer_trx_line_id) OVER (ORDER BY rct.customer_trx_id, rctl0.customer_trx_line_id),0
,NVL(rctl0.unit_selling_price,rctl0.extended_amount)
)*DECODE(xitt.column8,'CAE LOCAL',NVL(rct.exchange_rate,1),1),2) line_unit_price
,rctlt.customer_trx_line_id tax_customer_trx_line_id
,rctlt.line_number tax_line_number
,ROUND(DECODE(jzatc.tax_category, 'VAT', ROUND(rctlt.extended_amount/DECODE(NVL(NVL(rctll.quantity_invoiced,rctll.quantity_credited),0),0,1,NVL(rctll.quantity_invoiced,rctll.quantity_credited)),2), 0)*DECODE(xitt.column8,'CAE LOCAL',NVL(rct.exchange_rate,1),1),2) unit_vat_tax_amount --sg061210h
,ROUND(DECODE(jzatc.tax_category, 'VAT', rctlt.extended_amount, 0)*DECODE(xitt.column8,'CAE LOCAL',NVL(rct.exchange_rate,1),1),2) extended_vat_tax_amount
,ROUND(rctlt.extended_amount*DECODE(xitt.column8,'CAE LOCAL',NVL(rct.exchange_rate,1),1),2) tax_extended_amount
,rctlt.tax_rate tax_rate
,jzatc.tax_category tax_category
,jzatc.tax_regime tax_regime
,aml1.global_attribute20 gtin
,TO_NUMBER(mcr.cross_reference) cross_reference
FROM jl_zz_ar_tx_categry jzatc
,ar_vat_tax avt
,ra_customer_trx_lines rctlt
,fnd_lookup_values_vl flvu
,mtl_system_items_vl msi
,ar_memo_lines_all_b aml1
,ra_customer_trx_lines rctll
,ar_memo_lines_all_b aml0
,ra_customer_trx_lines rctl0
,ra_customer_trx rct
,oe_price_adjustments opa0
,qp_list_headers qlh0
,qp_list_headers_b_dfv qlhd0
,oe_price_adjustments opa1
,qp_list_headers qlh1
,qp_list_headers_b_dfv qlhd1
,mtl_cross_references mcr
,xx_intout_trxs_temp xitt
WHERE xitt.interface_id = :p_interface_id
AND xitt.record_code = 'MAIN'
AND xitt.record_type = 'S'
AND xitt.request_id = fnd_global.conc_request_id
AND xitt.column8 IN ('CAE LOCAL', 'CAE FCE')
AND TO_NUMBER(xitt.column1) = rct.customer_trx_id
AND rct.customer_trx_id = rctl0.customer_trx_id
AND rctl0.line_type = 'LINE'
AND rctl0.memo_line_id = aml0.memo_line_id
AND to_number(rctl0.interface_line_attribute11) = opa0.price_adjustment_id(+)
AND opa0.list_header_id = qlh0.list_header_id(+)
AND qlh0.row_id = qlhd0.row_id(+)
--AND NVL(qlhd0.xxar_oe_imprime_descuento, 'NO') = 'NO'
AND rctl0.customer_trx_id = rctll.customer_trx_id
AND rctll.line_type = 'LINE'
AND rctl0.interface_line_attribute6 = rctll.interface_line_attribute6
AND rctll.inventory_item_id IS NOT NULL
AND rctll.memo_line_id = aml1.memo_line_id(+)
AND to_number(rctll.interface_line_attribute11) = opa1.price_adjustment_id(+)
AND opa1.list_header_id = qlh1.list_header_id(+)
AND qlh1.row_id = qlhd1.row_id(+)
--AND nvl(qlhd1.xxar_oe_imprime_descuento, 'SI') = 'SI'
AND rctll.inventory_item_id = msi.inventory_item_id(+)
AND rctll.warehouse_id = msi.organization_id(+)
AND UPPER(NVL(rctll.uom_code,:p_char9)) = flvu.lookup_code(+)
AND rctll.inventory_item_id = mcr.inventory_item_id(+)
AND UPPER(NVL(rctll.uom_code,:p_char9)) = mcr.uom_code(+)
AND mcr.cross_reference_type(+) = 'GTIN'
AND flvu.lookup_type(+) = 'XX_AR_FE_UOM'
AND rctl0.customer_trx_id = rctlt.customer_trx_id(+)
AND rctl0.customer_trx_line_id = rctlt.link_to_cust_trx_line_id(+)
AND rctlt.line_type(+) = 'TAX'
AND rctlt.vat_tax_id = avt.vat_tax_id(+)
AND avt.global_attribute1 = jzatc.tax_category_id(+)
AND xitt.column8  = 'CAE EXPORTACION'
ORDER BY 11, 12
) a
GROUP BY
a.row_id
,a.key_value
,a.order_by_value
,a.column1
,a.column2
,a.column3
,a.column4
,a.column5
,a.column6
,a.column7
,a.column8
,a.line_customer_trx_line_id
,a.line_line_number
,a.line_inventory_item_code
,a.line_description
,a.line_quantity
,a.line_uom_code
,a.line_uom_desc
,a.trx_letter
,NVL(a.gtin, a.cross_reference)
) b





select x.*, x.rowid
from ra_customer_trx_all x
where customer_trx_id = 4668268;

XX_INTOUT_GEN_PK.conc_generate_interface



select xx.*, xx.rowid
from XX_AR_FE_TRX xx
where trx_number_original ='A-0077-00002047' 