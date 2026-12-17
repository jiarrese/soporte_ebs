CREATE OR REPLACE PACKAGE BOLINF.xx_ar_gen_trx_pk AUTHID CURRENT_USER AS


-- -----------------------------------------------------------------------------
-- Variables Globales.
-- -----------------------------------------------------------------------------
  g_indent VARCHAR2(2000) := '';


/* $Header: XX_ARGENS_PK.sql 1.1 03/08/27 23:08:54 porting ship $ */

TYPE xx_trx_generados_rec_type IS RECORD (
            customer_trx_id                 NUMBER,
		ct_reference			varchar2(40),
		trx_date			date,
	    trx_number			   VARCHAR2(30)
);

PROCEDURE UPDATE_PAYSH (p_customer_trx_id       in      number);

-- R12 - Update de lines de impuesto
PROCEDURE update_zxlines (p_trx_type in varchar2, p_customer_trx_id	in	number);

TYPE xx_trx_gen_tbl_type IS TABLE OF xx_trx_generados_rec_type
        INDEX BY BINARY_INTEGER;

PROCEDURE DEPURAR ( errbuf             out varchar2 ,
                     retcode            out varchar2);

PROCEDURE BUILD_TRX_FROM_CONC (
                     errbuf             out varchar2 ,
                     retcode            out varchar2,
                     p_solo_valida      in      varchar2 default 'N',
                     p_depura           in      varchar2 default 'Y',
                     p_trx_date         in      varchar2 default null,
                     p_trx_sequence     in      varchar2 default null,
                     p_trx_number       in      varchar2 default null,
                     p_origen           in      varchar2 default null,
                     p_batch_source_name        in      varchar2 default null,
                     p_customer_ref     in      varchar2 default null)
;


PROCEDURE BUILD_TRX (p_solo_valida      in      varchar2 default 'N',
                     p_depura           in      varchar2 default 'Y',
                     p_trx_date         in      date default null,
                     p_salida_errores   in      varchar2 default 'DBMS',
                     p_trx_sequence     in      varchar2 default null,
                     p_trx_number       in      varchar2 default null,
                     p_origen           in      varchar2 default null,
                     p_batch_source_name        in      varchar2 default null,
                     p_customer_ref     in      varchar2 default null,
                     p_trx_generados    out     xx_trx_gen_tbl_type,
                     p_errmsg           in out  varchar2,
					 p_genera_dist      in      varchar2 default null)  --fgm
					 ;

PROCEDURE Depura_Repositorio  ( p_trx_sequence	in 	varchar)
;


PROCEDURE UPDATE_TRX_TYPE (
                        p_trx_type              in      varchar2,
                        p_cust_trx_type_id      in      number,
                        p_type                  in      varchar2)
;

FUNCTION Existen_Lineas_con_errores  (p_trx_sequence in number )
        return boolean
;
PROCEDURE Update_Datos_Tax (
                        p_ok_line        in      boolean,
                        p_row_id        in      ROWID,
			p_tax_code	in	varchar2,
			p_tax_id	in	number,
			p_tax_rate	in	number)
;

PROCEDURE Update_Datos_Lineas (p_ok_line        in      boolean,
			p_row_id		in	ROWID,
                        p_org_id                        in      number,
                        p_global_attribute_category     in      varchar2,
                        p_global_attribute2             in      varchar2,
                        p_global_attribute3             in      varchar2,
			p_description			in	varchar2,
                        p_inventory_item_id             in      number,
                        p_memo_line_id                  in      number,
			p_uom_code			in	varchar2,
			p_warehouse_id                  in      number,
                        p_tax_code                      in      varchar2,
                        p_tax_id                        in      number
                );

PROCEDURE Update_Datos_Cabecera  (p_trx_sequence        in      varchar2,
                                p_org_id                in      number,
                                p_estado_cab            in      varchar2,
                                p_cust_trx_type_id      in      number,
                                p_batch_Source_id       in      number,
                                p_term_id               IN      NUMBER,
				p_currency_code		in	varchar2,
                                p_bill_to_customer_id   in      number,
   				p_bill_to_address_id    in      number,
                                p_bill_to_site_use_id   in      number,
                                p_ship_to_customer_id   in      number,
   				p_ship_to_address_id    in      number,
                                p_ship_to_site_use_id   in      number,
                                p_salesrep_id           in      number)
;

PROCEDURE VALIDATE_TRX  (
		  p_trx_date              in date,
                p_trx_sequence  in varchar2,
                p_trx_number            in varchar2,
                p_origen                in      varchar2,
                p_customer_ref          in      varchar2,
                p_batch_source_name     in      varchar2,
                p_errmsg in out varchar2)
;

PROCEDURE       Update_Cabecera_Status
    	(p_trx_sequence  in      varchar, p_customer_trx_id in number,
	p_status        in      varchar);

Procedure  Handle_Error (p_first_error  in      out boolean,
                         p_ok  in out boolean,
			 p_errmsg in varchar2,
 			 p_valor1 in varchar2 default null,
                         p_valor2 in varchar2 default null,
                         p_valor3 in varchar2 default null,
                         p_valor4 in varchar2 default null,
                         p_valor5 in varchar2 default null)
;

Function Cbte_Unico(p_trx_sequence       in varchar2,
		p_errmsg		in out 	varchar2)
                return boolean;

Function Linea_Unica (p_trx_sequence    in varchar2,
                p_line_sequence in varchar2,
                p_errmsg                in out  varchar2)
                return boolean
;

end XX_AR_GEN_TRX_PK;
/