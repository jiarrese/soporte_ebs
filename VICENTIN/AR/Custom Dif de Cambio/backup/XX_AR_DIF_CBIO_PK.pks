CREATE OR REPLACE PACKAGE BOLINF.xx_ar_dif_cbio_pk AUTHID CURRENT_USER AS

FUNCTION aplica_factura_primero(p_batch_id           in   NUMBER)
RETURN VARCHAR2
;

Function Update_Batch (p_batch_id           in   number,
                p_customer_trx_id           in   number,
                p_attribute_customer_trx_id in   varchar2,
                p_errmsg                    out  varchar2)
                return boolean
;

FUNCTION Generar_Cab (  p_receivable_trx_id     in    number,
                        p_trx_type              in    varchar2,
                        p_bill_to_customer_id   in    number,
                        p_bill_to_site_use_id   in    number,
                        p_trx_sequence          out   number,
			                  p_org_name		          out 	varchar2,
                        p_errmsg                out   varchar2)
                        return boolean
;

-- 2020 - Concurso Vicentin -- determinar si el recibo es de accionista
FUNCTION Generar_Cab_Accionistas
                     (  p_receivable_trx_id     in    number,
                        p_trx_type              in    varchar2,
                        p_bill_to_customer_id   in    number,
                        p_bill_to_site_use_id   in    number,
                        p_fecha_aplic           IN    date,                     -- 22/05/2020 Emitir X
                        p_trx_sequence          out   number,
			                  p_org_name		          out 	varchar2,
                        p_errmsg                out   varchar2)
                        return BOOLEAN
;

FUNCTION AJUSTA_CBTE (p_trx_type	     in	   varchar2,
		              p_customer_trx_id  in    number,
					  p_orig             in    varchar2 default 'AR',  --FGM para que diferencie la actividad entre AP y AR
                      p_errmsg           out   varchar2) return boolean
;


-- 2020 - Concurso Vicentin -- determinar si el recibo es de accionista
FUNCTION AJUSTA_CBTE_ACCIONISTAS (p_trx_type	       in	   varchar2,
		                              p_customer_trx_id  in    number,
					                        p_orig             in    varchar2 default 'AR',  --FGM para que diferencie la actividad entre AP y AR
                                  p_fecha_aplic      in    date,                   -- 22/05/2020 Emitir X
                                  p_errmsg           out   varchar2) return boolean
;


FUNCTION Generar_Lineas_cae
                       (p_org_name     in      varchar2,
                        p_trx_sequence in      varchar2,
                        p_trx_line     in      out number,
                        p_batch_id     IN      NUMBER,   --p_inv_customer_trx_id   in      number,
			                  p_errmsg		   out	   varchar2)
			return boolean
;

FUNCTION Generar_Lineas_cae_por_tax
                       (p_org_name     IN      VARCHAR2,
                        p_trx_sequence IN      VARCHAR2,
                        p_trx_line     IN      OUT NUMBER,
                        p_batch_id     IN      NUMBER,
--                        p_condicion    IN      VARCHAR2,
			                  p_errmsg		   OUT	   VARCHAR2)
			return BOOLEAN
;


FUNCTION Generar_Lineas (p_org_name             in      varchar2,
                        p_trx_sequence          in      varchar2,
                        p_trx_line              in      out number,
                        p_inv_customer_trx_id   in      number,
                        p_monto_dif_cambio      in      number,
 			p_trx_number            in      varchar2,
                        p_Receipt_number        in      varchar2,
			p_errmsg		out	varchar2)
			return boolean
;

FUNCTION Get_Activity_DifC (p_tipo_trx          in      varchar2,
							p_orig              in      varchar2 default 'AR',  --FGM para que diferencie la actividad entre AP y AR
			                p_rec_act_id        out     number,
                            p_errmsg	        out	    varchar2)
                            return boolean
;

FUNCTION Get_Cust_Trx_Type_DifC (p_type in varchar2,
		p_cust_trx_type_id out number,
         	p_name	      out     varchar2,
         	p_tax_calc      out     varchar2,
		p_errmsg	out	varchar2)
		return boolean;


FUNCTION Get_Memo_DifC (p_memo_line_id	out	number,
			p_errmsg	out	varchar2)
			return boolean
;

FUNCTION Genera_ND_o_Nc (
			p_batch_id 		in	number,
      p_ar_aplica_fc  IN  VARCHAR2,
			p_error_out		in	varchar2,
			p_customer_Trx_id 	out	number,
			p_trx_number 		out	varchar,
			p_currency_code 	out	varchar,
			p_amount 		out	number,
			p_errmsg		out	varchar2)
			return boolean;

FUNCTION Aplica_Recibo (
                          p_cash_receipt_id             in     number
                        , p_applied_payment_schedule_id in     number
                        , p_amount_applied              in     number
                        , p_amount_applied_from         in     number
                      /*, p_trans_to_receipt_rate       in     number*/
                        , x_return_status                  out varchar2
                        , x_msg_count                      out number
                        , x_msg_data                       out varchar2
                        ) return boolean;

FUNCTION Desaplica_Recibo (
                          p_cash_receipt_id             in     number
                        , p_applied_payment_schedule_id in     number
                        , x_return_status                  out varchar2
                        , x_msg_count                      out number
                        , x_msg_data                       out varchar2
                        ) return boolean;


END XX_AR_DIF_CBIO_PK;
/