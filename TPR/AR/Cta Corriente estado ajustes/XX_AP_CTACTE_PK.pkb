CREATE OR REPLACE PACKAGE BODY BOLINF.xx_ap_ctacte_pk AS
/*XX_AP_CTACTES_PK.sql v 1.0 R12 */
-------------------------------------------------------------------
-- funcion que obtiene el saldo Hasta una fecha de un cliente
-- en Oracle Receivables.
-- se para como parametro el cliente_id
-- si la moneda es nula, no se retorna nada en el valor, ya que se
-- suman los saldos en moneda funcional solamente, caso contrario se
-- retornan ambos valores.
-- la fecha_hasta debe tener siempre valor.
-- Se leen sobre las tablas ALL, porque es una cuenta corriente unificada
-- para todas las organizaciones.
-- el tpo de saldo me indica si es por fecha de vencimiento o por fecha de trx.
-------------------------------------------------------------------------
Function Get_Saldo_AR (p_customer_id		in	number,
		       p_address_id		in	number,
		       p_tipo_saldo		in	varchar2,
		       p_customer_trx_id 	in 	number,
                       p_currency_code		in	varchar2,
                       p_fecha_hasta		in	date,
                       p_saldo_moneda		out	number,
                       p_saldo_funcional	out	number,
                       p_errmsg                 out     varchar2)
                      RETURN BOOLEAN
IS
v_saldo_moneda_ingresada	number;
v_saldo_moneda_funcional	number;
v_tot_moneda_ingresada	number;
v_tot_moneda_funcional	number;
v_site_use_id         	number;
v_rev			varchar2(10);

cursor c_cta_cte (p_tipo_saldo varchar2, p_site_use_id number) is
select
a.trx_number,
a.cash_Receipt_id,
a.payment_schedule_id,
a. amount_due_original  origen_moneda,
(a.amount_due_original * nvl (a.exchange_rate,1)) origen_funcional
from AR_PAYMENT_SCHEDULES_ALL a
WHERE
customer_id          = p_customer_id and
customer_site_use_id = nvl(p_site_use_id,customer_site_use_id) and
(
(p_tipo_SALDO = 'TRX' and trx_date <=  p_fecha_hasta )
or
(p_tipo_SALDO = 'VTO' and due_Date <=  p_fecha_hasta )
)
and
invoice_currency_code = nvl (p_currency_code, invoice_currency_code)
and
(p_customer_trx_id is null or a.customer_trx_id = p_customer_trx_id);

begin
	v_tot_moneda_ingresada := 0;
	v_tot_moneda_funcional := 0;

        IF p_address_id IS NOT NULL THEN
          BEGIN
            SELECT rsu.site_use_id
            INTO v_site_use_id
            FROM hz_cust_site_uses_all  rsu
            WHERE rsu.site_use_code        = 'BILL_TO'
            AND   rsu.cust_acct_site_id    = p_address_id;
          EXCEPTION
            WHEN OTHERS THEN
              p_errmsg := 'Error al obtener el site use BILL TO '||
                          'para el address_id: '|| p_address_id;
              RETURN FALSE;
          END;
        END IF;

	xx_debug_pk.debug ('XX_AP_CTACTE_PK.p_customer_id:' || p_customer_id);
	xx_debug_pk.debug ('XX_AP_CTACTE_PK.site id de ar :' || v_site_use_id);
	for r_cta  in c_cta_Cte (p_tipo_saldo, v_site_use_id) loop

		-- si es un recibo no tiene que estar revertido.
		v_Rev := 'N';
		if (r_cta.cash_receipt_id is not null) then
			Esta_Revertido (r_cta.cash_receipt_id, p_fecha_hasta, v_rev);
		end if;

		if (v_rev = 'N') then
			v_saldo_moneda_ingresada := r_cta.origen_moneda;
			v_saldo_moneda_funcional := r_cta.origen_funcional;

			Get_Saldo_Que_Le_Aplicaron (r_cta.payment_schedule_id,
                                p_fecha_hasta   ,
                                p_currency_code ,
                                v_saldo_moneda_ingresada  ,
                                v_saldo_moneda_funcional);

			Get_Saldo_Aplico (r_cta.payment_schedule_id,
                                p_fecha_hasta   ,
                                p_currency_code ,
                                v_saldo_moneda_ingresada  ,
                                v_saldo_moneda_funcional);

			Get_Saldo_Ajustado (r_cta.payment_schedule_id,
                                p_fecha_hasta   ,
                                v_saldo_moneda_ingresada  ,
                                v_saldo_moneda_funcional);

			v_tot_moneda_ingresada := v_tot_moneda_ingresada +
				v_saldo_moneda_ingresada;
			v_tot_moneda_funcional := v_tot_moneda_funcional +
				v_saldo_moneda_funcional;

			xx_debug_pk.debug ('saldo funcional del pay_sche_id:'
				|| r_cta.payment_schedule_id || ' es:' ||
				v_saldo_moneda_funcional);
		end if;
	end loop;

	if (p_currency_code is null) then
		p_saldo_moneda := null;
	else
		p_saldo_moneda := trunc (v_tot_moneda_ingresada,2);
	end if;

	p_saldo_funcional := trunc (v_tot_moneda_funcional,2);

	xx_debug_pk.debug ('ULTIMO.p_saldo_moneda:' ||  p_saldo_moneda);
	xx_debug_pk.debug ('ULTIMO.p_saldo_funcional:' ||  p_saldo_funcional);

        RETURN TRUE;

end;

-------------------------------------------------------------------------------------------------------
PROCEDURE Get_Saldo_Ajustado (p_payment_schedule_id in number,
			p_fecha_hasta		in	date,
			p_saldo_moneda		in out	number,
			p_saldo_funcional	in out	number)
IS
v_aux1 number;
v_aux2 number;
BEGIN
		v_aux1:=0;
		v_aux2:=0;

		-- recorro los ajustes que obtubo el comprobante.
		select sum (amount) , sum (amount * nvl (b.exchange_rate,1))
		into v_aux1, v_aux2
		from ar_adjustments_all a,
		     ar_payment_schedules_all b
		where
		a.payment_schedule_id = b.payment_schedule_id and
		a.payment_schedule_id = p_payment_schedule_id  and
		a.apply_date <= p_fecha_hasta and
		a.status = 'A';  -- 05/11/2026 solo ajustes aprobados (excluye rechazados/pendientes)

                p_saldo_moneda := p_saldo_moneda + nvl (v_aux1,0);
                p_saldo_funcional := p_saldo_funcional + nvl (v_aux2,0);

END;


----------------------------------------------------------------------------
-- Obtencion del saldo de los comprobantes que aplican a este
-- payment_shedule_id
-- por ejemplo los recibos que aplican a cada factura, o nc que aplican a fac.
----------------------------------------------------------------------------
PROCEDURE Get_Saldo_Aplico (p_payment_schedule_id in number,
				p_fecha_hasta	in		date,
				p_currency_code	in		varchar2,
				p_saldo_moneda	  in out	number,
				p_saldo_funcional in out	number
			)
IS
v_aux1 number;
v_aux2 number;
BEGIN

  -- recorro los comprobantes que aplicaro a el.
  -- por ejemplo recibos que aplicaron a facturas.
  -- por ejemplo nc que aplicaron a facturas.
  -- recibos que aplicaron a ncreditos.
  -- controla que la fecha de la aplicacion este dentro del rango.
  -- controla que la moneda del registro de aplicacion sea de la moneda.

	v_aux1:=0;
	v_aux2:=0;

	--recorro los comprobantes que este aplica. por ejemplo.
	-- las facturas que fueron aplicadas por este recibo.

	select sum (a.amount_applied), sum (a.acctd_amount_applied_from)
	into v_aux1, v_aux2
	from ar_receivable_Applications_All a, ar_payment_schedules_all b
	where
		a.applied_payment_schedule_id =  b.payment_schedule_id and
		a.payment_schedule_id = p_payment_schedule_id and
		a.display = 'Y' and
		a.status != 'ACC' and
		b.invoice_currency_code =
		nvl (p_currency_code, b.invoice_currency_code) and
		a.apply_date <= p_fecha_hasta;

	p_saldo_moneda    := p_saldo_moneda + nvl (v_aux1,0);
	p_saldo_funcional := p_saldo_funcional + nvl (v_aux2,0);
END;


-- recorrer los comprobantes que el aplico. por ejemplo facturas si es un rec.
--
PROCEDURE Get_Saldo_Que_Le_Aplicaron (
				p_payment_schedule_id in number,
				p_fecha_hasta	in		date,
				p_currency_code	in		varchar2,
				P_SALDo_moneda	  in out	number,
				p_saldo_funcional in out	number
			)
IS
v_aux1	number;
v_aux2	number;
BEGIN

	-- recorro los comprobantes que aplicaro a el.
	-- hago join con la paysch_id pero del recibo o nc para obtener la
	-- moneda.
	v_aux1:=0;
	v_aux2:=0;

	select sum (-1 * a.amount_applied), sum (-1 * a.acctd_amount_applied_to)
	into v_aux1, v_aux2
	from ar_receivable_Applications_All a, ar_payment_schedules_all b
	where   a.payment_schedule_id = b.payment_schedule_id and
		a.applied_payment_schedule_id = p_payment_schedule_id and
		a.display = 'Y' and
		a.status != 'ACC' and
		b.invoice_currency_code =
			nvl (p_currency_code, b.invoice_currency_code) and
		a.apply_date <= p_fecha_hasta;

	p_saldo_moneda    := p_saldo_moneda + nvl (v_aux1,0);
	p_saldo_funcional := p_saldo_funcional + nvl (v_aux2,0);

END;

------------------------------------------------------------
PROCEDURE Esta_Revertido (p_cash_receipt_id in number, p_fecha_hasta in date, p_rev 	out varchar2)
IS
BEGIN
	p_Rev := 'N';

	BEGIN
	SELECT 'Y'
	into p_rev
	from ar_cash_REceipts_all a
	where
	cash_receipt_id =p_cash_receipt_id and
	 --(status = 'REV' or status = 'STOP')  and
	 reversal_date is not null and
	 reversal_date <= p_fecha_hasta and
		a.cash_receipt_id in  (select b.cash_receipt_id from ar_cash_receipt_history_all b
			where a.cash_receipt_id = b.cash_receipt_id and
			b.status = 'REVERSED' and
			b.current_record_flag = 'Y' );

	Exception
		when others then
	 	p_rev := 'N';
	END;
END;

------------------------------------------------------------------------------------------------------
Procedure Get_Saldo_AR_FromConc (
			errbuf             out varchar2 ,
                     	retcode            out varchar2,
			p_customer_id		in	number,
			p_currency_code		in	varchar2,
			p_fecha_hasta		in	varchar2)
IS
p_saldo_moneda	number;
v_trx_date	date;
v_errmsg	varchar2(2000);
p_saldo_funcional	number;
BEGIN

 xx_msg_pk.set_output_mode (   'CONC_OUT');

   	v_trx_date := to_date(p_fecha_hasta,'RRRR/MM/DD HH24:MI:SS');

	IF NOT get_saldo_ar (p_customer_id, null, 'TRX', null, p_currency_code, v_trx_date,
		p_saldo_moneda, p_saldo_funcional, v_errmsg) THEN

	  xx_msg_pk.msg ('Error al obtener el Saldo de AR:' || v_errmsg);
          retcode:=1;
        END IF;

	xx_msg_pk.msg ('p_customer_id:' || p_customer_id);
	xx_msg_pk.msg ('p_currency_code:' || p_currency_code);
	xx_msg_pk.msg ('p_fecha_hasta:' || p_fecha_hasta);
	xx_msg_pk.msg ('Saldo en Moneda Ingresada:' || p_saldo_moneda);
	xx_msg_pk.msg ('Saldo en Moneda Funcional:' || p_saldo_funcional);

END;

-- ----------------------------------------------------------------------
-- Funcion para obtener el total de Transacciones
-- ----------------------------------------------------------------------
Function Get_Total_Trx (p_vendor_id             IN      NUMBER,
		        p_vendor_site_id        IN      NUMBER,
		        p_invoice_id		IN      NUMBER,
		        p_tipo_saldo		IN      VARCHAR2,
                        p_currency_code         IN      VARCHAR2,
                        p_fecha_hasta           IN      DATE,
                        p_total_trx             OUT     NUMBER,
                        p_total_trx_funcional   OUT     NUMBER,
                        p_errmsg                OUT     VARCHAR2)
                        RETURN BOOLEAN
IS
BEGIN
  BEGIN
    SELECT SUM(aps.gross_amount),
           SUM(aps.gross_amount * nvl(ai.exchange_rate,1))
      INTO p_total_trx,
           p_total_trx_funcional
      FROM ap_invoices_all ai,
           ap_invoices_all_dfv aid,
           ap_payment_schedules_all aps
     WHERE ai.invoice_id            = aps.invoice_id
       AND ai.rowid                 = aid.row_id
       AND ai.invoice_currency_code = nvl(p_currency_code,
                                          ai.invoice_currency_code)
       AND (
            (p_tipo_SALDO = 'TRX' AND ai.invoice_date <=  p_fecha_hasta )
             OR
            (p_tipo_SALDO = 'VTO' AND aps.due_Date    <=  p_fecha_hasta )
           )
       AND ai.invoice_id            = nvl(p_invoice_id, ai.invoice_id)
       AND ai.vendor_site_id        = nvl(p_vendor_site_id, ai.vendor_site_id)
       AND ai.vendor_id             = p_vendor_id;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      p_total_trx           := 0;
      p_total_trx_funcional := 0;
    WHEN OTHERS THEN
      p_errmsg :='Get_Total_Trx: Error: '||sqlerrm;
      RETURN FALSE;
  END;
  RETURN TRUE;
END Get_Total_Trx;

-- ----------------------------------------------------------------------
-- Funcion para obtener el total de Ordenes de Pago
-- ----------------------------------------------------------------------
FUNCTION Get_Total_OP (p_vendor_id             IN      NUMBER,
		       p_vendor_site_id        IN      NUMBER,
		       p_invoice_id	       IN      NUMBER,
                       p_currency_code         IN      VARCHAR2,
                       p_fecha_hasta           IN      DATE,
                       p_total_op              OUT     NUMBER,
                       p_total_op_funcional    OUT     NUMBER,
                       p_errmsg                OUT     VARCHAR2)
                       RETURN BOOLEAN
IS
BEGIN
  BEGIN
    SELECT sum(aip.amount),
           sum(aip.amount * nvl(ac.exchange_rate,1))
      INTO p_total_op,
           p_total_op_funcional
      FROM ap_checks_all ac,
	   ap_invoice_payments_all aip,
	   ap_invoices_all ai,
	   ap_invoices_all_dfv ai_dfv
     WHERE ac.check_id       = aip.check_id
       AND aip.invoice_id    = ai.invoice_id
       AND ai.rowid          = ai_dfv.row_id
       AND ac.check_date    <= p_fecha_hasta
       AND ac.currency_code  = nvl(p_currency_code,ac.currency_code)
       AND ai.invoice_id     = nvl(p_invoice_id, ai.invoice_id)
       AND ai.vendor_site_id = nvl(p_vendor_site_id, ai.vendor_site_id)
       AND ac.vendor_id      = p_vendor_id;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      p_total_op            := 0;
      p_total_op_funcional  := 0;
    WHEN OTHERS THEN
      p_errmsg :='Get_Total_OP: Error: '||sqlerrm;
      RETURN FALSE;
  END;
  RETURN TRUE;
END Get_Total_OP;

-- ----------------------------------------------------------------------
-- Funcion para obtener el total de Retenciones
-- ----------------------------------------------------------------------
FUNCTION Get_Total_AWT(p_vendor_id             IN      NUMBER,
		       p_vendor_site_id        IN      NUMBER,
		       p_invoice_id	       IN      NUMBER,
                       p_currency_code         IN      VARCHAR2,
                       p_fecha_hasta           IN      DATE,
                       p_total_awt             OUT     NUMBER,
                       p_total_awt_funcional   OUT     NUMBER,
                       p_errmsg                OUT     VARCHAR2)
                       RETURN BOOLEAN
IS
BEGIN
  BEGIN
    SELECT sum(aid.amount),
           sum(aid.amount * nvl(ai.exchange_rate,1))
      INTO p_total_awt,
           p_total_awt_funcional
      FROM ap_invoices_all ai,
           ap_invoices_all_dfv  ai_dfv,
           ap_invoice_distributions_all aid
     WHERE ai.invoice_id             = aid.invoice_id
       AND ai.rowid                  = ai_dfv.row_id
       AND ai.vendor_id              = p_vendor_id
       AND ai.vendor_site_id         = nvl(p_vendor_site_id, ai.vendor_site_id)
       AND aid.accounting_date      <= p_fecha_hasta
       AND ai.invoice_currency_code  = nvl(p_currency_code,
                                          ai.invoice_currency_code)
       AND ai.invoice_id             = nvl(p_invoice_id, ai.invoice_id)
       AND aid.line_type_lookup_code = 'AWT';
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      p_total_awt           := 0;
      p_total_awt_funcional := 0;
    WHEN OTHERS THEN
      p_errmsg :='Get_Total_AWT: Error: '||sqlerrm;
      RETURN FALSE;
  END;
  RETURN TRUE;
END Get_Total_AWT;

-------------------------------------------------------------------------
-- Funcion Get_Saldo_AP obtiene el saldo Hasta una fecha de un proveedor
-- en Oracle Payables.
-- se pasa como parametro el vendor_id
-- si la moneda es nula, no se retorna nada en el valor, ya que se
-- suman los saldos en moneda funcional solamente, caso contrario se
-- retornan ambos valores.
-- la fecha_hasta debe tener siempre valor.
-- Se leen sobre las tablas ALL, porque es una cuenta corriente unificada
-- para todas las organizaciones.
-------------------------------------------------------------------------
FUNCTION Get_Saldo_AP (p_vendor_id              IN    NUMBER,
                       p_vendor_site_id         IN    NUMBER,
		       p_tipo_saldo		IN    VARCHAR2,
		       p_invoice_id		IN    NUMBER,
                       p_currency_code          IN    VARCHAR2,
                       p_fecha_hasta            IN    DATE,
                       p_saldo_moneda           OUT   NUMBER,
                       p_saldo_funcional        OUT   NUMBER,
                       p_errmsg                 OUT   VARCHAR2)
                RETURN BOOLEAN
IS
v_total_trx               number;
v_total_trx_funcional     number;
v_total_op                number;
v_total_op_funcional      number;
v_total_awt               number;
v_total_awt_funcional     number;
v_saldo                   number;
v_saldo_funcional         number;
v_vendor_type             ap_suppliers.vendor_type_lookup_code%type;
v_errmsg                  varchar2(2000);

CURSOR c_prod(p_corr_vendor_id NUMBER, p_corr_vendor_site_id NUMBER) IS
SELECT pvsp.vendor_id,
       pvsp.vendor_site_id
  FROM ap_suppliers pvc,
       ap_supplier_sites_all pvsc,
       ap_supplier_sites_all pvsp,
       po_vendor_sites_all_dfv pvsdp
 WHERE pvc.vendor_id             = p_corr_vendor_id
   AND pvsc.vendor_site_id       = p_corr_vendor_site_id
   AND pvsp.rowid                = pvsdp.row_id
   AND pvc.vendor_id             = pvsc.vendor_id
   AND pvsdp.xx_ap_site_corredor = pvsc.vendor_site_id;

BEGIN

  --
  -- Obtengo el total de transacciones para el proveedor
  -- con los parametros ingresados
  --
  IF NOT Get_Total_TRX(p_vendor_id,
                       p_vendor_site_id,
                       p_invoice_id,
		       p_tipo_saldo,
                       p_currency_code,
                       p_fecha_hasta,
                       v_total_trx,
                       v_total_trx_funcional,
                       v_errmsg) THEN
    p_errmsg := v_errmsg;
    RETURN FALSE;
  END IF;

xx_debug_pk.debug ('v_total_trx:' || v_total_trx);
xx_debug_pk.debug ('v_total_trxfunc:' || v_total_trx_funcional);

  --
  -- Obtengo el total de Ordenes de Pago para el proveedor
  -- con los parametros ingresados
  --
  IF NOT Get_Total_OP(p_vendor_id,
                      p_vendor_site_id,
                      p_invoice_id,
                      p_currency_code,
                      p_fecha_hasta,
                      v_total_op,
                      v_total_op_funcional,
                      v_errmsg) THEN
    p_errmsg := v_errmsg;
    RETURN FALSE;
  END IF;
xx_debug_pk.debug ('op:' || v_total_op);
xx_debug_pk.debug ('op funcion:' || v_total_op_funcional);

  --
  -- Obtengo el total de Retenciones para el proveedor
  -- con los parametros ingresados
  --
  IF NOT Get_Total_AWT(p_vendor_id,
                       p_vendor_site_id,
                       p_invoice_id,
                       p_currency_code,
                       p_fecha_hasta,
                       v_total_awt,
                       v_total_awt_funcional,
                       v_errmsg) THEN
    p_errmsg := v_errmsg;
    RETURN FALSE;
  END IF;

xx_debug_pk.debug ('awt:' || v_total_awt);
xx_debug_pk.debug ('awt funcional:' || v_total_awt_funcional);

  --
  -- Calculo el saldo en moneda origen y funcional
  --
  v_saldo           := nvl (v_total_trx,0) - nvl (v_total_op,0) + nvl (v_total_awt,0);
  v_saldo_funcional := nvl (v_total_trx_funcional,0) - nvl (v_total_op_funcional,0) +
                       nvl (v_total_awt_funcional,0);

xx_debug_pk.debug ('saldo:' || v_saldo);
xx_debug_pk.debug ('saldo  funcional:' || v_saldo_funcional);
  --
  -- Si el proveedor es Corredor, obtengo el saldo de los productores asociados
  --
  BEGIN

    SELECT vendor_type_lookup_code
      INTO v_vendor_type
      FROM ap_suppliers pv
     WHERE pv.vendor_id = p_vendor_id;
  EXCEPTION
    WHEN OTHERS THEN
      p_errmsg := 'Get_Saldo_AP: Error al obtener tipo de proveedor para '||
                  'Vendor_id: '||p_vendor_id||
                  ' Error: '||sqlerrm;
  END;

xx_debug_pk.debug ('v_vendor type:' || v_vendor_type);

  IF v_vendor_type = 'CORREDOR' THEN

    --
    -- Recorro todos los Productores asociados al Corredor y obtengo los totales
    --
    FOR r_prod in c_prod(p_vendor_id, p_vendor_site_id) LOOP

      v_total_trx           :=0;
      v_total_trx_funcional :=0;
      v_total_op            :=0;
      v_total_op_funcional  :=0;
      v_total_awt           :=0;
      v_total_awt_funcional :=0;

      --
      -- Obtengo el total de transacciones para el proveedor
      -- con los parametros ingresados
      --
      IF NOT Get_Total_TRX(r_prod.vendor_id,
                           r_prod.vendor_site_id,
		           p_invoice_id,
		           p_tipo_saldo,
                           p_currency_code,
                           p_fecha_hasta,
                           v_total_trx,
                           v_total_trx_funcional,
                           v_errmsg) THEN
        p_errmsg := v_errmsg;
        RETURN FALSE;
      END IF;

      --
      -- Obtengo el total de Ordenes de Pago para el proveedor
      -- con los parametros ingresados
      --
      IF NOT Get_Total_OP(r_prod.vendor_id,
                          r_prod.vendor_site_id,
                          p_invoice_id,
                          p_currency_code,
                          p_fecha_hasta,
                          v_total_op,
                          v_total_op_funcional,
                          v_errmsg) THEN
        p_errmsg := v_errmsg;
        RETURN FALSE;
      END IF;

      --
      -- Obtengo el total de Retenciones para el proveedor
      -- con los parametros ingresados
      --
      IF NOT Get_Total_AWT(r_prod.vendor_id,
                           r_prod.vendor_site_id,
                           p_invoice_id,
                           p_currency_code,
                           p_fecha_hasta,
                           v_total_awt,
                           v_total_awt_funcional,
                           v_errmsg) THEN
        p_errmsg := v_errmsg;
        RETURN FALSE;
      END IF;

      --
      -- Calculo el saldo en moneda origen y funcional
      --
      v_saldo           := v_saldo + v_total_trx - v_total_op + v_total_awt;
      v_saldo_funcional := v_saldo_funcional + v_total_trx_funcional -
                           v_total_op_funcional + v_total_awt_funcional;

    END LOOP;
  END IF;

  --
  -- Paso el saldo como parametro
  --
  IF p_currency_code IS NULL THEN
    p_saldo_moneda := 0;
  ELSE
    p_saldo_moneda := v_saldo;
  END IF;

  p_saldo_funcional := v_saldo_funcional;

  RETURN TRUE;

END Get_Saldo_AP;

-------------------------------------------------------------------------
-- Funcion Get_Saldo_Inicial obtiene el saldo Hasta una fecha de un
-- proveedor/cliente tanto en AP como en AR.
-- si la moneda es nula, no se retorna nada en el valor, ya que se
-- suman los saldos en moneda funcional solamente, caso contrario se
-- retornan ambos valores.
-- la fecha_hasta debe tener siempre valor.
-- Los saldos los busca por cliente/proveedor o cliente/proveedor y sucursal del proveedor
-- ambmas sucursales se relacionan mediante los campos LOCATION de la tabla RA_SITE_USES y el campo
-- VENDOR_SITE_CODE de la tala PO_VENDOR_SITES
-------------------------------------------------------------------------
FUNCTION Get_Saldo_Inicial (p_vendor_id              IN    NUMBER,
                            p_customer_id            IN    NUMBER,
                            p_address_id	     IN    NUMBER,
                            p_site_code	             IN    VARCHAR2,
			    p_tipo_saldo	     IN    VARCHAR2,
                            p_currency_code          IN    VARCHAR2,
                            p_fecha_hasta            IN    DATE,
                            p_saldo_moneda           OUT   NUMBER,
                            p_saldo_funcional        OUT   NUMBER,
                            p_errmsg                 OUT   VARCHAR2)
                RETURN BOOLEAN
IS
v_saldo_ap                   number;
v_saldo_funcional_ap         number;
v_saldo_ar                   number;
v_saldo_funcional_ar         number;
v_vendor_site_id             number;
v_errmsg                     varchar2(2000);
v_vendor_id		     number;

BEGIN

	xx_debug_pk.debug ('XX_AP_CTACTE_PK.Get_Saldo_Inicial. +' );

    v_vendor_id := p_vendor_id;

    IF p_site_code IS NOT NULL THEN -- si le mando la sucursal de AR para buscar saldo, obtengo la de AP
    --
    -- Obtengo el vendor_site_id correspondiente al site_code
    --
    BEGIN
      SELECT vendor_site_id
        INTO v_vendor_site_id
        FROM ap_supplier_sites_all
       WHERE vendor_site_code = p_site_code  and vendor_id = p_vendor_id;
    EXCEPTION
      WHEN OTHERS THEN
        p_errmsg := 'Warning.No existe una sucursal en AP, relacionada con la sucursal en AR (' || p_site_code || ')'
		|| SQLERRM;
	v_vendor_id := null;
	xx_msg_pk.warn (p_errmsg);
    END;

  END IF;

  IF v_vendor_id IS NOT NULL THEN
    --
    -- Obtengo el saldo para el proveedor
    -- con los parametros ingresados
    --
    IF NOT Get_Saldo_AP(v_vendor_id,
                        v_vendor_site_id,
		        p_tipo_saldo,        -- tipo de saldo.
		        null,                --p_invoice_id
                        p_currency_code,
                        p_fecha_hasta,
                        v_saldo_ap,
                        v_saldo_funcional_ap,
                        v_errmsg) THEN
      p_errmsg := v_errmsg;
      xx_debug_pk.debug ('p_errmsg:' || p_errmsg);
      RETURN FALSE;
    END IF;

	xx_debug_pk.debug ('XX_AP_CTACTE_PK.saldo ap:' || v_saldo_ap);
	xx_Debug_pk.debug ('XX_AP_CTACTE_PK.saldo ap funcion:' || v_saldo_funcional_ap);
  END IF;

-- los saldos Iniciales de AP, los coloco en signo cambiado porque RESSTAN en la cuenta corriente.
   v_saldo_ap := v_saldo_ap * -1;
   v_saldo_funcional_ap := v_saldo_funcional_ap * -1;

  --
  -- Obtengo el saldo para el cliente
  -- con los parametros ingresados
  --
  IF NOT Get_Saldo_AR(p_customer_id,
                      p_address_id,
		      p_tipo_saldo,
		      null,
                      p_currency_code,
                      p_fecha_hasta,
                      v_saldo_ar,
                      v_saldo_funcional_ar,
                      v_errmsg) THEN
    p_errmsg := v_errmsg;
    RETURN FALSE;
  END IF;

	xx_debug_pk.debug ('XX_AP_CTACTE_PK.saldo ar:' || v_saldo_ar);
	xx_debug_pk.debug ('XX_AP_CTACTE_PK.saldo funcional ar:' || v_saldo_funcional_ar);

  --
  -- Calculo el saldo en moneda origen y funcional
  --
  p_saldo_moneda    := nvl (v_saldo_ap,0) + nvl (v_saldo_ar,0);
  p_saldo_funcional := nvl (v_saldo_funcional_ap,0) + nvl (v_saldo_funcional_ar,0);

	xx_debug_pk.debug ('XX_AP_CTACTE_PK.total P_SALDO MONEDA:' || p_saldo_moneda);
	xx_debug_pk.debug ('XX_AP_CTACTE_PK.P_SALDO Funcional:' || p_saldo_funcional);

  RETURN TRUE;

END Get_Saldo_Inicial;


-------------------------------------------------------------------------
-- Funcion Get_Vendor__id obtiene el id del proveedor
-- dado un jzz_fiscal code de AR
-------------------------------------------------------------------------
Procedure  Get_Vendor_id (p_cuit	          in      varchar2,
			  p_vendor_id             out     number,
			  p_errmsg                out     varchar2)
IS
BEGIN
  --
  -- Obtengo el Vendor_id si existe
  --

  BEGIN
    SELECT pv.vendor_id
      INTO p_vendor_id
      FROM ap_suppliers pv
     WHERE segment1 = p_cuit ;


  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      NULL;
    WHEN OTHERS THEN
      p_errmsg := 'Get_Vendor_id, Error al obtener el Vendor_id segun orig_syste_reference: '||
                  sqlerrm;
  END;
END ;

-------------------------------------------------------------------------
-- Funcion Get_Vendor_Customer_id obtiene el id del Cliente y/o
-- del Proveedor dado un Numero de CUIT
-------------------------------------------------------------------------
Function  Get_Vendor_Customer_id (p_cuit_number           in      varchar2,
                                  p_vendor_id             out     number,
                                  p_customer_id           out     number,
                                  p_errmsg                out     varchar2)
                                  RETURN BOOLEAN
IS
BEGIN
  --
  -- Obtengo el Vendor_id si existe
  --
  BEGIN
    SELECT pv.vendor_id
      INTO p_vendor_id
      FROM ap_suppliers pv
     WHERE pv.segment1 = p_cuit_number;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      NULL;
    WHEN OTHERS THEN
      p_errmsg := 'Get_Vendor_Customer_id, Error al obtener el Vendor_id: '||
                  sqlerrm;
  END;

  --
  -- Obtengo el Customer_id si existe
  --
  BEGIN
    SELECT hca.cust_account_id
    INTO p_customer_id
    FROM hz_parties  hp
        ,hz_cust_accounts hca
    WHERE hca.party_id = hp.party_id
    AND   hca.orig_system_reference = p_cuit_number;

  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      NULL;
    WHEN OTHERS THEN
      p_errmsg := 'Get_Vendor_Customer_id, Error al obtener el Customer_id: '||
                  sqlerrm;
  END;


   return true;
END Get_Vendor_Customer_id;

FUNCTION get_ap_amount_remaining ( p_invoice_id     IN     NUMBER
                                 ) RETURN NUMBER
IS

  l_amount_remaining   NUMBER:= 0;

BEGIN

   SELECT sum(nvl(amount_remaining,0))
     INTO l_amount_remaining
     FROM ap_payment_schedules_all
    WHERE invoice_id = p_invoice_id ;

   RETURN(l_amount_remaining);

EXCEPTION
     WHEN no_data_found THEN
          RETURN(l_amount_remaining);
     WHEN others THEN
          RETURN(l_amount_remaining);
END get_ap_amount_remaining;





FUNCTION Es_Documento_Interno ( p_check_id in number)
                        RETURN varchar2 IS
  v_interno varchar2(1):='N';
v_campo	varchar2(200);
v_statement varchar2(500);
v_msg	varchar2(500);
BEGIN
  BEGIN


	Select 'Y'
	into v_interno
	from ap_invoice_lines_all
	WHERE attribute1 = to_char (P_CHECK_ID);

  RETURN v_interno;

  EXCEPTION
     WHEN no_data_found THEN
          RETURN 'N';
     WHEN too_many_rows THEN
          RETURN 'Y';
     WHEN others THEN
          RETURN 'N';
  END;
END Es_Documento_Interno;
--
-- Agregado por VRizzo para ser utilizado desde el form de Consulta
-- de Cuenta Corriente Unificada.
--
 FUNCTION get_saldo_inicial_conv ( p_cuit              IN VARCHAR2
                                 , p_fecha_hasta       IN DATE
                                 , p_currency_code     IN VARCHAR2
                                 , p_org_id            IN NUMBER
                                 , p_customer_id       IN NUMBER
                                 , p_vendor_id         IN NUMBER
                                 , p_corredor_id       IN NUMBER
                                 , p_pendiente_flag    IN VARCHAR2
                                 , p_documento_interno IN VARCHAR2
                                 , p_concurso_flag     IN VARCHAR2
                                 , p_site              IN VARCHAR2
                                 , x_saldo_final       OUT NUMBER
                                 , x_errmsg            OUT VARCHAR2
                                 ) RETURN BOOLEAN
 IS

  lv_ar_security_flag       VARCHAR2(1);
  lv_ar_seguridad_planta    VARCHAR2(150);
  lv_planta                 VARCHAR2(150);

  lv_moneda_funcional       VARCHAR2(15);
  lv_conversion_type        VARCHAR2(30);
  lv_tot_converted_amount   NUMBER := 0;
  lv_converted_Amount       NUMBER := 0;

  lv_errmsg                 VARCHAR2(500);

  CURSOR cur_saldo ( p_ar_security_flag     IN VARCHAR2
                   , p_ar_seguridad_planta  IN VARCHAR2
                   , p_planta               IN VARCHAR2 ) IS
   SELECT source
        , cuit_type
        , trx_type
        , trx_number
        , trx_date
        , currency_code
        , currency_code_aplic
        , amount
        , acctd_amount
        , amount_due_remaining
        , acctd_amount_due_remaining
        , exchange_rate
        , exchange_rate_aplic
     FROM xx_ar_cuit_tmp  xaaccu
    WHERE 1=1
      AND xaaccu.site = nvl(p_site,xaaccu.site)
      AND (
           ( p_CUSTOMER_ID is NOT NULL
  	   AND cuit = nvl(p_cuit,cuit) )
	    or ( p_vendor_id is NOT NULL
       AND EXISTS (SELECT 1
                     FROM ap_supplier_sites_all pvs,
                          po_vendor_sites_all_dfv pvsd
                    WHERE pvs.rowid                = pvsd.row_id
                      AND pvs.vendor_site_id       = xaaccu.site_id
                      AND pvsd.xx_ap_site_corredor IS NULL)
       AND xaaccu.cuit_id = p_vendor_id
/* VRizzo: Inicio de Modificacion (07-OCT-2005) */
       AND cuit = nvl(p_cuit,cuit)
/* VRizzo: Fin de Modificacion (07-OCT-2005) */
                )
        or ( p_corredor_id is NOT NULL
      AND ( EXISTS ( SELECT 1
                       FROM ap_suppliers pv
                      WHERE pv.vendor_type_lookup_code = 'CORREDOR'
                        AND pv.vendor_id = xaaccu.cuit_id
                        AND xaaccu.cuit_id = p_corredor_id)
        OR EXISTS ( SELECT 1
                      FROM ap_suppliers pvc,
                           ap_suppliers pvp,
                           ap_supplier_sites_all pvsc,
                           ap_supplier_sites_all pvsp,
                           po_vendor_sites_all_dfv pvsdp
                     WHERE xaaccu.cuit_id       = pvp.vendor_id
                       AND xaaccu.site_id  = pvsp.vendor_site_id
                       AND pvp.vendor_type_lookup_code   IN ('PRODUCTOR','ACOPIADOR')
                       AND pvp.vendor_id                 = pvsp.vendor_id
                       AND pvsdp.row_id                  = pvsp.rowid
                       AND pvsdp.xx_ap_site_corredor     = pvsc.vendor_site_id
                       AND pvsc.vendor_id                = pvc.vendor_id
                       AND pvc.vendor_type_lookup_code   = 'CORREDOR'
                       AND pvc.vendor_id                 = p_corredor_id )
           )
         )
       )
      AND ( ( nvl(p_pendiente_flag,'N') = 'Y' AND
              xaaccu.AMOUNT_DUE_REMAINING != 0 )
         OR ( nvl(p_pendiente_flag,'N') = 'N' )
		      )
      AND ( ( nvl(p_documento_interno,'N') = 'N' AND
              xaaccu.DOCUMENTO_INTERNO = 'N' )
         OR ( nvl(p_documento_interno,'N') = 'Y' )
		      )
      AND ( ( Nvl(p_concurso_flag,'N') = 'N' AND Decode(SubStr(xaaccu.SITE,1,1),'C',0,1) = 1 ) OR ( Nvl(p_concurso_flag,'N') = 'Y' AND  Decode(SubStr(xaaccu.SITE,1,1),'C',0,1) = 0 ) )  --Fit0
      AND trx_date < p_fecha_hasta
      /* between nvl(p_fecha_desde,trx_date)
                       and nvl(p_fecha_hasta,trx_date)  */
      /* VRizzo: Inicio de Modificacion (03-FEB-06) */
    --AND currency_code = nvl(p_currency_code,currency_code)
      AND (  p_currency_code is NULL  OR
           ( p_currency_code IS NOT NULL AND
            (( xaaccu.currency_code = nvl(p_currency_code,xaaccu.currency_code)
           AND xaaccu.trx_type != 'LOTE' )
           OR ( xaaccu.trx_type = 'LOTE' AND
                xaaccu.currency_code_aplic =
                                nvl(p_currency_code,xaaccu.currency_code_aplic)
              ))))
      /* VRizzo: Fin de Modificacion (03-FEB-06) */
  --  AND org_id = nvl(p_org_id,org_id) ;
      AND (
           ( p_org_id is NOT NULL
           AND org_id = p_org_id
           AND ( planta = 'ALL'
              OR nvl(lv_ar_security_flag,'Y') = 'N'
              OR nvl(lv_ar_seguridad_planta,'X') = 'ALL'
              OR planta = nvl(lv_planta,-1)
	             )
	         )
       OR ( p_org_id is NULL
        AND org_id = org_id )
          ) ;

 BEGIN

   lv_ar_security_flag    := fnd_profile.value('XX_AR_SECURITY_FLAG');
   lv_ar_seguridad_planta := fnd_profile.value('XX_AR_SEGURIDAD_PLANTA');
   lv_planta              := fnd_profile.value('XX_AR_PLANTA');


   xx_debug_pk.debug ('+ get_saldo_inicial_conv.p_customer_id: ' ||
                       p_customer_id || ' p_vendor_id:'|| p_vendor_id ||
		      ' p_corredor_id:' || p_corredor_id);


   IF NOT XX_AP_CTACTE_PK.get_moneda_funcional ( lv_moneda_funcional
                                               , x_errmsg
                                               ) THEN
      RETURN(FALSE);
   END IF;

   IF NOT XX_AP_CTACTE_PK.get_conversion_type ( lv_conversion_type
                                              , x_errmsg
                                              ) THEN
      RETURN(FALSE);
   END IF;

   FOR c_saldo IN cur_saldo ( lv_ar_security_flag
                            , lv_ar_seguridad_planta
                            , lv_planta ) LOOP

      lv_converted_amount := 0;

      IF (c_saldo.source = 'AR' AND c_saldo.trx_type = 'LOTE' ) THEN

         -- **************************************
         -- * Moneda del LOTE = Moneda Funcional *
         -- **************************************
         IF ( c_saldo.currency_code = lv_moneda_funcional ) THEN

            IF ( nvl(p_pendiente_flag,'N') = 'Y' ) THEN
                 lv_converted_amount := c_saldo.acctd_amount_due_remaining;
            ELSE --> Entre Fechas
                 lv_converted_amount := c_saldo.AMOUNT;
            END IF; --> FIN de Solo Pendientes

         ELSE -->  Moneda Lote = Moneda Extranjera

            -- ***************************************
            -- * Moneda del LOTE = Moneda Extranjera *
            -- ***************************************
            --
            IF ( nvl(p_pendiente_flag,'N') = 'Y' ) THEN

              IF ( NVL(c_saldo.currency_code_aplic
                      ,c_saldo.currency_code) = lv_moneda_funcional ) THEN

                 -- ****************************
             	 -- * Analizo si es Accionista *
             	 -- ****************************
-- 14/04/2020 Concurso ACCIONISTAS
--       	         IF (c_saldo.cuit_type in ('ACCIONISTA','ACCIONISTAS')) THEN
       	         IF (c_saldo.cuit_type in ('ACCIONISTA','ACCIONISTAS') AND FND_PROFILE.VALUE('ORG_ID')<>2164) THEN
      	             IF NOT XX_AP_CTACTE_PK.convert_amount
                                           ( c_saldo.currency_code
                                           , lv_moneda_funcional
                                           , c_saldo.trx_date
                                           , lv_conversion_type
                                           , c_saldo.amount_due_remaining
                                           , lv_converted_amount
                                           , lv_errmsg
                                           ) THEN
                        lv_converted_amount := 0;
      	              END IF;

     	         ELSE
              	      lv_converted_amount := c_saldo.amount_due_remaining *
                                 nvl(c_saldo.exchange_rate_aplic,1);
     	         END IF; --> FIN de Accionistas

              ELSE
              	  lv_converted_amount := c_saldo.acctd_amount_due_remaining ;
              END IF; --> FIN de Moneda de Aplicacion = Moneda Funcional

            ELSE
               -- ****************
               -- * Entre Fechas *
               -- ****************
               IF ( NVL(c_saldo.currency_code_aplic
                       ,c_saldo.currency_code) = lv_moneda_funcional ) THEN

                  -- ****************************
             	  -- * Analizo si es Accionista *
             	  -- ****************************
-- 14/04/2020 Concurso ACCIONISTAS
--       	          IF (c_saldo.cuit_type in ('ACCIONISTA','ACCIONISTAS')) THEN
       	          IF (c_saldo.cuit_type in ('ACCIONISTA','ACCIONISTAS') AND FND_PROFILE.VALUE('ORG_ID')<>2164) THEN
       	             IF NOT XX_AP_CTACTE_PK.convert_amount
                                           ( lv_moneda_funcional
                                           , c_saldo.currency_code
                                           , c_saldo.trx_date
                                           , lv_conversion_type
                                           , c_saldo.AMOUNT
                                           , lv_converted_amount
                                           , lv_errmsg
                                           ) THEN
                         lv_converted_amount := 0;
       	             END IF;

     	          ELSE
             	     lv_converted_amount := c_saldo.AMOUNT *
                                            nvl(c_saldo.exchange_rate_aplic,1);
     	          END IF; --> FIN de Accionistas

               ELSE
                  lv_converted_amount := c_saldo.acctd_amount;
               END IF; --> FIN de Moneda de Aplicacion = Moneda Funcional

            END IF; --> FIN de Solo Pendientes

         END IF ; --> FIN de c_saldo.currency_code = lv_moneda_funcional

      ELSE

        -- *****************************************
        -- * NO ES UN LOTE -> NO IMPORTA EL ORIGEN *
        -- *****************************************

        -- Moneda de TRX = Moneda Funcional
        -- ================================
        IF ( c_saldo.currency_code = lv_moneda_funcional ) THEN
      	   IF ( nvl(p_pendiente_flag,'N') = 'Y' ) THEN
                lv_converted_amount := c_saldo.acctd_amount_due_remaining ;
           ELSE
                lv_converted_amount := c_saldo.amount ;
           END IF;
        ELSE
          -- *************************************
          -- * Moneda de TRX = Moneda Extranjera *
          -- *************************************
       	  IF ( nvl(p_pendiente_flag,'N') = 'Y' ) THEN
-- 14/04/2020 Concurso ACCIONISTAS
--            IF (c_saldo.cuit_type in ('ACCIONISTA','ACCIONISTAS')) THEN
            IF (c_saldo.cuit_type in ('ACCIONISTA','ACCIONISTAS') AND FND_PROFILE.VALUE('ORG_ID')<>2164) THEN
                --29/11/2011 LEO agrego esta condicion para los casos de accionistas con comprobantes en moneda diferente de PES y USD
                IF c_saldo.currency_code<>'USD' THEN
                    lv_converted_amount := c_saldo.amount_due_remaining * nvl(c_saldo.exchange_rate,1);

                ELSE
                  IF NOT XX_AP_CTACTE_PK.convert_amount
                                     ( c_saldo.currency_code
                                     , lv_moneda_funcional
                                     , c_saldo.trx_date
                                     , lv_conversion_type
                                     , c_saldo.amount_due_remaining
                                     , lv_converted_amount
                                     , lv_errmsg
                                     ) THEN
                   lv_converted_amount := 0;
           	      END IF;
                END IF;
     	      ELSE
               lv_converted_amount := c_saldo.acctd_amount_due_remaining ;
            END IF; --> FIN de Accionistas
          ELSE
            -- Entre Fechas
            -- ============
            -- ****************************
            -- * Analizo si es Accionista *
            -- ****************************
-- 14/04/2020 Concurso ACCIONISTAS
--            IF ( c_saldo.cuit_type in ('ACCIONISTA','ACCIONISTAS') ) THEN
            IF ( c_saldo.cuit_type in ('ACCIONISTA','ACCIONISTAS') AND FND_PROFILE.VALUE('ORG_ID')<>2164) THEN

                --29/11/2011 LEO agrego esta condicion para los casos de accionistas con comprobantes en moneda diferente de PES y USD
                IF c_saldo.currency_code<>'USD' THEN
                    lv_converted_amount := c_saldo.AMOUNT * nvl(c_saldo.exchange_rate,1);

                ELSE
       	          IF NOT XX_AP_CTACTE_PK.convert_amount
                                     ( c_saldo.currency_code
                                     , lv_moneda_funcional
                                     , c_saldo.trx_date
                                     , lv_conversion_type
                                     , c_saldo.AMOUNT
                                     , lv_converted_amount
                                     , lv_errmsg
                                     ) THEN
                    lv_converted_amount := 0;
       	          END IF;
                END IF;

            ELSE
               lv_converted_amount := c_saldo.acctd_amount ;
            END IF; --> FIN de Accionistas
          END IF; --> FIN de Solo Pendientes
        END IF; --> FIN c_saldo.currency_code = lv_moneda_funcional
      END IF; --> FIN de source = 'AR'
      lv_tot_converted_amount := lv_tot_converted_amount + lv_converted_amount;
   END LOOP;
   x_saldo_final := lv_tot_converted_amount;
   xx_debug_pk.debug ('- get_saldo_inicial_conv ' );
   RETURN(TRUE);

 EXCEPTION
      WHEN others THEN
           x_errmsg := 'Error al recuperar el saldo Final convertido';
           xx_debug_pk.debug ('- get_saldo_inicial_conv ' || x_errmsg);
           return(FALSE);
 END get_saldo_inicial_conv ;

 FUNCTION get_saldo_final_conv ( p_cuit              IN     VARCHAR2
                               , p_fecha_desde       IN     DATE
                               , p_fecha_hasta       IN     DATE
                               , p_currency_code     IN     VARCHAR2
                               , p_org_id            IN     NUMBER
                               , p_customer_id       IN     NUMBER
                               , p_vendor_id         IN     NUMBER
                               , p_corredor_id       IN     NUMBER
                               , p_pendiente_flag    IN     VARCHAR2
                               , p_documento_interno IN     VARCHAR2
                               , p_concurso_flag     IN VARCHAR2
                               , p_site              IN     VARCHAR2
                               , x_saldo_final          OUT NUMBER
                               , x_errmsg               OUT VARCHAR2
                               ) RETURN BOOLEAN
 IS

  lv_ar_security_flag       VARCHAR2(1);
  lv_ar_seguridad_planta    VARCHAR2(150);
  lv_planta                 VARCHAR2(150);

  lv_moneda_funcional       VARCHAR2(15);
  lv_conversion_type        VARCHAR2(30);
  lv_tot_converted_amount   NUMBER := 0;
  lv_converted_Amount       NUMBER := 0;

  lv_errmsg                 VARCHAR2(500);

  CURSOR cur_saldo ( p_ar_security_flag     IN VARCHAR2
                   , p_ar_seguridad_planta  IN VARCHAR2
                   , p_planta               IN VARCHAR2 ) IS
   SELECT source
        , cuit_type
        , trx_type
        , trx_number
        , trx_date
        , currency_code
        , currency_code_aplic
        , amount
        , acctd_amount
        , amount_due_remaining
        , acctd_amount_due_remaining
        , exchange_rate
        , exchange_rate_aplic
     FROM xx_ar_cuit_tmp xaaccu
    WHERE 1=1
      AND xaaccu.site = nvl(p_site,xaaccu.site)
      AND (
         ( p_CUSTOMER_ID is NOT NULL
  	   AND cuit = nvl(p_cuit,cuit) )
	    or ( p_vendor_id is NOT NULL
      AND EXISTS (SELECT 1
                    FROM ap_supplier_sites_all pvs,
                         po_vendor_sites_all_dfv pvsd
                   WHERE pvs.rowid                = pvsd.row_id
                     AND pvs.vendor_site_id       = xaaccu.site_id
                     AND pvsd.xx_ap_site_corredor IS NULL)
      AND xaaccu.cuit_id = p_vendor_id
/* VRizzo: Inicio de Modificacion (07-OCT-2005) */
      AND cuit = nvl(p_cuit,cuit)
/* VRizzo: Fin de Modificacion (07-OCT-2005) */
         )
       or ( p_corredor_id is NOT NULL
      AND ( EXISTS ( SELECT 1
                       FROM ap_suppliers pv
                      WHERE pv.vendor_type_lookup_code = 'CORREDOR'
                        AND pv.vendor_id = xaaccu.cuit_id
                        AND xaaccu.cuit_id = p_corredor_id)
        OR EXISTS ( SELECT 1
                      FROM ap_suppliers pvc,
                           ap_suppliers pvp,
                           ap_supplier_sites_all pvsc,
                           ap_supplier_sites_all pvsp,
                           po_vendor_sites_all_dfv pvsdp
                     WHERE xaaccu.cuit_id       = pvp.vendor_id
                       AND xaaccu.site_id  = pvsp.vendor_site_id
                       AND pvp.vendor_type_lookup_code   IN ('PRODUCTOR','ACOPIADOR')
                       AND pvp.vendor_id                 = pvsp.vendor_id
                       AND pvsdp.row_id                  = pvsp.rowid
                       AND pvsdp.xx_ap_site_corredor     = pvsc.vendor_site_id
                       AND pvsc.vendor_id                = pvc.vendor_id
                       AND pvc.vendor_type_lookup_code   = 'CORREDOR'
                       AND pvc.vendor_id                 = p_corredor_id )
          )
         )
        )
      AND ( ( nvl(p_pendiente_flag,'N') = 'Y' AND
              xaaccu.AMOUNT_DUE_REMAINING != 0 )
         OR ( nvl(p_pendiente_flag,'N') = 'N' AND
              trx_date between nvl(p_fecha_desde,trx_date)
                           and nvl(p_fecha_hasta,trx_date)
            )
		      )
      AND ( ( nvl(p_documento_interno,'N') = 'N' AND
              xaaccu.DOCUMENTO_INTERNO = 'N' )
         OR ( nvl(p_documento_interno,'N') = 'Y' )
		      )
      AND ( ( Nvl(p_concurso_flag,'N') = 'N' AND Decode(SubStr(xaaccu.SITE,1,1),'C',0,1) = 1 ) OR ( Nvl(p_concurso_flag,'N') = 'Y' AND  Decode(SubStr(xaaccu.SITE,1,1),'C',0,1) = 0 ) )  --Fit0
      --AND currency_code = nvl(p_currency_code,currency_code)
      /* VRizzo: Inicio de Modificacion (03-FEB-06) */
      AND (  p_currency_code is NULL
        OR
           ( p_currency_code IS NOT NULL
         AND
            (
             ( xaaccu.currency_code = nvl(p_currency_code,xaaccu.currency_code)
           AND xaaccu.trx_type != 'LOTE'
             )
           OR
             ( xaaccu.trx_type = 'LOTE' AND
               xaaccu.currency_code_aplic =
                                nvl(p_currency_code,xaaccu.currency_code_aplic)
             )
            )
           )
          )
      /* VRizzo: Fin de Modificacion (03-FEB-06) */
      --AND org_id = nvl(p_org_id,org_id) ;
      AND (
           ( p_org_id is NOT NULL
           AND org_id = p_org_id
           AND ( planta = 'ALL'
              OR nvl(lv_ar_security_flag,'Y') = 'N'
              OR nvl(lv_ar_seguridad_planta,'X') = 'ALL'
              OR planta = nvl(lv_planta,-1)
	             )
	         )
       OR ( p_org_id is NULL
        AND org_id = org_id )
          ) ;

 BEGIN

    xx_debug_pk.debug ('+ get_saldo_final_conv.p_customer_id: ' ||
		        p_customer_id || ' p_vendor_id:'|| p_vendor_id ||
		        ' p_corredor_id:' || p_corredor_id);

    lv_ar_security_flag    := fnd_profile.value('XX_AR_SECURITY_FLAG');
    lv_ar_seguridad_planta := fnd_profile.value('XX_AR_SEGURIDAD_PLANTA');
    lv_planta              := fnd_profile.value('XX_AR_PLANTA');

    IF NOT XX_AP_CTACTE_PK.get_moneda_funcional ( lv_moneda_funcional
                                                , x_errmsg
                                                ) THEN
       RETURN(FALSE);
    END IF;

    IF NOT XX_AP_CTACTE_PK.get_conversion_type ( lv_conversion_type
                                               , x_errmsg
                                               ) THEN
       RETURN(FALSE);
    END IF;

    FOR c_saldo IN cur_saldo ( lv_ar_security_flag
                             , lv_ar_seguridad_planta
                             , lv_planta ) LOOP

      lv_converted_amount := 0;

      IF (c_saldo.source = 'AR' AND c_saldo.trx_type = 'LOTE' ) THEN

         -- **************************************
         -- * Moneda del LOTE = Moneda Funcional *
         -- **************************************
         IF ( c_saldo.currency_code = lv_moneda_funcional ) THEN

            IF ( nvl(p_pendiente_flag,'N') = 'Y' ) THEN
                 lv_converted_amount := c_saldo.acctd_amount_due_remaining;
            ELSE --> Entre Fechas
                 lv_converted_amount := c_saldo.AMOUNT;
            END IF; --> FIN de Solo Pendientes

         ELSE -->  Moneda Lote = Moneda Extranjera

            -- ***************************************
            -- * Moneda del LOTE = Moneda Extranjera *
            -- ***************************************
            --
            IF ( nvl(p_pendiente_flag,'N') = 'Y' ) THEN

              IF ( NVL(c_saldo.currency_code_aplic
                      ,c_saldo.currency_code) = lv_moneda_funcional ) THEN

                 -- ****************************
             	 -- * Analizo si es Accionista *
             	 -- ****************************
-- 14/04/2020 Concurso ACCIONISTAS
--       	         IF (c_saldo.cuit_type in ('ACCIONISTA','ACCIONISTAS')) THEN
       	         IF (c_saldo.cuit_type in ('ACCIONISTA','ACCIONISTAS') AND FND_PROFILE.VALUE('ORG_ID')<>2164) THEN

      	             IF NOT XX_AP_CTACTE_PK.convert_amount
                                           ( c_saldo.currency_code
                                           , lv_moneda_funcional
                                           , c_saldo.trx_date
                                           , lv_conversion_type
                                           , c_saldo.amount_due_remaining
                                           , lv_converted_amount
                                           , lv_errmsg
                                           ) THEN
                        lv_converted_amount := 0;
      	              END IF;

     	         ELSE
              	      lv_converted_amount := c_saldo.amount_due_remaining *
                                 nvl(c_saldo.exchange_rate_aplic,1);
     	         END IF; --> FIN de Accionistas

              ELSE
              	  lv_converted_amount := c_saldo.acctd_amount_due_remaining ;
              END IF; --> FIN de Moneda de Aplicacion = Moneda Funcional

            ELSE
               -- ****************
               -- * Entre Fechas *
               -- ****************
               IF ( NVL(c_saldo.currency_code_aplic
                       ,c_saldo.currency_code) = lv_moneda_funcional ) THEN

                  -- ****************************
             	  -- * Analizo si es Accionista *
             	  -- ****************************
-- 14/04/2020 Concurso ACCIONISTAS
--                  IF (c_saldo.cuit_type in ('ACCIONISTA','ACCIONISTAS')) THEN
                  IF (c_saldo.cuit_type in ('ACCIONISTA','ACCIONISTAS') AND FND_PROFILE.VALUE('ORG_ID')<>2164) THEN

       	             IF NOT XX_AP_CTACTE_PK.convert_amount
                                           ( lv_moneda_funcional
                                           , c_saldo.currency_code
                                           , c_saldo.trx_date
                                           , lv_conversion_type
                                           , c_saldo.AMOUNT
                                           , lv_converted_amount
                                           , lv_errmsg
                                           ) THEN
                         lv_converted_amount := 0;
       	             END IF;

     	          ELSE
             	     lv_converted_amount := c_saldo.AMOUNT *
                                            nvl(c_saldo.exchange_rate_aplic,1);
     	          END IF; --> FIN de Accionistas

               ELSE
                  lv_converted_amount := c_saldo.acctd_amount;
               END IF; --> FIN de Moneda de Aplicacion = Moneda Funcional

            END IF; --> FIN de Solo Pendientes

         END IF ; --> FIN de c_saldo.currency_code = lv_moneda_funcional

      ELSE

        -- *****************************************
        -- * NO ES UN LOTE -> NO IMPORTA EL ORIGEN *
        -- *****************************************

        -- Moneda de TRX = Moneda Funcional
        -- ================================
        IF ( c_saldo.currency_code = lv_moneda_funcional ) THEN

      	   IF ( nvl(p_pendiente_flag,'N') = 'Y' ) THEN
                lv_converted_amount := c_saldo.acctd_amount_due_remaining ;
           ELSE
                lv_converted_amount := c_saldo.amount ;
           END IF;

        ELSE

          -- *************************************
          -- * Moneda de TRX = Moneda Extranjera *
          -- *************************************
   	  IF ( nvl(p_pendiente_flag,'N') = 'Y' ) THEN
-- 14/04/2020 Concurso ACCIONISTAS
--          IF ( c_saldo.cuit_type in ('ACCIONISTA','ACCIONISTAS') ) THEN
          IF ( c_saldo.cuit_type in ('ACCIONISTA','ACCIONISTAS') AND FND_PROFILE.VALUE('ORG_ID')<>2164) THEN

              --29/11/2011 LEO agrego esta condicion para los casos de accionistas con comprobantes en moneda diferente de PES y USD
              IF c_saldo.currency_code<>'USD' THEN
                  lv_converted_amount := c_saldo.amount_due_remaining * nvl(c_saldo.exchange_rate,1);
              ELSE
                  IF NOT XX_AP_CTACTE_PK.convert_amount
                                     ( c_saldo.currency_code
                                     , lv_moneda_funcional
                                     , c_saldo.trx_date
                                     , lv_conversion_type
                                     , c_saldo.amount_due_remaining
                                     , lv_converted_amount
                                     , lv_errmsg
                                     ) THEN lv_converted_amount := 0;
          	      END IF;
              END IF;
   	      ELSE
              lv_converted_amount := c_saldo.acctd_amount_due_remaining ;
          END IF; --> FIN de Accionistas

      ELSE
            -- Entre Fechas
            -- ============
-- 14/04/2020 Concurso ACCIONISTAS
--            IF ( c_saldo.cuit_type in ('ACCIONISTA','ACCIONISTAS') ) THEN
            IF ( c_saldo.cuit_type in ('ACCIONISTA','ACCIONISTAS') AND FND_PROFILE.VALUE('ORG_ID')<>2164) THEN

              --29/11/2011 LEO agrego esta condicion para los casos de accionistas con comprobantes en moneda diferente de PES y USD
              IF c_saldo.currency_code<>'USD' THEN
                  lv_converted_amount := c_saldo.amount * nvl(c_saldo.exchange_rate,1);
              ELSE
          	      IF NOT XX_AP_CTACTE_PK.convert_amount
                                     ( c_saldo.currency_code
                                     , lv_moneda_funcional
                                     , c_saldo.trx_date
                                     , lv_conversion_type
                                     , c_saldo.AMOUNT
                                     , lv_converted_amounT
                                     , lv_errmsg
                                     ) THEN lv_converted_amount := 0;
       	          END IF;
              END IF;
     	      ELSE
               lv_converted_amount := c_saldo.acctd_amount ;
            END IF; --> FIN de Accionistas

          END IF; --> FIN de Solo Pendientes

        END IF; --> FIN c_saldo.currency_code = lv_moneda_funcional

      END IF; --> FIN de source = 'AR'

      lv_tot_converted_amount := lv_tot_converted_amount + lv_converted_amount;

    END LOOP;

    x_saldo_final := lv_tot_converted_amount;

    xx_debug_pk.debug ('- get_saldo_final_conv ' );

    RETURN(TRUE);

 EXCEPTION
      WHEN others THEN
           x_errmsg := 'Error al recuperar el saldo Final convertido';
           xx_debug_pk.debug ('- get_saldo_final_conv '
                    ||  x_errmsg);
           return(FALSE);
 END get_saldo_final_conv ;

 FUNCTION get_saldo_final_usd ( p_cuit              IN    VARCHAR2
                              , p_fecha_desde       IN    DATE
                              , p_fecha_hasta       IN    DATE
                              , p_currency_code     IN    VARCHAR2
                              , p_org_id            IN    NUMBER
                              , p_customer_id       IN    NUMBER
                              , p_vendor_id         IN    NUMBER
                              , p_corredor_id       IN    NUMBER
                              , p_pendiente_flag    IN    VARCHAR2
                              , p_documento_interno IN    VARCHAR2
                              , p_concurso_flag     IN VARCHAR2
                              , p_moneda_funcional  IN    VARCHAR2
                              , p_conversion_type   IN    VARCHAR2
                              , p_site              IN    VARCHAR2
                              , x_saldo_final_usd     OUT NUMBER
                              , x_errmsg              OUT VARCHAR2
                              ) RETURN BOOLEAN
 IS

  lv_importe_usd        NUMBER := 0;
  lv_tot_imp_usd        NUMBER := 0;
  lv_converted_Amount   NUMBER := 0;

  lv_ar_security_flag     VARCHAR2(1);
  lv_ar_seguridad_planta  VARCHAR2(150);
  lv_planta               VARCHAR2(150);

  lv_errmsg               VARCHAR2(500);
  lv_dolar_amount         NUMBER := 0;

  ---------------------------------------------------------------------
  --LEO, 04-10-2007
  -- cambios porque si existia un recibo en pesos para una cuenta ACCIONISTA
  -- el mismo no se mostraba en las columnas de DOLARES
  ----------------------------------------------------------------------
  lv_cambio_accionista_usd   NUMBER := 1;
  lv_importe_accionista_usd  NUMBER := 0;
  lv_importe_aux             NUMBER := 0;

  CURSOR cur_saldo ( p_ar_security_flag     IN VARCHAR2
                   , p_ar_seguridad_planta  IN VARCHAR2
                   , p_planta               IN VARCHAR2 ) IS
         SELECT
                source
              , cuit_type
              , trx_type
              , trx_type_name
              , trx_number
              , trx_date
              , currency_code
              , currency_code_aplic
              , amount
              , acctd_amount
              , amount_due_remaining
              , acctd_amount_due_remaining
              , exchange_rate
              , exchange_rate_aplic
           FROM xx_Ar_cuit_tmp   xaaccu
          WHERE 1=1
            AND xaaccu.site = nvl(p_site,xaaccu.site)
            AND (
                 ( p_CUSTOMER_ID is NOT NULL
               AND cuit = nvl(p_cuit,cuit) )
              or ( p_vendor_id is NOT NULL
               AND EXISTS (SELECT 1
                             FROM ap_supplier_sites_all pvs,
                                  po_vendor_sites_all_dfv pvsd
                            WHERE pvs.rowid                = pvsd.row_id
                              AND pvs.vendor_site_id       = xaaccu.site_id
                              AND pvsd.xx_ap_site_corredor IS NULL)
               AND xaaccu.cuit_id = p_vendor_id
               /* VRizzo: Inicio de Modificacion (07-OCT-2005) */
               AND cuit = nvl(p_cuit,cuit)
               /* VRizzo: Fin de Modificacion (07-OCT-2005) */
                 )
             or ( p_corredor_id is NOT NULL
              AND ( EXISTS ( SELECT 1
                               FROM ap_suppliers pv
                              WHERE pv.vendor_type_lookup_code = 'CORREDOR'
                                AND pv.vendor_id = xaaccu.cuit_id
                                AND xaaccu.cuit_id = p_corredor_id)
                 OR EXISTS ( SELECT 1
                               FROM ap_suppliers pvc,
                                    ap_suppliers pvp,
                                    ap_supplier_sites_all pvsc,
                                    ap_supplier_sites_all pvsp,
                                    po_vendor_sites_all_dfv pvsdp
                              WHERE xaaccu.cuit_id       = pvp.vendor_id
                                AND xaaccu.site_id  = pvsp.vendor_site_id
                                AND pvp.vendor_type_lookup_code   IN ('PRODUCTOR','ACOPIADOR')
                                AND pvp.vendor_id                 = pvsp.vendor_id
                                AND pvsdp.row_id                  = pvsp.rowid
                                AND pvsdp.xx_ap_site_corredor     = pvsc.vendor_site_id
                                AND pvsc.vendor_id                = pvc.vendor_id
                                AND pvc.vendor_type_lookup_code   = 'CORREDOR'
                                AND pvc.vendor_id                 = p_corredor_id )
			            )
	              )
 	             )
            AND ( ( nvl(p_pendiente_flag,'N') = 'Y' AND
                    xaaccu.AMOUNT_DUE_REMAINING != 0 )
               OR ( nvl(p_pendiente_flag,'N') = 'N' )
		            )
            AND ( ( nvl(p_documento_interno,'N') = 'N' AND
                    xaaccu.DOCUMENTO_INTERNO = 'N' )
               OR ( nvl(p_documento_interno,'N') = 'Y' )
		            )
            AND ( ( Nvl(p_concurso_flag,'N') = 'N' AND Decode(SubStr(xaaccu.SITE,1,1),'C',0,1) = 1 ) OR ( Nvl(p_concurso_flag,'N') = 'Y' AND  Decode(SubStr(xaaccu.SITE,1,1),'C',0,1) = 0 ) )  --Fit0
         /* AND cuit_type     in ('ACCIONISTA','ACCIONISTAS') */
            AND trx_date between nvl(p_fecha_desde,trx_date)
                             and nvl(p_fecha_hasta,trx_date)
            --AND org_id = nvl(p_org_id,org_id) ;
            AND (  p_currency_code is NULL
              OR
                 ( p_currency_code IS NOT NULL
               AND
                  (
                   ( xaaccu.currency_code =
                                      nvl(p_currency_code,xaaccu.currency_code)
                 AND xaaccu.trx_type != 'LOTE'
                   )
                 OR
                   ( xaaccu.trx_type = 'LOTE' AND
                     xaaccu.currency_code_aplic =
                                nvl(p_currency_code,xaaccu.currency_code_aplic)
                   )
                  )
                 )
                )
            AND (
                 ( p_org_id is NOT NULL
               AND org_id = p_org_id
               AND ( planta = 'ALL'
                  OR nvl(p_ar_security_flag,'Y') = 'N'
                  OR nvl(p_ar_seguridad_planta,'X') = 'ALL'
                  OR planta = nvl(p_planta,-1)
	                 )
	               )
             OR ( p_org_id is NULL
              AND org_id = org_id )
                )
           ORDER BY xaaccu.trx_date ;

 BEGIN

     lv_ar_security_flag    := fnd_profile.value('XX_AR_SECURITY_FLAG');
     lv_ar_seguridad_planta := fnd_profile.value('XX_AR_SEGURIDAD_PLANTA');
     lv_planta              := fnd_profile.value('XX_AR_PLANTA');

     xx_debug_pk.debug('XX_AP_CTACTE_PK.get_saldo_final_usd + ');

     FOR c_saldo IN cur_saldo ( lv_ar_security_flag
                              , lv_ar_seguridad_planta
                              , lv_planta ) LOOP

        lv_importe_usd  := 0;
        lv_dolar_amount := 0;

	----------------------------------------------------------------------
	--LEO, 04-10-2007
	-- cambios porque si existia un recibo en pesos para una cuenta ACCIONISTA
        -- el mismo no se mostraba en las columnas de DOLARES
	----------------------------------------------------------------------
        lv_cambio_accionista_usd  := 1;
        lv_importe_accionista_usd := 0;

        IF (c_saldo.source = 'AR' AND c_saldo.trx_type = 'LOTE' ) THEN

            -- **************************************
            -- * Moneda del LOTE = Moneda Funcional *
            -- **************************************
            IF ( c_saldo.currency_code = p_moneda_funcional ) THEN

   	          IF ( nvl(p_pendiente_flag,'N') = 'Y' ) THEN

                -- Analizo el Importe en Moneda Extranjera
                -- ---------------------------------------
                IF ( nvl(c_saldo.currency_code_aplic,c_saldo.currency_code) = p_moneda_funcional ) THEN
                  lv_importe_usd := 0;

                  ----------------------------------------------------------------------
                  --LEO, 04-10-2007
                  -- cambios porque si existia un recibo en pesos para una cuenta ACCIONISTA
                  -- el mismo no se mostraba en las columnas de DOLARES
                  ----------------------------------------------------------------------
-- 14/04/2020 Concurso ACCIONISTAS
--                  IF ( c_saldo.cuit_type in ('ACCIONISTA','ACCIONISTAS') ) THEN
                  IF ( c_saldo.cuit_type in ('ACCIONISTA','ACCIONISTAS')  AND FND_PROFILE.VALUE('ORG_ID')<>2164) THEN

                      lv_cambio_accionista_usd:=1;
                      BEGIN
                         SELECT conversion_rate
                         INTO lv_cambio_accionista_usd
                         FROM gl_daily_rates_v gdr
                         WHERE from_currency       = 'PES'
                               AND to_currency     = 'USD'
                               AND conversion_date = c_saldo.trx_date
                               AND conversion_type = '1000'; -- tipo de cambo accionistas
                      EXCEPTION
                         WHEN others THEN
                             BEGIN
                                 SELECT conversion_rate
                                 INTO lv_cambio_accionista_usd
                                 FROM gl_daily_rates_v gdr
                                 WHERE gdr.from_currency   = 'PES'
                                       AND gdr.to_currency     = 'USD'
                                       AND gdr.conversion_type = '1000' -- tipo de cambo accionistas
                                       AND gdr.conversion_date =
                						(SELECT max(gdr1.conversion_date)
                						 FROM gl_daily_rates_v gdr1
                						 WHERE gdr1.from_currency       = 'PES'
                						       AND to_currency          = 'USD'
                						       AND gdr1.conversion_type = '1000' -- tipo de cambo accionistas
                						       AND gdr1.conversion_date < c_saldo.trx_date);
                             EXCEPTION
                                WHEN OTHERS THEN
                                    lv_cambio_accionista_usd := 1;
                             END;
                      END;
                      lv_importe_accionista_usd := c_saldo.AMOUNT_DUE_REMAINING * lv_cambio_accionista_usd;
                  END IF;
                  ----------------------------------------------------------------------
                  --LEO, 04-10-2007
                  -- cambios porque si existia un recibo en pesos para una cuenta ACCIONISTA
                  -- el mismo no se mostraba en las columnas de DOLARES
                  ----------------------------------------------------------------------

                ELSE
                  lv_importe_usd := c_saldo.AMOUNT_DUE_REMAINING ;
                END IF;

              ELSE
                -- ****************
                -- * Entre Fechas *
                -- ****************

                -- Analizo el Importe en Moneda Extranjera
                -- ---------------------------------------
                IF ( nvl(c_saldo.currency_code_aplic
                        ,c_saldo.currency_code) = p_moneda_funcional ) THEN
                     lv_importe_usd := 0;

                  ----------------------------------------------------------------------
                  --LEO, 04-10-2007
                  -- cambios porque si existia un recibo en pesos para una cuenta ACCIONISTA
                  -- el mismo no se mostraba en las columnas de DOLARES
                  ----------------------------------------------------------------------
-- 14/04/2020 Concurso ACCIONISTAS
--                  IF ( c_saldo.cuit_type in ('ACCIONISTA','ACCIONISTAS') ) THEN
                  IF ( c_saldo.cuit_type in ('ACCIONISTA','ACCIONISTAS') AND FND_PROFILE.VALUE('ORG_ID')<>2164) THEN

                      lv_cambio_accionista_usd:=1;
                      BEGIN
                         SELECT conversion_rate
                         INTO lv_cambio_accionista_usd
                         FROM gl_daily_rates_v gdr
                         WHERE from_currency       = 'PES'
                               AND to_currency     = 'USD'
                               AND conversion_date = c_saldo.trx_date
                               AND conversion_type = '1000'; -- tipo de cambo accionistas
                      EXCEPTION
                         WHEN others THEN
                             BEGIN
                                 SELECT conversion_rate
                                 INTO lv_cambio_accionista_usd
                                 FROM gl_daily_rates_v gdr
                                 WHERE gdr.from_currency   = 'PES'
                                       AND gdr.to_currency     = 'USD'
                                       AND gdr.conversion_type = '1000' -- tipo de cambo accionistas
                                       AND gdr.conversion_date =
                						(SELECT max(gdr1.conversion_date)
                						 FROM gl_daily_rates_v gdr1
                						 WHERE gdr1.from_currency       = 'PES'
                						       AND to_currency          = 'USD'
                						       AND gdr1.conversion_type = '1000' -- tipo de cambo accionistas
                						       AND gdr1.conversion_date < c_saldo.trx_date);
                             EXCEPTION
                                WHEN OTHERS THEN
                                    lv_cambio_accionista_usd := 1;
                             END;
                      END;
                      lv_importe_accionista_usd := c_saldo.AMOUNT * lv_cambio_accionista_usd;
                  END IF;
                  ----------------------------------------------------------------------
                  --LEO, 04-10-2007
                  -- cambios porque si existia un recibo en pesos para una cuenta ACCIONISTA
                  -- el mismo no se mostraba en las columnas de DOLARES
                  ----------------------------------------------------------------------

                ELSE
                     lv_importe_usd := c_saldo.AMOUNT ;
                END IF;

              END IF; --> FIN de Solo Pendientes

              IF ( lv_importe_usd is NOT NULL AND lv_importe_usd != 0 ) THEN

-- 14/04/2020 Concurso ACCIONISTAS
--     	         IF ( c_saldo.cuit_type in ('ACCIONISTA','ACCIONISTAS') ) THEN
     	         IF ( c_saldo.cuit_type in ('ACCIONISTA','ACCIONISTAS') AND FND_PROFILE.VALUE('ORG_ID')<>2164) THEN

     	            IF NOT XX_AP_CTACTE_PK.convert_amount
                                          ( p_moneda_funcional
                                          , c_saldo.currency_code_aplic
                                          , c_saldo.trx_date
                                          , p_conversion_type
                                          , lv_importe_usd
                                          , LV_DOLAR_AMOUNT
                                          , lv_errmsg
                                          ) THEN
                       lv_importe_usd := 0;
     	            END IF;

                    lv_importe_usd := LV_DOLAR_AMOUNT;

     	         ELSE
     	            --
     	            -- No es Accionista
     	            -- ----------------
 	            lv_importe_usd := lv_importe_usd /
                                      nvl(c_saldo.EXCHANGE_RATE_APLIC,1);
     	         END IF; --> FIN de Accionistas

              END IF; --> FIN de importe_usd is NOT NULL

            ELSE
------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
              -- ***************************************
              -- * Moneda del LOTE = Moneda Extranjera *
              -- ***************************************
              IF ( nvl(c_saldo.currency_code_aplic,c_saldo.currency_code) = p_moneda_funcional ) THEN
                   lv_importe_usd := 0;
              ELSE
-- 14/04/2020 Concurso ACCIONISTAS
--                  IF ( c_saldo.cuit_type NOT IN ('ACCIONISTA','ACCIONISTAS') ) THEN
                  IF ( c_saldo.cuit_type NOT IN ('ACCIONISTA','ACCIONISTAS')  AND FND_PROFILE.VALUE('ORG_ID')<>2164) THEN

                      IF ( nvl(p_pendiente_flag,'N') = 'Y' ) THEN
                        lv_importe_usd := c_saldo.AMOUNT_DUE_REMAINING;
                      ELSE
                        lv_importe_usd := c_saldo.AMOUNT;
                      END IF; --> FIN de Solo Pendientes

                  ELSE
                      lv_cambio_accionista_usd:=1;
                      BEGIN
                         SELECT conversion_rate
                         INTO lv_cambio_accionista_usd
                         FROM gl_daily_rates_v gdr
                         WHERE from_currency       = 'PES'
                               AND to_currency     = 'USD'
                               AND conversion_date = c_saldo.trx_date
                               AND conversion_type = '1000'; -- tipo de cambo accionistas
                      EXCEPTION
                         WHEN others THEN
                             BEGIN
                                 SELECT conversion_rate
                                 INTO lv_cambio_accionista_usd
                                 FROM gl_daily_rates_v gdr
                                 WHERE gdr.from_currency   = 'PES'
                                       AND gdr.to_currency     = 'USD'
                                       AND gdr.conversion_type = '1000' -- tipo de cambo accionistas
                                       AND gdr.conversion_date =
                						(SELECT max(gdr1.conversion_date)
                						 FROM gl_daily_rates_v gdr1
                						 WHERE gdr1.from_currency       = 'PES'
                						       AND to_currency          = 'USD'
                						       AND gdr1.conversion_type = '1000' -- tipo de cambo accionistas
                						       AND gdr1.conversion_date < c_saldo.trx_date);
                             EXCEPTION
                                WHEN OTHERS THEN
                                    lv_cambio_accionista_usd := 1;
                             END;
                      END;

                      IF ( nvl(p_pendiente_flag,'N') = 'Y' ) THEN
                        --lv_importe_usd := c_saldo.AMOUNT_DUE_REMAINING;
                        lv_importe_usd :=  c_saldo.AMOUNT_DUE_REMAINING * c_saldo.EXCHANGE_RATE * lv_cambio_accionista_usd;
                      ELSE
                        --lv_importe_usd := c_saldo.AMOUNT;
                        lv_importe_usd := c_saldo.AMOUNT * c_saldo.EXCHANGE_RATE * lv_cambio_accionista_usd;
                      END IF; --> FIN de Solo Pendientes

                  END IF;

              END IF; --> FIN de Moneda de APlicacion = Moneda Funcional

------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
            END IF; --> FIN de Moneda del Lote = Moneda Funcional

        ELSE

            -- *****************************************
            -- * NO ES UN LOTE -> NO IMPORTA EL ORIGEN *
            -- *****************************************

            -- Moneda de TRX = Moneda Funcional
            -- ================================
            IF ( c_saldo.currency_code = p_moneda_funcional ) THEN

      	       IF ( nvl(p_pendiente_flag,'N') = 'Y' ) THEN

                  -- ****************************
                  -- * Analizo si es Accionista *
                  -- ****************************
                  -- Leo 13/08/2009, agrego la condicion por tipos de comprobantes AJ ACC para ajustar los pesos de las ctas de accionistas sin tocar los dolares
                  --IF ( c_saldo.cuit_type in ('ACCIONISTA','ACCIONISTAS') ) THEN
-- 14/04/2020 Concurso ACCIONISTAS
--                  IF (c_saldo.cuit_type IN ('ACCIONISTA','ACCIONISTAS') AND c_saldo.trx_type_name NOT IN ('ND AJ ACC','NC AJ ACC')) THEN
                  IF (c_saldo.cuit_type IN ('ACCIONISTA','ACCIONISTAS') AND c_saldo.trx_type_name NOT IN ('ND AJ ACC','NC AJ ACC') AND FND_PROFILE.VALUE('ORG_ID')<>2164) THEN

            	       IF NOT XX_AP_CTACTE_PK.convert_amount
                                            ( c_saldo.currency_code
                                            , 'USD'
                                            , c_saldo.trx_date
                                            , p_conversion_type
                                            , c_saldo.ACCTD_AMOUNT_DUE_REMAINING
                                            , lv_importe_usd
                                            , lv_errmsg
                                            ) THEN
                        lv_importe_usd := 0;
       	              END IF;

     	            ELSE
                      lv_importe_usd := 0;
                  END IF; --> FIN de Accionistas

               ELSE

                  -- Entre Fechas
                  -- ============

                  -- ****************************
                  -- * Analizo si es Accionista *
                  -- ****************************
                  -- Leo 13/08/2009, agrego la condicion por tipos de comprobantes AJ ACC para ajustar los pesos de las ctas de accionistas sin tocar los dolares
                  --IF ( c_saldo.cuit_type in ('ACCIONISTA','ACCIONISTAS') ) THEN
-- 14/04/2020 Concurso ACCIONISTAS
--                  IF (c_saldo.cuit_type IN ('ACCIONISTA','ACCIONISTAS') AND c_saldo.trx_type_name NOT IN ('ND AJ ACC','NC AJ ACC')) THEN
                  IF (c_saldo.cuit_type IN ('ACCIONISTA','ACCIONISTAS') AND c_saldo.trx_type_name NOT IN ('ND AJ ACC','NC AJ ACC') AND FND_PROFILE.VALUE('ORG_ID')<>2164) THEN

       	                IF NOT XX_AP_CTACTE_PK.convert_amount
                                                ( c_saldo.currency_code
                                                , 'USD'
                                                , c_saldo.trx_date
                                                , p_conversion_type
                                                , c_saldo.AMOUNT
                                                , lv_importe_usd
                                                , lv_errmsg
                                                ) THEN
                            lv_importe_usd := 0;
       	                END IF;

       	          ELSE
                     lv_importe_usd := 0 ;
                  END IF; --> FIN de Accionistas

               END IF; --> FIN de Solo Pendientes

            ELSE

               -- *************************************
               -- * Moneda de TRX = Moneda Extranjera *
               -- *************************************
   	       IF ( nvl(p_pendiente_flag,'N') = 'Y' ) THEN
                    --29/11/2011 LEO agrego esta condicion para los casos de accionistas con comprobantes en moneda diferente de PES y USD
                    --               primero paso el importe a pesos y luego le aplico el tipo cambio accionista para pasarlo a USD
-- 14/04/2020 Concurso ACCIONISTAS
--                    IF c_saldo.cuit_type IN ('ACCIONISTA','ACCIONISTAS') AND c_saldo.currency_code<>'USD' THEN
                    IF c_saldo.cuit_type IN ('ACCIONISTA','ACCIONISTAS') AND c_saldo.currency_code<>'USD' AND FND_PROFILE.VALUE('ORG_ID')<>2164 THEN

                        lv_importe_aux := c_saldo.AMOUNT_DUE_REMAINING * nvl(c_saldo.exchange_rate,1);
       	                IF NOT XX_AP_CTACTE_PK.convert_amount
                                                ( 'PES'
                                                , 'USD'
                                                , c_saldo.trx_date
                                                , p_conversion_type
                                                , lv_importe_aux
                                                , lv_importe_usd
                                                , lv_errmsg
                                                ) THEN
                            lv_importe_usd := 0;
       	                END IF;
                    ELSE
                        lv_importe_usd := c_saldo.AMOUNT_DUE_REMAINING;
                    END IF;


               ELSE
                    --29/11/2011 LEO agrego esta condicion para los casos de accionistas con comprobantes en moneda diferente de PES y USD
                    --               primero paso el importe a pesos y luego le aplico el tipo cambio accionista para pasarlo a USD
-- 14/04/2020 Concurso ACCIONISTAS
--                    IF c_saldo.cuit_type IN ('ACCIONISTA','ACCIONISTAS') AND c_saldo.currency_code<>'USD' THEN
                    IF c_saldo.cuit_type IN ('ACCIONISTA','ACCIONISTAS') AND c_saldo.currency_code<>'USD' AND FND_PROFILE.VALUE('ORG_ID')<>2164 THEN

                        lv_importe_aux := c_saldo.AMOUNT * nvl(c_saldo.exchange_rate,1);
       	                IF NOT XX_AP_CTACTE_PK.convert_amount
                                                ( 'PES'
                                                , 'USD'
                                                , c_saldo.trx_date
                                                , p_conversion_type
                                                , lv_importe_aux
                                                , lv_importe_usd
                                                , lv_errmsg
                                                ) THEN
                            lv_importe_usd := 0;
       	                END IF;
                    ELSE
                        lv_importe_usd := c_saldo.AMOUNT ;
                    END IF;
               END IF; --> FIN de Solo Pendientes

            END IF;

        END IF; --> FIN de source = 'AR' AND trx_type = 'LOTE'

        ----------------------------------------------------------------------
        --LEO, 04-10-2007
        -- cambios porque si existia un recibo en pesos para una cuenta ACCIONISTA
        -- el mismo no se mostraba en las columnas de DOLARES
        ----------------------------------------------------------------------
        --lv_tot_imp_usd := lv_tot_imp_usd + lv_importe_usd;
        lv_tot_imp_usd := lv_tot_imp_usd + lv_importe_usd + lv_importe_accionista_usd;

        --xx_debug_pk.debug('XX_AP_CTACTE_PK -> Trx_Number: '||c_saldo.trx_Number||' - Moneda: '||c_saldo.currency_code|| ' - Importe_USD: '||lv_Importe_USD||' - Total Importe_USD: '||lv_tot_imp_usd);

     END LOOP;

     x_saldo_final_usd := lv_tot_imp_usd;

     xx_debug_pk.debug('XX_AP_CTACTE_PK.get_saldo_final_usd - ');

     RETURN(TRUE);

 EXCEPTION
      WHEN others THEN
           x_errmsg := 'Error al recuperar el saldo Final en USD';
           xx_debug_pk.debug('XX_AP_CTACTE_PK.get_saldo_final_usd - '||
                              x_errmsg);
           return(FALSE);
 END get_saldo_final_usd ;

FUNCTION get_saldo_inicial_usd ( p_cuit               IN     VARCHAR2
                               , p_fecha_hasta        IN     DATE
                               , p_currency_code      IN     VARCHAR2
                               , p_org_id             IN     NUMBER
                               , p_customer_id        IN     NUMBER
                               , p_vendor_id          IN     NUMBER
                               , p_corredor_id        IN     NUMBER
                               , p_pendiente_flag     IN     VARCHAR2
                               , p_documento_interno  IN     VARCHAR2
                               , p_concurso_flag      IN     VARCHAR2
                               , p_moneda_funcional   IN     VARCHAR2
                               , p_conversion_type    IN     VARCHAR2
                               , p_site               IN     VARCHAR2
                               , x_saldo_inicial_usd     OUT NUMBER
                               , x_errmsg                OUT VARCHAR2
                               ) RETURN BOOLEAN
 IS

  lv_importe_usd          NUMBER := 0;
  lv_tot_imp_usd          NUMBER := 0;
  lv_converted_Amount     NUMBER := 0;

  lv_ar_security_flag     VARCHAR2(1);
  lv_ar_seguridad_planta  VARCHAR2(150);
  lv_planta               VARCHAR2(150);

  lv_errmsg               VARCHAR2(500);
  lv_dolar_amount         NUMBER := 0;
  lv_importe_aux          NUMBER :=0;

  ----------------------------------------------------------------------
  --LEO, 04-10-2007
  -- cambios porque si existia un recibo en pesos para una cuenta ACCIONISTA
  -- el mismo no se mostraba en las columnas de DOLARES
  ----------------------------------------------------------------------
  lv_cambio_accionista_usd   NUMBER := 1;
  lv_importe_accionista_usd  NUMBER := 0;


  CURSOR cur_saldo ( p_ar_security_flag     IN VARCHAR2
                   , p_ar_seguridad_planta  IN VARCHAR2
                   , p_planta               IN VARCHAR2 )  IS
         SELECT source
              , cuit_type
              , trx_type
              , trx_type_name
              , trx_number
              , trx_date
              , currency_code
              , currency_code_aplic
              , amount
              , acctd_amount
              , amount_due_remaining
              , acctd_amount_due_remaining
              , exchange_rate
              , exchange_rate_aplic
           --FROM XX_AP_AR_CTA_CTE_UNIF_V xaaccu
	  FROM xx_ar_cuit_tmp xaaccu
          WHERE 1=1
            AND xaaccu.site = nvl(p_site,xaaccu.site)
	    AND (
	         ( p_CUSTOMER_ID is NOT NULL
	       AND cuit = nvl(p_cuit,cuit) )
	        or ( p_vendor_id is NOT NULL
	       AND EXISTS (SELECT 1
                             FROM ap_supplier_sites_all pvs,
                                  po_vendor_sites_all_dfv pvsd
                            WHERE pvs.rowid                = pvsd.row_id
                              AND pvs.vendor_site_id       = xaaccu.site_id
                              AND pvsd.xx_ap_site_corredor IS NULL)
               AND xaaccu.cuit_id = p_vendor_id
               /* VRizzo: Inicio de Modificacion (07-OCT-2005) */
               AND cuit = nvl(p_cuit,cuit)
               /* VRizzo: Fin de Modificacion (07-OCT-2005) */
                   )
             or ( p_corredor_id is NOT NULL
	      AND ( EXISTS ( SELECT 1
                               FROM ap_suppliers pv
                              WHERE pv.vendor_type_lookup_code = 'CORREDOR'
                                AND pv.vendor_id = xaaccu.cuit_id
                                AND xaaccu.cuit_id = p_corredor_id)
                 OR EXISTS ( SELECT 1
                               FROM ap_suppliers pvc,
	                                  ap_suppliers pvp,
	                                  ap_supplier_sites_all pvsc,
	                                  ap_supplier_sites_all pvsp,
                                    po_vendor_sites_all_dfv pvsdp
                              WHERE xaaccu.cuit_id       = pvp.vendor_id
                                AND xaaccu.site_id  = pvsp.vendor_site_id
                                AND pvp.vendor_type_lookup_code   IN ('PRODUCTOR','ACOPIADOR')
	                        AND pvp.vendor_id                 = pvsp.vendor_id
                                AND pvsdp.row_id                  = pvsp.rowid
	                        AND pvsdp.xx_ap_site_corredor     = pvsc.vendor_site_id
	                        AND pvsc.vendor_id                = pvc.vendor_id
	                        AND pvc.vendor_type_lookup_code   = 'CORREDOR'
                                AND pvc.vendor_id                 = p_corredor_id )
			            )
	              )
	             )
            AND ( ( nvl(p_pendiente_flag,'N') = 'Y' AND
                    xaaccu.AMOUNT_DUE_REMAINING != 0 )
               OR ( nvl(p_pendiente_flag,'N') = 'N' )
		            )
            AND ( ( nvl(p_documento_interno,'N') = 'N' AND
                    xaaccu.DOCUMENTO_INTERNO = 'N' )
               OR ( nvl(p_documento_interno,'N') = 'Y' )
		            )
            AND ( ( Nvl(p_concurso_flag,'N') = 'N' AND Decode(SubStr(xaaccu.SITE,1,1),'C',0,1) = 1 ) OR ( Nvl(p_concurso_flag,'N') = 'Y' AND  Decode(SubStr(xaaccu.SITE,1,1),'C',0,1) = 0 ) )  --Fit0
            AND trx_date < nvl(p_fecha_hasta,trx_date)
            AND (  p_currency_code is NULL
               OR
                 ( p_currency_code IS NOT NULL
               AND
                  (
                   ( currency_code = nvl(p_currency_code,currency_code)
                 AND trx_type != 'LOTE' )
                OR ( trx_type = 'LOTE'
                 AND currency_code_aplic =
                                     nvl(p_currency_code,currency_code_aplic))
                  )
                 )
                )
            /* AND cuit_type     in ('ACCIONISTA','ACCIONISTAS') */
            --AND org_id = nvl(p_org_id,org_id) ;
            AND (
                 ( p_org_id is NOT NULL
               AND org_id = p_org_id
               AND ( planta = 'ALL'
                  OR nvl(p_ar_security_flag,'Y') = 'N'
                  OR nvl(p_ar_seguridad_planta,'X') = 'ALL'
                  OR planta = nvl(p_planta,-1)
	                 )
	               )
             OR ( p_org_id is NULL
              AND org_id = org_id )
                ) ;


 BEGIN

   xx_debug_pk.debug ('+ get_saldo_inicial_usd.p_customer_id: ' ||
		p_customer_id || ' p_vendor_id:'|| p_vendor_id ||
		' p_corredor_id:' || p_corredor_id);

     lv_ar_security_flag    := fnd_profile.value('XX_AR_SECURITY_FLAG');
     lv_ar_seguridad_planta := fnd_profile.value('XX_AR_SEGURIDAD_PLANTA');
     lv_planta              := fnd_profile.value('XX_AR_PLANTA');


     FOR c_saldo IN cur_saldo ( lv_ar_security_flag
                              , lv_ar_seguridad_planta
                              , lv_planta ) LOOP

        lv_importe_usd  := 0;
        lv_dolar_amount := 0;

        ----------------------------------------------------------------------
        --LEO, 04-10-2007
        -- cambios porque si existia un recibo en pesos para una cuenta ACCIONISTA
        -- el mismo no se mostraba en las columnas de DOLARES
        ----------------------------------------------------------------------
        lv_cambio_accionista_usd  := 1;
        lv_importe_accionista_usd := 0;


xx_debug_pk.debug ('c_saldo.source: '||c_saldo.source||'  c_saldo.trx_type: '||c_saldo.trx_type||'  c_saldo.currency_code: '||c_saldo.currency_code||'  p_moneda_funcional : '||p_moneda_funcional||'  p_pendiente_flag: '||p_pendiente_flag||'  c_saldo.currency_code_aplic: '||c_saldo.currency_code_aplic||'  c_saldo.currency_code: '||c_saldo.currency_code||'  c_saldo.cuit_type: '||c_saldo.cuit_type );


        IF (c_saldo.source = 'AR' AND c_saldo.trx_type = 'LOTE' ) THEN

            -- **************************************
            -- * Moneda del LOTE = Moneda Funcional *
            -- **************************************
            IF ( c_saldo.currency_code = p_moneda_funcional ) THEN

   	      IF ( nvl(p_pendiente_flag,'N') = 'Y' ) THEN

                -- Analizo el Importe en Moneda Extranjera
                -- ---------------------------------------
                IF ( nvl(c_saldo.currency_code_aplic
                        ,c_saldo.currency_code) = p_moneda_funcional ) THEN
                  lv_importe_usd := 0;

                  ----------------------------------------------------------------------
                  --LEO, 04-10-2007
                  -- cambios porque si existia un recibo en pesos para una cuenta ACCIONISTA
                  -- el mismo no se mostraba en las columnas de DOLARES
                  ----------------------------------------------------------------------
-- 14/04/2020 Concurso ACCIONISTAS
--                  IF ( c_saldo.cuit_type in ('ACCIONISTA','ACCIONISTAS') ) THEN
                  IF ( c_saldo.cuit_type in ('ACCIONISTA','ACCIONISTAS')  AND FND_PROFILE.VALUE('ORG_ID')<>2164) THEN

                      lv_cambio_accionista_usd:=1;
                      BEGIN
                         SELECT conversion_rate
                         INTO lv_cambio_accionista_usd
                         FROM gl_daily_rates_v gdr
                         WHERE from_currency       = 'PES'
                               AND to_currency     = 'USD'
                               AND conversion_date = c_saldo.trx_date
                               AND conversion_type = '1000'; -- tipo de cambo accionistas
                      EXCEPTION
                         WHEN others THEN
                             BEGIN
                                 SELECT conversion_rate
                                 INTO lv_cambio_accionista_usd
                                 FROM gl_daily_rates_v gdr
                                 WHERE gdr.from_currency   = 'PES'
                                       AND gdr.to_currency     = 'USD'
                                       AND gdr.conversion_type = '1000' -- tipo de cambo accionistas
                                       AND gdr.conversion_date =
                						(SELECT max(gdr1.conversion_date)
                						 FROM gl_daily_rates_v gdr1
                						 WHERE gdr1.from_currency       = 'PES'
                						       AND to_currency          = 'USD'
                						       AND gdr1.conversion_type = '1000' -- tipo de cambo accionistas
                						       AND gdr1.conversion_date < c_saldo.trx_date);
                             EXCEPTION
                                WHEN OTHERS THEN
                                    lv_cambio_accionista_usd := 1;
                             END;
                      END;
                      lv_importe_accionista_usd := c_saldo.AMOUNT_DUE_REMAINING * lv_cambio_accionista_usd;
                  END IF;
                  ----------------------------------------------------------------------
                  --LEO, 04-10-2007
                  -- cambios porque si existia un recibo en pesos para una cuenta ACCIONISTA
                  -- el mismo no se mostraba en las columnas de DOLARES
                  ----------------------------------------------------------------------

                ELSE
                  lv_importe_usd := c_saldo.AMOUNT_DUE_REMAINING ;
                END IF;

              ELSE
                -- ****************
                -- * Entre Fechas *
                -- ****************

                -- Analizo el Importe en Moneda Extranjera
                -- ---------------------------------------
                IF ( nvl(c_saldo.currency_code_aplic
                        ,c_saldo.currency_code) = p_moneda_funcional ) THEN
                     lv_importe_usd := 0;

                  ----------------------------------------------------------------------
                  --LEO, 04-10-2007
                  -- cambios porque si existia un recibo en pesos para una cuenta ACCIONISTA
                  -- el mismo no se mostraba en las columnas de DOLARES
                  ----------------------------------------------------------------------
-- 14/04/2020 Concurso ACCIONISTAS
--                  IF ( c_saldo.cuit_type in ('ACCIONISTA','ACCIONISTAS') ) THEN
                  IF ( c_saldo.cuit_type in ('ACCIONISTA','ACCIONISTAS') AND FND_PROFILE.VALUE('ORG_ID')<>2164) THEN

                      lv_cambio_accionista_usd:=1;
                      BEGIN
                         SELECT conversion_rate
                         INTO lv_cambio_accionista_usd
                         FROM gl_daily_rates_v gdr
                         WHERE from_currency       = 'PES'
                               AND to_currency     = 'USD'
                               AND conversion_date = c_saldo.trx_date
                               AND conversion_type = '1000'; -- tipo de cambo accionistas
                      EXCEPTION
                         WHEN others THEN
                             BEGIN
                                 SELECT conversion_rate
                                 INTO lv_cambio_accionista_usd
                                 FROM gl_daily_rates_v gdr
                                 WHERE gdr.from_currency   = 'PES'
                                       AND gdr.to_currency     = 'USD'
                                       AND gdr.conversion_type = '1000' -- tipo de cambo accionistas
                                       AND gdr.conversion_date =
                						(SELECT max(gdr1.conversion_date)
                						 FROM gl_daily_rates_v gdr1
                						 WHERE gdr1.from_currency       = 'PES'
                						       AND to_currency          = 'USD'
                						       AND gdr1.conversion_type = '1000' -- tipo de cambo accionistas
                						       AND gdr1.conversion_date < c_saldo.trx_date);
                             EXCEPTION
                                WHEN OTHERS THEN
                                    lv_cambio_accionista_usd := 1;
                             END;
                      END;
                      lv_importe_accionista_usd := c_saldo.AMOUNT * lv_cambio_accionista_usd;
                  END IF;
                  ----------------------------------------------------------------------
                  --LEO, 04-10-2007
                  -- cambios porque si existia un recibo en pesos para una cuenta ACCIONISTA
                  -- el mismo no se mostraba en las columnas de DOLARES
                  ----------------------------------------------------------------------

                ELSE
                     lv_importe_usd := c_saldo.AMOUNT ;
                END IF;

              END IF; --> FIN de Solo Pendientes

              IF ( lv_importe_usd is NOT NULL AND lv_importe_usd != 0 ) THEN

-- 14/04/2020 Concurso ACCIONISTAS
--     	         IF ( c_saldo.cuit_type in ('ACCIONISTA','ACCIONISTAS') ) THEN
     	         IF ( c_saldo.cuit_type in ('ACCIONISTA','ACCIONISTAS') AND FND_PROFILE.VALUE('ORG_ID')<>2164) THEN

     	            IF NOT XX_AP_CTACTE_PK.convert_amount
                                          ( p_moneda_funcional
                                          , c_saldo.currency_code_aplic
                                          , c_saldo.trx_date
                                          , p_conversion_type
                                          , lv_importe_usd
                                          , LV_DOLAR_AMOUNT
                                          , lv_errmsg
                                          ) THEN
                       lv_importe_usd := 0;
     	            END IF;

                    lv_importe_usd := LV_DOLAR_AMOUNT;

     	         ELSE
     	            --
     	            -- No es Accionista
     	            -- ----------------
 	            lv_importe_usd := lv_importe_usd /
                                      nvl(c_saldo.EXCHANGE_RATE_APLIC,1);
     	         END IF; --> FIN de Accionistas

              END IF; --> FIN de importe_usd is NOT NULL

            ELSE
------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
              -- 14/03/2011  EUR  ACCIONISTAS  -inicio-
              -- LEO, agrego esta condicion para procesar lotes moneda extrangera <> USD para accionistas
              -- si existe un lote en moneda extrangera <> USD hay que pasarlo a USD en caso que se trate de un accionista
              -- ***************************************
              -- * Moneda del LOTE = Moneda Extranjera *
              -- ***************************************
              IF ( nvl(c_saldo.currency_code_aplic,c_saldo.currency_code) = p_moneda_funcional ) THEN
                   lv_importe_usd := 0;
              ELSE
-- 14/04/2020 Concurso ACCIONISTAS
--                  IF ( c_saldo.cuit_type NOT IN ('ACCIONISTA','ACCIONISTAS') ) THEN
                  IF ( c_saldo.cuit_type NOT IN ('ACCIONISTA','ACCIONISTAS') AND FND_PROFILE.VALUE('ORG_ID')<>2164) THEN

                      IF ( nvl(p_pendiente_flag,'N') = 'Y' ) THEN
                        lv_importe_usd := c_saldo.AMOUNT_DUE_REMAINING;
                      ELSE
                        lv_importe_usd := c_saldo.AMOUNT;
                      END IF; --> FIN de Solo Pendientes

                  ELSE
                      lv_cambio_accionista_usd:=1;
                      BEGIN
                         SELECT conversion_rate
                         INTO lv_cambio_accionista_usd
                         FROM gl_daily_rates_v gdr
                         WHERE from_currency       = 'PES'
                               AND to_currency     = 'USD'
                               AND conversion_date = c_saldo.trx_date
                               AND conversion_type = '1000'; -- tipo de cambo accionistas
                      EXCEPTION
                         WHEN others THEN
                             BEGIN
                                 SELECT conversion_rate
                                 INTO lv_cambio_accionista_usd
                                 FROM gl_daily_rates_v gdr
                                 WHERE gdr.from_currency   = 'PES'
                                       AND gdr.to_currency     = 'USD'
                                       AND gdr.conversion_type = '1000' -- tipo de cambo accionistas
                                       AND gdr.conversion_date =
                						(SELECT max(gdr1.conversion_date)
                						 FROM gl_daily_rates_v gdr1
                						 WHERE gdr1.from_currency       = 'PES'
                						       AND to_currency          = 'USD'
                						       AND gdr1.conversion_type = '1000' -- tipo de cambo accionistas
                						       AND gdr1.conversion_date < c_saldo.trx_date);
                             EXCEPTION
                                WHEN OTHERS THEN
                                    lv_cambio_accionista_usd := 1;
                             END;
                      END;

                      IF ( nvl(p_pendiente_flag,'N') = 'Y' ) THEN
                        --lv_importe_usd := c_saldo.AMOUNT_DUE_REMAINING;
                        lv_importe_usd :=  c_saldo.AMOUNT_DUE_REMAINING * c_saldo.EXCHANGE_RATE * lv_cambio_accionista_usd;
                      ELSE
                        --lv_importe_usd := c_saldo.AMOUNT;
                        lv_importe_usd := c_saldo.AMOUNT * c_saldo.EXCHANGE_RATE * lv_cambio_accionista_usd;
                      END IF; --> FIN de Solo Pendientes

                  END IF;

              END IF; --> FIN de Moneda de APlicacion = Moneda Funcional
/*
              IF ( nvl(c_saldo.currency_code_aplic
                      ,c_saldo.currency_code) = p_moneda_funcional ) THEN
                   lv_importe_usd := 0 ;
              ELSE
                   IF ( nvl(p_pendiente_flag,'N') = 'Y' ) THEN
                        lv_importe_usd := c_saldo.AMOUNT_DUE_REMAINING;
                   ELSE
                        lv_importe_usd := c_saldo.AMOUNT;
                   END IF; --> FIN de Solo Pendientes
              END IF; --> FIN de Moneda de Aplicacion = Moneda Funcional
*/


            END IF; --> FIN de Moneda del Lote = Moneda Funcional

        ELSE

            -- *****************************************
            -- * NO ES UN LOTE -> NO IMPORTA EL ORIGEN *
            -- *****************************************

            -- Moneda de TRX = Moneda Funcional
            -- ================================
            IF ( c_saldo.currency_code = p_moneda_funcional ) THEN

      	       IF ( nvl(p_pendiente_flag,'N') = 'Y' ) THEN

                  -- ****************************
                  -- * Analizo si es Accionista *
                  -- ****************************
                  -- Leo 13/08/2009, agrego la condicion por tipos de comprobantes AJ ACC para ajustar los pesos de las ctas de accionistas sin tocar los dolares
                  --IF ( c_saldo.cuit_type in ('ACCIONISTA','ACCIONISTAS') ) THEN
-- 14/04/2020 Concurso ACCIONISTAS
--                  IF (c_saldo.cuit_type IN ('ACCIONISTA','ACCIONISTAS') AND c_saldo.trx_type_name NOT IN ('ND AJ ACC','NC AJ ACC')) THEN
                  IF (c_saldo.cuit_type IN ('ACCIONISTA','ACCIONISTAS') AND c_saldo.trx_type_name NOT IN ('ND AJ ACC','NC AJ ACC') AND FND_PROFILE.VALUE('ORG_ID')<>2164) THEN

            	       IF NOT XX_AP_CTACTE_PK.convert_amount
                                            ( c_saldo.currency_code
                                            , 'USD'
                                            , c_saldo.trx_date
                                            , p_conversion_type
                                            , c_saldo.ACCTD_AMOUNT_DUE_REMAINING
                                            , lv_importe_usd
                                            , lv_errmsg
                                            ) THEN
                        lv_importe_usd := 0;
       	              END IF;

     	          ELSE
                      lv_importe_usd := 0;
                  END IF; --> FIN de Accionistas

               ELSE

                  -- Entre Fechas
                  -- ============

                  -- ****************************
                  -- * Analizo si es Accionista *
                  -- ****************************
                  -- Leo 13/08/2009, agrego la condicion por tipos de comprobantes AJ ACC para ajustar los pesos de las ctas de accionistas sin tocar los dolares
                  --IF ( c_saldo.cuit_type in ('ACCIONISTA','ACCIONISTAS') ) THEN
-- 14/04/2020 Concurso ACCIONISTAS
--                  IF (c_saldo.cuit_type IN ('ACCIONISTA','ACCIONISTAS') AND c_saldo.trx_type_name NOT IN ('ND AJ ACC','NC AJ ACC')) THEN
                  IF (c_saldo.cuit_type IN ('ACCIONISTA','ACCIONISTAS') AND c_saldo.trx_type_name NOT IN ('ND AJ ACC','NC AJ ACC')  AND FND_PROFILE.VALUE('ORG_ID')<>2164) THEN

       	             IF NOT XX_AP_CTACTE_PK.convert_amount
                                                ( c_saldo.currency_code
                                                , 'USD'
                                                , c_saldo.trx_date
                                                , p_conversion_type
                                                , c_saldo.AMOUNT
                                                , lv_importe_usd
                                                , lv_errmsg
                                                ) THEN
                        lv_importe_usd := 0;
       	             END IF;

     	          ELSE
                     lv_importe_usd := 0 ;
                  END IF; --> FIN de Accionistas

               END IF; --> FIN de Solo Pendientes

            ELSE

            -- *************************************
            -- * Moneda de TRX = Moneda Extranjera *
            -- *************************************
   	        IF ( nvl(p_pendiente_flag,'N') = 'Y' ) THEN
                    --29/11/2011 LEO agrego esta condicion para los casos de accionistas con comprobantes en moneda diferente de PES y USD
                    --               primero paso el importe a pesos y luego le aplico el tipo cambio accionista para pasarlo a USD
-- 14/04/2020 Concurso ACCIONISTAS
--                    IF c_saldo.cuit_type IN ('ACCIONISTA','ACCIONISTAS') AND c_saldo.currency_code<>'USD' THEN
                    IF c_saldo.cuit_type IN ('ACCIONISTA','ACCIONISTAS') AND c_saldo.currency_code<>'USD' AND FND_PROFILE.VALUE('ORG_ID')<>2164 THEN

                        lv_importe_aux := c_saldo.AMOUNT_DUE_REMAINING * nvl(c_saldo.exchange_rate,1);
       	                IF NOT XX_AP_CTACTE_PK.convert_amount
                                                ( 'PES'
                                                , 'USD'
                                                , c_saldo.trx_date
                                                , p_conversion_type
                                                , lv_importe_aux
                                                , lv_importe_usd
                                                , lv_errmsg
                                                ) THEN
                            lv_importe_usd := 0;
       	                END IF;
                    ELSE
                        lv_importe_usd := c_saldo.AMOUNT_DUE_REMAINING ;
                    END IF;


               ELSE
                    --29/11/2011 LEO agrego esta condicion para los casos de accionistas con comprobantes en moneda diferente de PES y USD
                    --               primero paso el importe a pesos y luego le aplico el tipo cambio accionista para pasarlo a USD
-- 14/04/2020 Concurso ACCIONISTAS
--                    IF c_saldo.cuit_type IN ('ACCIONISTA','ACCIONISTAS') AND c_saldo.currency_code<>'USD' THEN
                    IF c_saldo.cuit_type IN ('ACCIONISTA','ACCIONISTAS') AND c_saldo.currency_code<>'USD'  AND FND_PROFILE.VALUE('ORG_ID')<>2164 THEN

                        lv_importe_aux := c_saldo.AMOUNT * nvl(c_saldo.exchange_rate,1);
       	                IF NOT XX_AP_CTACTE_PK.convert_amount
                                                ( 'PES'
                                                , 'USD'
                                                , c_saldo.trx_date
                                                , p_conversion_type
                                                , lv_importe_aux
                                                , lv_importe_usd
                                                , lv_errmsg
                                                ) THEN
                            lv_importe_usd := 0;
       	                END IF;
                    ELSE
                        lv_importe_usd := c_saldo.AMOUNT ;
                    END IF;

               END IF; --> FIN de Solo Pendientes

            END IF;

        END IF; --> FIN de source = 'AR' AND trx_type = 'LOTE'

	----------------------------------------------------------------------
	--LEO, 04-10-2007
	-- cambios porque si existia un recibo en pesos para una cuenta ACCIONISTA
        -- el mismo no se mostraba en las columnas de DOLARES
	----------------------------------------------------------------------
        --lv_tot_imp_usd := lv_tot_imp_usd + lv_importe_usd ;
        lv_tot_imp_usd := lv_tot_imp_usd + lv_importe_usd + lv_importe_accionista_usd;

        xx_debug_pk.debug('XX_AP_CTACTE_PK --> Trx_Number: '||c_saldo.trx_Number||' - Moneda: '||c_saldo.currency_code||' - Importe_USD: '||lv_Importe_USD||' - Total Importe_USD: '||lv_tot_imp_usd);

    END LOOP;

    x_saldo_inicial_usd := lv_tot_imp_usd;

    xx_debug_pk.debug ('- get_saldo_inicial_usd ' );
    RETURN(TRUE);

 EXCEPTION
      WHEN others THEN
           x_errmsg := 'Error al recuperar el saldo Inicial en USD';
           xx_debug_pk.debug ('- get_saldo_inicial_usd '
                            || x_errmsg);
           return(FALSE);
 END get_saldo_inicial_usd ;


PROCEDURE Borrar_Tabla_Temp
IS
BEGIN

	delete from XX_ar_cuit_tmp;

END;

FUNCTION get_moneda_funcional ( x_moneda_funcional OUT VARCHAR2
                              , x_errmsg           OUT VARCHAR2
                              ) RETURN BOOLEAN
 IS
 BEGIN

    SELECT currency_code
      INTO x_moneda_funcional
      FROM gl_ledgers	  gsob
         , ap_system_parameters	  asp
     WHERE gsob.ledger_id = asp.SET_OF_BOOKS_ID ;

     RETURN(TRUE);

 EXCEPTION
      WHEN others THEN
           x_errmsg := 'Error al recuperar la Moneda Funcional.';
           RETURN(FALSE);
 END get_moneda_funcional;

 FUNCTION get_conversion_type ( x_conversion_type  OUT VARCHAR2
                              , x_errmsg           OUT VARCHAR2
                              ) RETURN BOOLEAN
 IS
 BEGIN

    SELECT conversion_type
      INTO x_conversion_type
      FROM GL_DAILY_CONVERSION_TYPES
     WHERE user_conversion_type = 'Accionista';

    RETURN(TRUE);

 EXCEPTION
      WHEN others THEN
           x_errmsg := 'Error al recuperar el Tipo de Conversion Accionista';
           RETURN(FALSE);
 END get_conversion_type;

 -- --------------------------------------------------------------------------
 -- FUNCTION get_tipo_cambio
 --
 -- Obtiene la tasa del Tipo de Cambio para la fecha y la moneda que se pasa
 -- como parametro.
 -- Retorna la tasa del Tipo de Cambio si todo fue bien.
 -- Retorna el nro de Error (SQLCODE) cuando algo fallo.
 -- --------------------------------------------------------------------------
 FUNCTION convert_amount (
                          p_from_currency_code  IN     VARCHAR2
                        , p_to_currency_code    IN     VARCHAR2
                        , p_conversion_date     IN     DATE
                        , p_conversion_type     IN     VARCHAR2
                        , p_amount              IN     NUMBER
                        , x_convert_amount         OUT NUMBER
                        , x_errmsg                 OUT VARCHAR2
                        ) RETURN BOOLEAN
 IS

    lv_tipo_cambio NUMBER;

 BEGIN

    BEGIN
       SELECT conversion_rate
         INTO lv_tipo_cambio
         FROM gl_daily_rates_v gdr
        WHERE from_currency   = p_from_currency_code
          AND to_currency     = p_to_currency_code
          AND conversion_date = p_conversion_date
          AND conversion_type = p_conversion_type;
    EXCEPTION
         WHEN others THEN
              BEGIN
                 SELECT conversion_rate
                   INTO lv_tipo_cambio
                   FROM gl_daily_rates_v gdr
                  WHERE gdr.from_currency   = p_from_currency_code
                    AND gdr.to_currency     = p_to_currency_code
                    AND gdr.conversion_type = p_conversion_type
                    AND gdr.conversion_date =
                      ( SELECT max(gdr1.conversion_date)
                          FROM gl_daily_rates_v gdr1
                         WHERE gdr1.from_currency   = gdr.from_currency
                           AND gdr1.conversion_type = gdr.conversion_type
                           AND gdr1.conversion_date < p_conversion_date ) ;
              EXCEPTION
                   WHEN others THEN
                        x_errmsg := 'Error al recuperar el Tipo de '||
                                    'Conversion Accionista desde la moneda '||
                                     p_from_currency_code||' a la moneda '||
                                     p_to_currency_code||' para la fecha '||
                                     to_char(p_conversion_date)||' o anterior.';
                        RETURN(FALSE);
              END;
    END;

    x_convert_amount := p_amount * lv_tipo_cambio ;

    RETURN(TRUE);

 EXCEPTION
      WHEN others THEN
           x_errmsg := 'Error al recuperar el Tipo de Conversion Accionista';
           RETURN(FALSE);
 END convert_amount ;



FUNCTION convert_amount_NUMBER (
                          p_from_currency_code  IN     VARCHAR2
                        , p_to_currency_code    IN     VARCHAR2
                        , p_conversion_date     IN     DATE
                        , p_conversion_type     IN     VARCHAR2
                        , p_amount              IN     NUMBER
                        ) RETURN NUMBER
 IS

    lv_tipo_cambio NUMBER;
    lv_convert_amount NUMBER;

 BEGIN

    BEGIN
       SELECT conversion_rate
         INTO lv_tipo_cambio
         FROM gl_daily_rates_v gdr
        WHERE from_currency   = p_from_currency_code
          AND to_currency     = p_to_currency_code
          AND conversion_date = p_conversion_date
          AND conversion_type = p_conversion_type;
    EXCEPTION
         WHEN others THEN
              BEGIN
                 SELECT conversion_rate
                   INTO lv_tipo_cambio
                   FROM gl_daily_rates_v gdr
                  WHERE gdr.from_currency   = p_from_currency_code
                    AND gdr.to_currency     = p_to_currency_code
                    AND gdr.conversion_type = p_conversion_type
                    AND gdr.conversion_date =
                      ( SELECT max(gdr1.conversion_date)
                          FROM gl_daily_rates_v gdr1
                         WHERE gdr1.from_currency   = gdr.from_currency
                           AND gdr1.conversion_type = gdr.conversion_type
                           AND gdr1.conversion_date < p_conversion_date ) ;
              EXCEPTION
                   WHEN others THEN
                        RETURN(p_amount);
              END;
    END;

    lv_convert_amount := Round(p_amount * lv_tipo_cambio,2) ;

    RETURN(lv_convert_amount);

 EXCEPTION
      WHEN others THEN
           RETURN(p_amount);
 END convert_amount_NUMBER ;





 FUNCTION get_moneda_funcional RETURN VARCHAR2
 IS

   lv_moneda_funcional VARCHAR2(15);

 BEGIN

    SELECT currency_code
      INTO lv_moneda_funcional
      FROM gl_ledgers	  gsob
         , ap_system_parameters	  asp
     WHERE gsob.ledger_id = asp.SET_OF_BOOKS_ID ;

    RETURN(lv_moneda_funcional);

 EXCEPTION
      WHEN others THEN
           lv_moneda_funcional := NULL;
           RETURN(lv_moneda_funcional);
 END get_moneda_funcional;

 -------------------------------------------------------------------------
 -- Funcion Get_CUIT_TYPE obtiene el Tipo del Cliente y/o
 -- del Proveedor dado un vendor o un customer ID
 -------------------------------------------------------------------------
 FUNCTION  Get_CUIT_TYPE ( p_vendor_id             IN     number
                         , p_customer_id           IN     number
                         , p_vendor_type              OUT varchar2
                         , p_customer_type            OUT varchar2
                         , p_errmsg                   OUT varchar2
                         ) RETURN BOOLEAN
 IS
 BEGIN
   --
   -- Obtengo el Vendor_Type si existe
   --
   BEGIN
      SELECT pv.vendor_type_lookup_code          CUIT_TYPE
        INTO p_vendor_type
        FROM ap_suppliers pv
       WHERE pv.vendor_id = p_vendor_id;
   EXCEPTION
        WHEN NO_DATA_FOUND THEN
             p_vendor_type := NULL;
        WHEN OTHERS THEN
             p_errmsg := 'Get_CUIT_Type: Error al obtener el '||
                         'Vendor_Type_Lookup_Code - '|| sqlerrm;
   END;

   --
   -- Obtengo el Customer_Type si existe
   --
   BEGIN
      SELECT hca.customer_class_code
      INTO p_customer_type
      FROM hz_parties  hp
          ,hz_cust_accounts hca
      WHERE hca.party_id = hp.party_id
      AND hca.cust_account_id = p_customer_id;

   EXCEPTION
        WHEN NO_DATA_FOUND THEN
             p_customer_type := NULL;
        WHEN OTHERS THEN
             p_errmsg := 'Get_CUIT_Type: Error al obtener el '||
                         'Customer_Class_Code - '|| sqlerrm;
   END;

   return true;

 END Get_CUIT_TYPE;


FUNCTION amount_c_ap_ch ( p_check_id IN NUMBER) RETURN NUMBER
IS
  l_amount   NUMBER;
BEGIN
SELECT Sum(a.Transaction_Currency)
INTO l_amount
FROM
(
SELECT sum(aid.amount)         Transaction_Currency
FROM  ap_invoice_payments_all         aip
     , ap_invoice_distributions_all    aid
WHERE 1=1
  AND aip.check_id = p_check_id
  AND NOT EXISTS (SELECT *
-- FGBM No vamos a utilizar la vista de FF descriptivo en estos casos
--                    FROM ap_invoice_lines_all_dfv ail_dfv
                      FROM ap_invoice_lines_all     ail
-- FGBM No hace falta ir a la distribución para saber que es de corredores
--                       , ap_invoice_distributions_all aid2
                   WHERE 1=1
-- FGBM Saco todos los joins innecesarios
--                     AND ail_dfv.row_id           = ail.rowid
--                     AND ail_dfv.XX_AP_CHECK_ID   is not null
--                     AND aid2.invoice_id          = aid.invoice_id
--                     AND ail.invoice_id           = aid2.invoice_id
--                     AND ail.line_number          = aid2.invoice_line_number
                     AND ail.invoice_id          = aid.invoice_id
                     AND ail.attribute1          is not null
                     AND ail.attribute_category  = 'Corredores')
  AND aid.line_type_lookup_code  = 'AWT'
  AND aid.amount                 <>  0
  AND aid.awt_invoice_payment_id = aip.invoice_payment_id
GROUP BY aip.check_id
UNION
SELECT sum(aid.amount)         Transaction_Currency
  FROM ap_invoice_payments_all         aip
     , ap_invoice_distributions_all    aid
--     , ap_invoice_distributions_all    aid2
     , ap_invoice_payments_all         aip2
     , ap_invoice_lines_all            ail
WHERE 1=1
   AND aip2.check_id = p_check_id
-- FGBM No hace falta ir hasta la distribución para saber que es una Factura de Corredores
--   AND aid2.invoice_id            = aip2.invoice_id
   --AND aid2.attribute_category    = 'Corredores'   ( Ya estaba comentado)
--   AND aid2.invoice_id            = ail.invoice_id
--   AND aid2.invoice_line_number   = ail.line_number
   AND ail.invoice_id             = aip2.invoice_id
   AND ail.attribute_category     = 'Corredores'
--  FGBM Para ir a las facturas originales estas yendo desde el registro de líneas de facturas
-- por lo cual el TO_NUMBER hay que aplicarlo a la columna attribute,
-- para que se utilice el índice de la AP_INVOICE_PAYMENTS
--   AND to_char (aip.check_id)     = ail.attribute1    --aid2_dfv.XX_AP_CHECK_ID
   AND aip.check_id               = to_number(ail.attribute1)    --aid2_dfv.XX_AP_CHECK_ID
   AND aid.awt_invoice_payment_id = aip.invoice_payment_id
   AND aid.line_type_lookup_code  = 'AWT'
   AND aid.amount                 <> 0
GROUP BY aip2.check_id
) a
;

/*
SELECT Sum(a.Transaction_Currency)
INTO l_amount
FROM
(
SELECT sum(aid.amount)         Transaction_Currency
 FROM  ap_invoice_payments_all         aip
     , ap_invoice_distributions_all    aid
WHERE 1=1
  AND aip.check_id = p_check_id
  AND NOT EXISTS (SELECT *
                    FROM ap_invoice_lines_all_dfv ail_dfv
                       , ap_invoice_lines_all     ail
                       , ap_invoice_distributions_all aid2
                   WHERE 1=1
                     AND ail_dfv.row_id           = ail.rowid
                     AND ail_dfv.XX_AP_CHECK_ID   is not null
                     AND aid2.invoice_id          = aid.invoice_id
                     AND ail.invoice_id           = aid2.invoice_id
                     AND ail.line_number          = aid2.invoice_line_number
                     AND ail.attribute_category  = 'Corredores')
  AND aid.line_type_lookup_code  = 'AWT'
  AND aid.amount                 <>  0
  AND aid.awt_invoice_payment_id = aip.invoice_payment_id
GROUP BY aip.check_id
UNION
SELECT sum(aid.amount)         Transaction_Currency
  FROM ap_invoice_payments_all         aip
     , ap_invoice_distributions_all    aid
     , ap_invoice_distributions_all    aid2
     , ap_invoice_payments_all         aip2
     , ap_invoice_lines_all            ail
 WHERE 1=1
   AND aip2.check_id = p_check_id
   AND to_char (aip.check_id)     = ail.attribute1    --aid2_dfv.XX_AP_CHECK_ID
   AND aid2.invoice_id            = aip2.invoice_id
   --AND aid2.attribute_category    = 'Corredores'
   AND aid2.invoice_id            = ail.invoice_id
   AND aid2.invoice_line_number   = ail.line_number
   AND ail.attribute_category    = 'Corredores'
   AND aid.line_type_lookup_code  = 'AWT'
   AND aid.amount                 <> 0
   AND aid.awt_invoice_payment_id = aip.invoice_payment_id
GROUP BY aip2.check_id
) a
;
*/

  RETURN(l_amount);

EXCEPTION
     WHEN no_data_found THEN
          RETURN(0);
     WHEN others THEN
          RETURN(0);
END amount_c_ap_ch;


PROCEDURE Grabar_Tabla_Temp (p_customer_id in number
, p_vendor_id in number
, p_corredor_id in number
, p_fecha_desde in date default null
, p_fecha_hasta in date default null
, p_solo_pendientes in varchar2 default 'N'
, p_moneda in varchar2 default null
, p_org_id in number default null
, p_documento_interno in varchar2 default null)
IS


CURSOR c_ar (p_customer_id number) is
 SELECT hca.orig_system_reference     CUIT,
	hca.cust_account_id                 CUIT_ID,
	hp.party_name                       CUIT_NAME,
	hca.customer_class_code             CUIT_TYPE,
	flv.meaning                         CUIT_TYPE_DSP,
	aps.customer_site_use_id            SITE_ID,
  site.location			                  SITE,
 	null          			                PAYMENT_SCHEDULE_ID,
	sum(amount_due_original )           AMOUNT,
	sum(amount_due_original * nvl (c.exchange_rate,1)) ACCTD_AMOUNT,
	sum(amount_due_remaining  )         AMOUNT_DUE_REMAINING,
	sum(acctd_amount_due_remaining)	    ACCTD_AMOUNT_DUE_REMAINING,
	c.batch_date                        TRX_DATE ,
  NULL                                FECHA_REGISTRO_INTERNO,                   -- 15/08/2017
	d.name                              TRX_TYPE_NAME,
	c.name                              TRX_NUMBER,
        NULL	                            AGREEMENT,
-----------------------------------------------------------------------
--RECIBOS GRUPO ESTRELLA
--	c.batch_date                        DUE_DATE,
--  cambio para que todos los recibos muestren como fecha de vto la del primero de los cheques entregados en el mismo
--	decode(d.name,'QESA Compensacion',(get_deposit_date_estrella ( c.batch_date, C.batch_id)),c.batch_date)                        DUE_DATE,
	bolinf.xx_ap_ctacte_pk.get_deposit_date_estrella (c.batch_date, C.batch_id)                        DUE_DATE,
-----------------------------------------------------------------------
	C.batch_id                          TRX_ID,
	'LOTE'                              TRX_TYPE,
	'AR'                                SOURCE,
        decode( c.currency_code
              , 'P$U','PES'
              , c.currency_code)            CURRENCY_CODE,
        c_dfv.xx_ar_moneda_aplic            CURRENCY_CODE_APLIC,
	c.exchange_rate_type                EXCHANGE_RATE_TYPE,
    c.exchange_rate                     EXCHANGE_RATE,
  c_dfv.xx_ar_tipo_cambio_aplic_orig  cotizacion_cobro, --  04/02/2016         cotizacion de cobro
        c_dfv.xx_ar_tipo_cambio_aplic       EXCHANGE_RATE_APLIC,
	c.exchange_date                     EXCHANGE_DATE,
	c.attribute6			    PLANTA,
        'N'                                 DOCUMENTO_INTERNO,
	NULL			  	    SALESREP_ID,
	aps.org_id                          ORG_ID,
	' '                                 XX_AR_COMPR_NRO,
	' '                                 XX_AR_REMIT_NRO,
	0                                   XX_AR_IMP_TOTAL
   FROM fnd_lookup_values_vl        flv,
        hz_parties                  hp,
        hz_cust_accounts            hca,
	hz_cust_site_uses_all       site,
	ar_payment_schedules_all    aps,
        ar_cash_Receipts_all        rec,
	ar_cash_receipt_history_all b,
        ar_batches_all_dfv          c_dfv,
	ar_batches_all              c,
	ar_batch_sources_all        d
  WHERE c_dfv.row_id = c.rowid
    AND flv.lookup_type = 'CUSTOMER CLASS'
    AND CLASS LIKE 'PMT'
    AND rec.cash_Receipt_id not in
		(select hist.cash_Receipt_id from ar_cash_receipt_history_all hist
			WHERE HIST.CASH_rECEIPT_ID = REC.CASH_RECEIPT_ID AND
			HIST.STATUS = 'REVERSED' AND
			CURRENT_RECORD_FLAG = 'Y')
    AND flv.lookup_code            = hca.customer_class_code
    AND hca.cust_account_id        = aps.customer_id
    AND aps.customer_site_use_id   = site.site_use_id
    AND b.first_posted_record_flag = 'Y'
    AND rec.cash_receipt_id        = aps.cash_receipt_id
    AND d.BATCH_SOURCE_ID          = c.BATCH_SOURCE_ID
    AND b.cash_receipt_id          = aps.cash_receipt_id
    AND b.batch_id                 = c.batch_id
    AND c.TYPE like 'MANUAL%'
    AND hca.party_id               = hp.party_id
    AND hca.cust_account_id        = p_customer_id
  GROUP BY hca.orig_system_reference,
	hca.cust_account_id,
        hp.party_name ,
	aps.customer_site_use_id,
	site.location,
	hca.customer_class_code,
        flv.meaning,
	c.batch_date,
	d.name,
	c.name,
	c.attribute6,
-----------------------------------------------------------------------
--RECIBOS GRUPO ESTRELLA
--	c.batch_date                        DUE_DATE,
--  cambio para que todos los recibos muestren como fecha de vto la del primero de los cheques entregados en el mismo
--	decode(d.name,'QESA Compensacion',(get_deposit_date_estrella ( c.batch_date, C.batch_id)),c.batch_date),
	bolinf.xx_ap_ctacte_pk.get_deposit_date_estrella (c.batch_date, C.batch_id),
-----------------------------------------------------------------------
	c.batch_id,
	'REC',
	'AR',
        decode( c.currency_code
              , 'P$U','PES'
              , c.currency_code) ,
        c_dfv.xx_ar_moneda_aplic ,
	c.EXCHANGE_RATE_TYPE,
    c.exchange_rate,
  c_dfv.xx_ar_tipo_cambio_aplic_orig, --  04/02/2016         cotizacion de cobro
        c_dfv.xx_ar_tipo_cambio_aplic  ,
	c.EXCHANGE_date,
	aps.org_id
UNION ALL
SELECT  hca.orig_system_reference     CUIT,
	hca.cust_account_id                 CUIT_ID,
	hp.party_name                       CUIT_NAME,
	hca.customer_class_code             CUIT_TYPE,
	flv.meaning                         CUIT_TYPE_DSP,
	aps.customer_site_use_id            SITE_ID,
    site.location						SITE,
 	null          			            PAYMENT_SCHEDULE_ID,
	apl.amount_applied                  AMOUNT,
	apl.amount_applied * nvl(c.exchange_rate,1) ACCTD_AMOUNT,
	0         		   	 				AMOUNT_DUE_REMAINING,
	0                           	    ACCTD_AMOUNT_DUE_REMAINING,
	apl.apply_date                      TRX_DATE ,
  NULL                                FECHA_REGISTRO_INTERNO,                   -- 15/08/2017
	'AJ. RECIBO'                        TRX_TYPE_NAME,
	c.name||' - AJ'                     TRX_NUMBER,
    NULL	                            AGREEMENT,
	apl.apply_date                      DUE_DATE,
	NULL                                TRX_ID,
	'AJ. RECIBO'                        TRX_TYPE,
	'AR'                                SOURCE,
     decode( c.currency_code
             , 'P$U','PES'
             , c.currency_code)         CURRENCY_CODE,
     decode( c.currency_code
             , 'P$U','PES'
             , c.currency_code)         CURRENCY_CODE_APLIC, -- c_dfv.xx_ar_moneda_aplic            CURRENCY_CODE_APLIC,
	c.exchange_rate_type                EXCHANGE_RATE_TYPE,
	c.exchange_rate                     EXCHANGE_RATE,
  null  cotizacion_cobro, --  04/02/2016         cotizacion de cobro
	c.exchange_rate                     EXCHANGE_RATE_APLIC, -- c_dfv.xx_ar_tipo_cambio_aplic       EXCHANGE_RATE_APLIC,
	c.exchange_date                     EXCHANGE_DATE,
	c.attribute6			    		PLANTA,
    'N'                                 DOCUMENTO_INTERNO,
	NULL								SALESREP_ID,
	aps.org_id                          ORG_ID,
	' '                                 XX_AR_COMPR_NRO,
	' '                                 XX_AR_REMIT_NRO,
	0                                   XX_AR_IMP_TOTAL
FROM ar_receivable_applications_ALL apl
    ,ar_payment_schedules_ALL       aps
    ,ar_cash_receipts_ALL           cheq
    ,hz_parties                     hp
    ,hz_cust_accounts               hca
    ,hz_cust_site_uses_all          site
    ,ar_cash_receipt_history_ALL    hist
    ,ar_batches_ALL                 c
    ,fnd_lookup_values_vl           flv
WHERE apl.payment_schedule_id = aps.payment_schedule_id
      AND aps.cash_receipt_id = cheq.cash_receipt_id
      AND hist.cash_receipt_id = cheq.cash_receipt_id
      AND c.batch_id = hist.batch_id
      AND hca.cust_account_id = aps.customer_id
      AND aps.customer_site_use_id = site.site_use_id
      AND flv.lookup_code = hca.customer_class_code
      AND flv.lookup_type = 'CUSTOMER CLASS'
      AND hist.first_posted_record_flag = 'Y'
      AND apl.display = 'Y'
      AND apl.status = 'ACTIVITY'
      AND hca.party_id = hp.party_id
      AND hca.cust_account_id = p_customer_id
UNION ALL
SELECT hca.orig_system_reference           CUIT,
       hca.cust_account_id                 CUIT_ID,
       hp.party_name                       CUIT_NAME,
       hca.customer_class_code             CUIT_TYPE,
       flv.meaning                         CUIT_TYPE_DSP,
       aps.customer_site_use_id            SITE_ID,
       site.location			                 SITE,
       aps.payment_schedule_id             PAYMENT_SCHEDULE_ID,
       amount_due_original                 AMOUNT,
       amount_due_original * nvl (aps.exchange_rate,1) ACCTD_AMOUNT,
       amount_due_remaining                AMOUNT_DUE_REMAINING,
       acctd_amount_due_remaining          ACCDT_AMOUNT_DUE_REMAINING,
       aps.trx_date                        TRX_DATE ,
       NULL                                FECHA_REGISTRO_INTERNO,              -- 15/08/2017
       type.name		                       TRX_TYPE_NAME,
       aps.trx_number                      TRX_NUMBER,
       --TRX.attribute3			   AGREEMENT,                          Leo 13/08/2009 agrego nvl para facturacion aav
       --Nvl(TRX.attribute3,trx.INTERFACE_HEADER_ATTRIBUTE1)			   AGREEMENT,   Leo  19/02/2018 agrego Decode para facturas expo VIC
       Nvl(TRX.attribute3,trx.INTERFACE_HEADER_ATTRIBUTE1)||Decode(Nvl(trx.purchase_order,'NULO'),'NULO','',' / '||trx.purchase_order) AGREEMENT,
       due_date                            DUE_DATE,
       aps.customer_trx_id		   TRX_ID,
       decode(class,'PMT','REC',
                    'CM','NC',
                    'DM','ND','INV')       TRX_TYPE,
       'AR'                                SOURCE,
       decode( aps.invoice_currency_code
             , 'P$U','PES'
             , aps.invoice_currency_code)  CURRENCY_CODE,
       NULL                                CURRENCY_CODE_APLIC,
       aps.exchange_rate_type              EXCHANGE_RATE_TYPE,
       aps.exchange_rate                   EXCHANGE_RATE,
       null  cotizacion_cobro, --  04/02/2016         cotizacion de cobro
       NULL                                EXCHANGE_RATE_APLIC,
       aps.exchange_date                   EXCHANGE_DATE,
       trx.attribute1			   PLANTA,
       'N'                                 DOCUMENTO_INTERNO,
       trx.primary_Salesrep_id	      	   SALESREP_ID,
       aps.org_id                          ORG_ID,
       Nvl(trx.attribute10,' ')            XX_AR_COMPR_NRO,
       Nvl(trx.attribute9,' ')             XX_AR_REMIT_NRO,
       To_Number(Nvl(trx.attribute12,'0')) XX_AR_IMP_TOTAL
  FROM fnd_lookup_values_vl     flv,
       hz_parties               hp,
       hz_cust_accounts         hca,
       hz_cust_site_uses_all    site,
       ra_cust_trx_types_all    type,
       ra_customer_trx_all      trx,
       ar_payment_schedules_all aps
 WHERE flv.lookup_type          = 'CUSTOMER CLASS'
   AND hca.cust_account_id      = p_customer_id
   AND flv.lookup_code          = hca.customer_class_code
   AND aps.customer_trx_id      = trx.customer_trx_id
   AND trx.cust_trx_type_id     = type.cust_trx_type_id
   AND aps.customer_site_use_id = site.site_use_id
   AND class                   != 'PMT'
   AND hca.party_id             = hp.party_id
   AND hca.cust_account_id      = aps.customer_id
   --AND TYPE.ACCOUNTING_AFFECT_FLAG <> 'N'                -- 25/04/2016 Sacar comprobantes que en TIPO DE COMPROBANTE no tengan en yes el flag ABRIR CTA A COBRAR
   AND Nvl(TYPE.attribute14,'S') <> 'N'                    -- 01/06/2016 No mostrar comprobantes de SECADA y CEREALES
UNION ALL
SELECT hca.orig_system_reference           CUIT,
       hca.cust_account_id                 CUIT_ID,
       hp.party_name                       CUIT_NAME,
       hca.customer_class_code             CUIT_TYPE,
       flv.meaning                         CUIT_TYPE_DSP,
       aps.customer_site_use_id            SITE_ID,
       site.location	                     SITE,
       aps.payment_schedule_id             PAYMENT_SCHEDULE_ID,
       amount                              AMOUNT,
       amount * nvl (exchange_rate,1) 	   ACCTD_AMOUNT,
       NULL                                AMOUNT_DUE_REMAINING,
       NULL                                ACCTD_AMOUNT_DUE_REMAINING,
       apply_date                          TRX_DATE,
       NULL                                FECHA_REGISTRO_INTERNO,              -- 15/08/2017
       act.name 			                     TRX_TYPE_NAME,
       adjustment_number                   TRX_NUMBER,
       NULL			                           AGREEMENT,
       apply_date                          DUE_DATE,
       adjustment_id                       TRX_ID,
       'ADJ'                               TRX_TYPE,
       'AR'                                SOURCE,
       decode( invoice_currency_code
             , 'P$U','PES'
             , invoice_currency_code)      CURRENCY_CODE,
       NULL                                CURRENCY_CODE_APLIC,
       exchange_rate_type                  EXCHANGE_RATE_TYPE,
       exchange_rate                       EXCHANGE_RATE,
       null  cotizacion_cobro, --  04/02/2016         cotizacion de cobro
       NULL                                EXCHANGE_RATE_APLIC,
       exchange_date                       EXCHANGE_DATE,
       aa.attribute1		           PLANTA,
       'N'                                 DOCUMENTO_INTERNO,
       NULL				   SALESREP_ID,
       aps.org_id                          ORG_ID,
	' '                                 XX_AR_COMPR_NRO,
	' '                                 XX_AR_REMIT_NRO,
	0                                   XX_AR_IMP_TOTAL
  FROM fnd_lookup_values_vl     flv,
       hz_parties               hp,
       hz_cust_accounts         hca,
       ar_adjustments_all       aa,
       hz_cust_site_uses_all  	site,
       ar_payment_schedules_all aps,
       ar_receivables_trx_all   act,
       ar_receivables_trx_all_dfv actff
 WHERE flv.lookup_type          = 'CUSTOMER CLASS'
   AND flv.lookup_code          = hca.customer_class_code
   AND hca.cust_account_id      = aps.customer_id
   AND hca.cust_account_id      = p_customer_id
   AND aps.customer_site_use_id = site.site_use_id
   AND aps.payment_schedule_id  = aa.payment_schedule_id
   AND aa.receivables_trx_id    = act.receivables_trx_id
   AND actff.rowid              = act.rowid
--   AND (actff.xx_ar_tipo_trx is null or actff.xx_ar_tipo_trx != 'DM')
   AND hca.party_id             = hp.party_id
   AND NVL(act.attribute4,'N')  = 'S'
   AND aa.status                = 'A'                      -- 05/11/2026 solo ajustes aprobados (excluye rechazados/pendientes)
;



Cursor c_proveedores (p_vendor_id number, p_corredor_id number)
is
SELECT vendor_id
  FROM ap_suppliers
 WHERE p_vendor_id is not null
   AND vendor_id = p_vendor_id
   AND EXISTS (SELECT 1
	     --Que exista AL MENOS un site que indique que NO ES CORREDOR.
                 FROM ap_supplier_sites pvs,
                      po_vendor_sites_all_dfv pvsd
                WHERE pvs.rowid      = pvsd.row_id
                  AND pvs.vendor_id  = p_vendor_id
                  AND pvsd.xx_ap_site_corredor IS NULL
                  AnD rownum < 2)
UNION
SELECT vendor_id
  FROM ap_suppliers
 WHERE p_corredor_id is NOT NULL
   AND p_corredor_id = vendor_id
   AND vendor_type_lookup_code = 'CORREDOR'
UNION
sELECT distinct a.vendor_id
  FROM ap_suppliers a
     , ap_supplier_sites_all b
     , po_vendor_sites_all_dfv c
 WHERE p_corredor_id is NOT NULL
   AND a.vendor_id = b.vendor_id
   AND b.rowid     = c.rowid
   AND vendor_type_lookup_code   IN ('PRODUCTOR','ACOPIADOR')
   AND Exists (select 1
                 from ap_suppliers x
                    , ap_supplier_sites_all xx
  	        where x.vendor_id = p_corredor_id
                  and x.vendor_type_lookup_code  = 'CORREDOR'
                  and xx.vendor_id = x.vendor_id
                  and xx.vendor_site_id = c.xx_ap_site_corredor)
;



Cursor c_ap_fc (p_vendor_id in number)
is
SELECT pv.segment1                         CUIT,
       pv.vendor_id                        CUIT_ID,
       --pv.vendor_name                      CUIT_NAME,
       DECODE(site.pay_group_lookup_code,'DAT_FIDEICOMISO',site.vendor_site_code_alt,pv.vendor_name) CUIT_NAME,    -- cambiado para mostrar cuando el proveedor es FIDEICOMISO
       pv.vendor_type_lookup_code          CUIT_TYPE,
       plc.displayed_field                 CUIT_TYPE_DSP,
       ai.vendor_site_id                   SITE_ID,
       site.vendor_site_code               SITE,
       NULL                                PAYMENT_SCHEDULE_ID,
       ai.invoice_amount * (-1)            AMOUNT,
       ai.invoice_amount * (-1) *
       nvl(ai.exchange_rate,1)             ACCTD_AMOUNT,  -- esto se llena solo en ar.
       XX_AP_CTACTE_PK.get_ap_amount_remaining(ai.invoice_id) * (-1)
                                           AMOUNT_DUE_REMAINING,
       /* por performance, ACCTD_AMOUNT_DUE_REMAINING se calcula al momento del insert */
--       (XX_AP_CTACTE_PK.get_ap_amount_remaining(ai.invoice_id) * (-1))   * nvl(ai.exchange_rate,1)
	     null                                ACCTD_AMOUNT_DUE_REMAINING,
       ai.invoice_date                     TRX_DATE,
       ai.tax_invoice_recording_date       FECHA_REGISTRO_INTERNO,              -- 15/08/2017
	     fnd.meaning			   TRX_TYPE_NAME,
       ai.invoice_num                      TRX_NUMBER,
       --ai.attribute11			   AGREEMENT,
       NVL(ai.attribute11,ai.attribute7)   AGREEMENT,
       ai.terms_date                       DUE_DATE,
       ai.invoice_id                       TRX_ID,
       ai.global_attribute11               TRX_TYPE,
       'AP'                                SOURCE,
       decode( ai.invoice_currency_code
             , 'P$U','PES'
             , ai.invoice_currency_code)   CURRENCY_CODE,
       NULL                                CURRENCY_CODE_APLIC,
       ai.exchange_rate_type               EXCHANGE_RATE_TYPE,
       ai.exchange_rate                    EXCHANGE_RATE,
       NULL                                EXCHANGE_RATE_APLIC,
       ai.exchange_date                    EXCHANGE_DATE,
       'ALL'  PLANTA,
       decode(ai.source, 'XX_CORREDORES', 'Y', 'N') DOCUMENTO_INTERNO,
       NULL				   SALESREP_ID,
       ai.org_id                           ORG_ID
  FROM po_lookup_codes      plc,
       ap_invoices_all      ai,
       fnd_lookup_values_vl fnd,
       ap_supplier_sites_all  site,
       ap_suppliers           pv
 WHERE plc.lookup_code   = pv.vendor_type_lookup_code
   AND plc.lookup_type   = 'VENDOR TYPE'
   AND fnd.lookup_type   = 'JLAR_LEGAL_TRX_CATEGORY'
   AND fnd.lookup_code   = ai.global_Attribute11
   AND ai.vendor_site_id = site.vendor_site_id
   AND ai.vendor_id      = pv.vendor_id
   AND ai.vendor_id      = p_vendor_id
   --AND NOT(aI.org_id=83 AND ai.invoice_date<To_Date('01-MAR-2020','DD-MON-YYYY'))    -- CONCURSO 20/03/2020 VIC no mostrar comprobantes de ap anteriores al concurso
   ;


Cursor c_ap_ch (p_vendor_id in number)
is
SELECT pv.segment1                         CUIT,
       pv.vendor_id                        CUIT_ID,
       pv.vendor_name                      CUIT_NAME,
       pv.vendor_type_lookup_code          CUIT_TYPE,
       plc.displayed_field                 CUIT_TYPE_DSP,
       ac.vendor_site_id                   SITE_ID,
       site.vendor_site_code               SITE,
       NULL                                PAYMENT_SCHEDULE_ID,
       /* al monto del cheque le suno las retenciones */
       --ac.amount + nvl((select sum(nvl(xadr.transaction_currency,0)) *- 1
		   --from   xx_ap_detalle_ret_v xadr --xx_ap_detalle_retenciones_v xadr fgm
       --where  xadr.check_id = ac.check_id
		   --group by xadr.check_id),0)         AMOUNT,
       ac.amount+ nvl(XX_AP_CTACTE_PK.amount_c_ap_ch(ac.check_id) *- 1,0)  AMOUNT,
       /* por performance, Accounted amount se calcula al momento del insert */
	   null                                   ACCTD_AMOUNT,
       0                                   AMOUNT_DUE_REMAINING,
       0                                   ACCTD_AMOUNT_DUE_REMAINING,
       ac.check_date                       TRX_DATE,
       NULL                                FECHA_REGISTRO_INTERNO,              -- 15/08/2017
       'Pago'				               TRX_TYPE_NAME,
       to_char(ac.doc_sequence_value)      TRX_NUMBER,
       null				   AGREEMENT,
       ac.check_date                       DUE_DATE,
       ac.check_id                         TRX_ID,
       'OP'                                TRX_TYPE,
       'AP'                                SOURCE,
       decode( ac.currency_code
             , 'P$U','PES'
             , ac.currency_code)           CURRENCY_CODE,
       NULL                                CURRENCY_CODE_APLIC,
       ac.exchange_rate_type               EXCHANGE_RATE_TYPE,
       ac.exchange_rate                    EXCHANGE_RATE,
       NULL                                EXCHANGE_RATE_APLIC,
       ac.exchange_date                    EXCHANGE_DATE,
      'ALL'  PLANTA,
       XX_AP_CTACTE_PK.Es_Documento_Interno(ac.check_id) DOCUMENTO_INTERNO,
       NULL				SALESREP_ID,
       ac.org_id                           ORG_ID
 FROM
       po_lookup_codes     plc,
       ap_checks_all       ac,
       ap_supplier_sites_all site,
       ap_suppliers          pv
 WHERE 1=1
   AND pv.vendor_id            = p_vendor_id
   AND plc.lookup_code         = pv.vendor_type_lookup_code
   AND plc.lookup_type         = 'VENDOR TYPE'
   AND ac.vendor_id            = pv.vendor_id
   AND ac.vendor_site_id       = site.vendor_site_id
   AND ac.status_lookup_code   <> 'VOIDED'
--   AND NOT(ac.org_id=83 AND ac.check_date<To_Date('01-MAR-2020','DD-MON-YYYY'))    -- CONCURSO 20/03/2020 VIC no mostrar comprobantes de ap anteriores al concurso
;

v_dummy	varchar2(20);

BEGIN


       xx_debug_pk.force_on
                  (p_output          => 'DB_TABLE '
                  ,p_level           => 1
                  ,p_directory       => NULL
                  ,p_file            => NULL
                  ,p_other_statement => NULL
                  ,p_message_length  => 4000);


xx_debug_pk.debug('CUENTA CORRIENTE INICIO','1');


	-- Evaluo cliente de AR.
	if (p_customer_id is not null) then

		-- ver si ya no existe en la tabla. si no existe lo coloco.

	Begin
		select 'Existe'
		into v_dummy
		from xx_ar_cuit_tmp
		where cuit_id  = p_customer_id  and source = 'AR'
		and rownum < 2;

	Exception
		when no_Data_found then

		for r_ar in c_ar (p_customer_id) Loop --{


--06/10/2020 no mostrar Friar - INICIO
IF ((FND_PROFILE.VALUE('ORG_ID')=122 AND r_ar.ORG_ID=122) OR (FND_PROFILE.VALUE('ORG_ID')<>122 AND r_ar.ORG_ID<>122)) THEN

xx_debug_pk.DEBUG ('insert into xx_ar_cuit_tmp r_ar.CUIT_NAME: '||r_ar.CUIT_NAME||'  r_ar.TRX_ID : '||r_ar.TRX_ID||'   r_ar.TRX_NUMBER: '|| r_ar.TRX_NUMBER);

			insert into xx_ar_cuit_tmp
			(
			  CUIT                        ,
			  CUIT_ID                     ,
			  CUIT_NAME                   ,
			  CUIT_TYPE                   ,
			  CUIT_TYPE_DSP               ,
			  SITE_ID                     ,
			  SITE                        ,
			  PAYMENT_SCHEDULE_ID         ,
			  AMOUNT                      ,
			  ACCTD_AMOUNT                ,
			  AMOUNT_DUE_REMAINING        ,
			  ACCTD_AMOUNT_DUE_REMAINING  ,
			  TRX_DATE                    ,
        FECHA_REGISTRO_INTERNO      ,                   -- 15/08/2017
			  TRX_TYPE_NAME               ,
			  TRX_NUMBER                  ,
			  AGREEMENT                   ,
			  DUE_DATE                    ,
			  TRX_ID                      ,
			  TRX_TYPE                    ,
			  SOURCE                      ,
			  CURRENCY_CODE               ,
			  CURRENCY_CODE_APLIC         ,
			  EXCHANGE_RATE_TYPE          ,
			  EXCHANGE_RATE               ,
        cotizacion_cobro            , --  04/02/2016         cotizacion de cobro
			  EXCHANGE_RATE_APLIC         ,
			  EXCHANGE_DATE               ,
			  PLANTA                      ,
			  DOCUMENTO_INTERNO           ,
			  SALESREP_ID                 ,
			  ORG_ID                      ,
			  XX_AR_COMPR_NRO             ,
			  XX_AR_REMIT_NRO             ,
			  XX_AR_IMP_TOTAL
			)

		Values (
			  r_ar.CUIT                        ,
			  r_ar.CUIT_ID                     ,
			  r_ar.CUIT_NAME                   ,
			  r_ar.CUIT_TYPE                   ,
			  r_ar.CUIT_TYPE_DSP               ,
			  r_ar.SITE_ID                     ,
			  r_ar.SITE                        ,
			  r_ar.PAYMENT_SCHEDULE_ID         ,
			  r_ar.AMOUNT                      ,
			  r_ar.ACCTD_AMOUNT                ,
			  r_ar.AMOUNT_DUE_REMAINING        ,
			  r_ar.ACCTD_AMOUNT_DUE_REMAINING  ,
			  r_ar.TRX_DATE                    ,
        r_ar.FECHA_REGISTRO_INTERNO      ,                   -- 15/08/2017
			  r_ar.TRX_TYPE_NAME               ,
			  r_ar.TRX_NUMBER                  ,
			  r_ar.AGREEMENT                   ,
			  r_ar.DUE_DATE                    ,
			  r_ar.TRX_ID                      ,
			  r_ar.TRX_TYPE                    ,
			  r_ar.SOURCE                      ,
			  r_ar.CURRENCY_CODE               ,
			  r_ar.CURRENCY_CODE_APLIC         ,
			  r_ar.EXCHANGE_RATE_TYPE          ,
			  r_ar.EXCHANGE_RATE               ,
        r_ar.cotizacion_cobro            , --  04/02/2016         cotizacion de cobro
			  r_ar.EXCHANGE_RATE_APLIC         ,
			  r_ar.EXCHANGE_DATE               ,
			  r_ar.PLANTA                      ,
			  r_ar.DOCUMENTO_INTERNO           ,
			  r_ar.SALESREP_ID                 ,
			  r_ar.ORG_ID                      ,
			  r_ar.XX_AR_COMPR_NRO             ,
			  r_ar.XX_AR_REMIT_NRO             ,
			  r_ar.XX_AR_IMP_TOTAL
			);

--06/10/2020 no mostrar Friar - FIN
END IF;  --IF ((FND_PROFILE.VALUE('ORG_ID')=122 AND r_ar.ORG_ID=122) OR (FND_PROFILE.VALUE('ORG_ID')<>122 AND r_ar.ORG_ID<>122)) THEN


	End Loop; -- }

	End;

	End if ;



	-- Evaluo Proveedor de AP.
	For r_prov in c_proveedores (p_vendor_id , p_corredor_id) Loop

		-- ver si ya no existe en la tabla. si no existe lo coloco.
	Begin
		select 'Existe'
		into v_dummy
		from xx_ar_cuit_tmp
		where cuit_id  = r_prov.vendor_id
		and source = 'AP'
		and rownum < 2;

	Exception
		when no_Data_found then


		for r_ap in c_ap_fc (r_prov.vendor_id) Loop --{

--06/10/2020 no mostrar Friar - INICIO
IF ((FND_PROFILE.VALUE('ORG_ID')=122 AND r_ap.ORG_ID=122) OR (FND_PROFILE.VALUE('ORG_ID')<>122 AND r_ap.ORG_ID<>122)) THEN


			if ((p_solo_pendientes ='Y') and
		   	    (r_ap.AMOUNT_DUE_REMAINING != 0)
			   ) or
			   ((p_solo_pendientes ='N'))
		   	Then
			insert into xx_ar_cuit_tmp
			(
			  CUIT                        ,
			  CUIT_ID                     ,
			  CUIT_NAME                   ,
			  CUIT_TYPE                   ,
			  CUIT_TYPE_DSP               ,
			  SITE_ID                     ,
			  SITE                        ,
			  PAYMENT_SCHEDULE_ID         ,
			  AMOUNT                      ,
			  ACCTD_AMOUNT                ,
			  AMOUNT_DUE_REMAINING        ,
			  ACCTD_AMOUNT_DUE_REMAINING  ,
			  TRX_DATE                    ,
        FECHA_REGISTRO_INTERNO      ,                   -- 15/08/2017
			  TRX_TYPE_NAME               ,
			  TRX_NUMBER                  ,
			  AGREEMENT                   ,
			  DUE_DATE                    ,
			  TRX_ID                      ,
			  TRX_TYPE                    ,
			  SOURCE                      ,
			  CURRENCY_CODE               ,
			  CURRENCY_CODE_APLIC         ,
			  EXCHANGE_RATE_TYPE          ,
			  EXCHANGE_RATE               ,
			  EXCHANGE_RATE_APLIC         ,
			  EXCHANGE_DATE               ,
			  PLANTA                      ,
			  DOCUMENTO_INTERNO           ,
			  SALESREP_ID                 ,
			  ORG_ID                      ,
			  XX_AR_COMPR_NRO             ,
			  XX_AR_REMIT_NRO             ,
			  XX_AR_IMP_TOTAL
			)

		Values (
			  r_ap.CUIT                        ,
			  r_ap.CUIT_ID                     ,
			  r_ap.CUIT_NAME                   ,
			  r_ap.CUIT_TYPE                   ,
			  r_ap.CUIT_TYPE_DSP               ,
			  r_ap.SITE_ID                     ,
			  r_ap.SITE                        ,
			  r_ap.PAYMENT_SCHEDULE_ID         ,
			  r_ap.AMOUNT                      ,
			  r_ap.ACCTD_AMOUNT                ,
			  r_ap.AMOUNT_DUE_REMAINING        ,
			  r_ap.AMOUNT_DUE_REMAINING * nvl(r_ap.EXCHANGE_RATE,1) , -- r_ap.ACCTD_AMOUNT_DUE_REMAINING  ,
			  r_ap.TRX_DATE                    ,
        r_ap.FECHA_REGISTRO_INTERNO      ,                   -- 15/08/2017
			  r_ap.TRX_TYPE_NAME               ,
			  r_ap.TRX_NUMBER                  ,
			  r_ap.AGREEMENT                   ,
			  r_ap.DUE_DATE                    ,
			  r_ap.TRX_ID                      ,
			  r_ap.TRX_TYPE                    ,
			  r_ap.SOURCE                      ,
			  r_ap.CURRENCY_CODE               ,
			  r_ap.CURRENCY_CODE_APLIC         ,
			  r_ap.EXCHANGE_RATE_TYPE          ,
			  r_ap.EXCHANGE_RATE               ,
			  r_ap.EXCHANGE_RATE_APLIC         ,
			  r_ap.EXCHANGE_DATE               ,
			  r_ap.PLANTA                      ,
			  r_ap.DOCUMENTO_INTERNO           ,
			  r_ap.SALESREP_ID                 ,
			  r_ap.ORG_ID                      ,
			  ' '                              ,
        	          ' '                              ,
			  0

			);
		End if;

--06/10/2020 no mostrar Friar - FIN
END IF;   --IF ((FND_PROFILE.VALUE('ORG_ID')=122 AND r_ap.ORG_ID=122) OR (FND_PROFILE.VALUE('ORG_ID')<>122 AND r_ap.ORG_ID<>122)) THEN


    	End Loop; -- }

		if p_solo_pendientes ='N' Then

		for r_ap in c_ap_ch (r_prov.vendor_id) Loop --{
			insert into xx_ar_cuit_tmp
			(
			  CUIT                        ,
			  CUIT_ID                     ,
			  CUIT_NAME                   ,
			  CUIT_TYPE                   ,
			  CUIT_TYPE_DSP               ,
			  SITE_ID                     ,
			  SITE                        ,
			  PAYMENT_SCHEDULE_ID         ,
			  AMOUNT                      ,
			  ACCTD_AMOUNT                ,
			  AMOUNT_DUE_REMAINING        ,
			  ACCTD_AMOUNT_DUE_REMAINING  ,
			  TRX_DATE                    ,
        FECHA_REGISTRO_INTERNO      ,                   -- 15/08/2017
			  TRX_TYPE_NAME               ,
			  TRX_NUMBER                  ,
			  AGREEMENT                   ,
			  DUE_DATE                    ,
			  TRX_ID                      ,
			  TRX_TYPE                    ,
			  SOURCE                      ,
			  CURRENCY_CODE               ,
			  CURRENCY_CODE_APLIC         ,
			  EXCHANGE_RATE_TYPE          ,
			  EXCHANGE_RATE               ,
			  EXCHANGE_RATE_APLIC         ,
			  EXCHANGE_DATE               ,
			  PLANTA                      ,
			  DOCUMENTO_INTERNO           ,
			  SALESREP_ID                 ,
			  ORG_ID                      ,
			  XX_AR_COMPR_NRO             ,
			  XX_AR_REMIT_NRO             ,
			  XX_AR_IMP_TOTAL
			)

		Values (
			  r_ap.CUIT                        ,
			  r_ap.CUIT_ID                     ,
			  r_ap.CUIT_NAME                   ,
			  r_ap.CUIT_TYPE                   ,
			  r_ap.CUIT_TYPE_DSP               ,
			  r_ap.SITE_ID                     ,
			  r_ap.SITE                        ,
			  r_ap.PAYMENT_SCHEDULE_ID         ,
			  r_ap.AMOUNT                      ,
			  r_ap.AMOUNT * nvl(r_ap.EXCHANGE_RATE,1) , -- r_ap.ACCTD_AMOUNT
			  r_ap.AMOUNT_DUE_REMAINING        ,
			  r_ap.ACCTD_AMOUNT_DUE_REMAINING  ,
			  r_ap.TRX_DATE                    ,
        r_ap.FECHA_REGISTRO_INTERNO      ,                   -- 15/08/2017
			  r_ap.TRX_TYPE_NAME               ,
			  r_ap.TRX_NUMBER                  ,
			  r_ap.AGREEMENT                   ,
			  r_ap.DUE_DATE                    ,
			  r_ap.TRX_ID                      ,
			  r_ap.TRX_TYPE                    ,
			  r_ap.SOURCE                      ,
			  r_ap.CURRENCY_CODE               ,
			  r_ap.CURRENCY_CODE_APLIC         ,
			  r_ap.EXCHANGE_RATE_TYPE          ,
			  r_ap.EXCHANGE_RATE               ,
			  r_ap.EXCHANGE_RATE_APLIC         ,
			  r_ap.EXCHANGE_DATE               ,
			  r_ap.PLANTA                      ,
			  r_ap.DOCUMENTO_INTERNO           ,
			  r_ap.SALESREP_ID                 ,
			  r_ap.ORG_ID                      ,
			  ' '                              ,
        	          ' '                              ,
			  0

			);

	    End Loop; -- }

		End If;

	END;
	End Loop;
END;


------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
PROCEDURE Grabar_Tabla_Aplic (p_customer_id in number)
IS

CURSOR c_trx_salesrep_id (p_customer_id number) is
SELECT
    x.trx_number,
    x.trx_date,
    x.primary_salesrep_id AS salesrep_id,
    -- r.name                AS salesrep_name,
    x.cust_trx_type_id,
    y.name                AS class ,
    y.type,
    Decode
    (y.type,'CB','Recargo', 'CM','Nota de Credito','DM','Nota de Debito','DEP','Deposito','GUAR','Garantia', 'INV', 'Factura') AS type_name,
    h.account_number AS customer_id,
    k.party_name  AS customer_name,
    SUM(l.extended_amount) AS invoice_amout,
    x.customer_trx_id,
    x.term_due_date,
    p.due_date,
    p.term_id,
    NVL(tc.name,'') as name,
    NVL(tl.due_days,0)as due_days,
    -- su.site_use_id
    -- ad.ORIG_SYSTEM_REFERENCE,
    -- ad.address1 || ' [' || ad.address2 || '] ' || ad.address3 || ad.address4,
    x.ATTRIBUTE1
FROM ra_customer_trx  x
  INNER JOIN ra_customer_trx_lines  l  ON l.customer_trx_id =x.customer_trx_id
  INNER JOIN ra_cust_trx_types      y  ON x.CUST_TRX_TYPE_ID=y.cust_trx_type_id
  INNER JOIN hz_cust_accounts       h  ON h.cust_account_id =x.bill_to_customer_id
  INNER JOIN hz_parties             k  ON k.party_id        =h.party_id
--  LEFT OUTER JOIN ra_salesreps      r  ON r.salesrep_id     =x.primary_salesrep_id
  INNER JOIN ar_payment_schedules   p  ON p.customer_trx_id =x.customer_trx_id
  LEFT OUTER JOIN ra_terms          tc ON tc.term_id        =p.term_id
  LEFT OUTER JOIN ra_terms_lines    tl ON tl.term_id        =p.term_id
--  INNER JOIN ra_site_uses         su ON su.site_use_id    =x.bill_to_site_use_id
--  INNER JOIN ra_addresses        ad ON ad.address_id     =su.address_id
WHERE x.bill_to_customer_id = p_customer_id
GROUP BY
    x.trx_number,
    x.trx_date,
    x.primary_salesrep_id,
    x.cust_trx_type_id,
    y.name,
    y.TYPE,
    h.account_number,
    k.party_name ,
    --r.NAME,
    x.customer_trx_id,
    x.term_due_date,
    p.due_date,
    p.term_id,
    tc.name,
    tl.due_days,
    --su.site_use_id ,
    --ad.ORIG_SYSTEM_REFERENCE,
    --ad.address1 || ' [' || ad.address2 || '] ' || ad.address3 || ad.address4,
    x.ATTRIBUTE1;

    v_dummy	varchar2(20);

BEGIN
	for r in c_trx_salesrep_id (p_customer_id) Loop --{
			insert into XX_TRX_SALESREP_ID_TMP
			(
        TRX_NUMBER,
        TRX_DATE,
        SALESREP_ID,
        --SALESREP_NAME        VARCHAR2(240 BYTE),
        CUST_TRX_TYPE_ID,
        CLASS,
        TYPE,
        TYPE_NAME,
        CUSTOMER_ID,
        CUSTOMER_NAME,
        INVOICE_AMOUT,
        CUSTOMER_TRX_ID,
        TERM_DUE_DATE,
        SCHED_DUE_DATE,
        SCHED_TERM_ID,
        SCHED_TERM_NAME,
        SCHED_TERM_DUE_DAYS,
        --SITE_USE_ID        NUMBER,
        --ORIG_SYSTEM_REFERENCE VARCHAR2(240 BYTE),
        --ADDRESS               VARCHAR2(1000 BYTE),
        ATTRIBUTE1
			)
		Values
      (
        R.TRX_NUMBER,
        R.TRX_DATE,
        R.SALESREP_ID,
        --SALESREP_NAME        VARCHAR2(240 BYTE),
        R.CUST_TRX_TYPE_ID,
        R.CLASS,
        R.TYPE,
        R.TYPE_NAME,
        R.CUSTOMER_ID,
        R.CUSTOMER_NAME,
        R.INVOICE_AMOUT,
        R.CUSTOMER_TRX_ID,
        R.TERM_DUE_DATE,
        R.DUE_DATE,
        R.TERM_ID,
        R.NAME,
        R.DUE_DAYS,
        --SITE_USE_ID        NUMBER,
        --ORIG_SYSTEM_REFERENCE VARCHAR2(240 BYTE),
        --ADDRESS               VARCHAR2(1000 BYTE),
        R.ATTRIBUTE1
			);
	End Loop; -- }

END;
-------------------------------------------------------------------------------------



FUNCTION get_deposit_date_estrella ( p_date IN DATE
                                    ,p_batch_id IN NUMBER
                                   ) RETURN DATE
IS
  l_due_date DATE;
BEGIN
/*17/03/2015 tomar en primera instancia la fecha de los cheques
  SELECT	MIN(cheq.deposit_date)
  INTO l_due_date
  FROM ar_cash_receipt_history_ALL cash,
       ar_cash_receipts_ALL cheq
  WHERE cash.batch_id = p_batch_id
	      and cash.first_posted_record_flag = 'Y'
	      and cash.cash_receipt_id = cheq.cash_receipt_id;
  RETURN(l_due_date);
EXCEPTION
     WHEN no_data_found THEN
          RETURN(p_date);
     WHEN others THEN
          RETURN(p_date);  */
  BEGIN
    SELECT	MIN(cheq.deposit_date)
    INTO l_due_date
    FROM  ar_cash_receipt_history_ALL cash,
          ar_cash_receipts_ALL cheq,
          ar_receipt_methods m
    WHERE cash.batch_id = p_batch_id
          and cash.first_posted_record_flag = 'Y'
          and cash.cash_receipt_id = cheq.cash_receipt_id
          and cheq.receipt_method_id = m.receipt_method_id
          and nvl(m.attribute4,'x')='CH';
  EXCEPTION
    WHEN OTHERS THEN
      l_due_date:=NULL;
  END;

  IF l_due_date IS NULL THEN
      BEGIN
        SELECT	MIN(cheq.deposit_date)
        INTO l_due_date
        FROM  ar_cash_receipt_history_ALL cash,
              ar_cash_receipts_ALL cheq
        WHERE cash.batch_id = p_batch_id
              and cash.first_posted_record_flag = 'Y'
              and cash.cash_receipt_id = cheq.cash_receipt_id;
      EXCEPTION
        WHEN no_data_found THEN
          l_due_date := p_date;
        WHEN others THEN
          l_due_date := p_date;
      END;
  END IF;
  RETURN(l_due_date);
END get_deposit_date_estrella;


--------------------------------------------------------------------------------
-- PROCEDIMIENTOS PARA ACUERDOS 29/07/2010
--------------------------------------------------------------------------------
PROCEDURE Borrar_Tabla_Acuerdos_Temp
IS
BEGIN
	delete from BOLINF.xx_ar_acuerdos_tmp;
END;



PROCEDURE Grabar_Tabla_Acuerdos_Temp
( p_customer_id in number
, p_vendor_id in number
, p_corredor_id in number
, p_fecha_desde in date default null
, p_fecha_hasta in date default null
, p_solo_pendientes in varchar2 default 'N'
, p_moneda in varchar2 default null
, p_org_id in number default null
, p_documento_interno in varchar2 default null)
IS

CURSOR c_ar (p_customer_id number) is
SELECT hca.orig_system_reference           CUIT,
       hca.cust_account_id                 CUIT_ID,
       hp.party_name                       CUIT_NAME,
       hca.customer_class_code             CUIT_TYPE,
       flv.meaning                         CUIT_TYPE_DSP,
       aps.customer_site_use_id            SITE_ID,
       site.location			                 SITE,
       aps.payment_schedule_id             PAYMENT_SCHEDULE_ID,
       amount_due_original * type.attribute9  * Nvl(aps.exchange_rate,1) AMOUNT,
       amount_due_original * type.attribute9  * Nvl(aps.exchange_rate,1) ACCTD_AMOUNT,
       amount_due_remaining * type.attribute9 * Nvl(aps.exchange_rate,1) AMOUNT_DUE_REMAINING,
       acctd_amount_due_remaining * type.attribute9                      ACCTD_AMOUNT_DUE_REMAINING,
       aps.trx_date                        TRX_DATE ,
       type.name		                       TRX_TYPE_NAME,
       aps.trx_number                      TRX_NUMBER,
       --Nvl(TRX.attribute3,trx.INTERFACE_HEADER_ATTRIBUTE1)			   AGREEMENT,   Leo  19/02/2018 agrego Decode para facturas expo VIC
       Nvl(TRX.attribute3,trx.INTERFACE_HEADER_ATTRIBUTE1)||Decode(Nvl(trx.purchase_order,'NULO'),'NULO','',' / '||trx.purchase_order) AGREEMENT,
       due_date                            DUE_DATE,
       aps.customer_trx_id		             TRX_ID,
       decode(class,'PMT','REC',
                    'CM','NC',
                    'DM','ND','INV')       TRX_TYPE,
       'AR'                                SOURCE,
       decode( aps.invoice_currency_code
             , 'P$U','PES'
             , aps.invoice_currency_code)  CURRENCY_CODE,
       NULL                                CURRENCY_CODE_APLIC,
       aps.exchange_rate_type              EXCHANGE_RATE_TYPE,
       aps.exchange_rate                   EXCHANGE_RATE,
       NULL                                EXCHANGE_RATE_APLIC,
       aps.exchange_date                   EXCHANGE_DATE,
       trx.attribute1			                 PLANTA,
       'N'                                 DOCUMENTO_INTERNO,
       trx.primary_Salesrep_id	    	     SALESREP_ID,
       aps.org_id                          ORG_ID,
       Nvl(trx.attribute10,' ')            XX_AR_COMPR_NRO,
       Nvl(trx.attribute9,' ')             XX_AR_REMIT_NRO,
       To_Number(Nvl(trx.attribute12,'0')) XX_AR_IMP_TOTAL
  FROM fnd_lookup_values_vl     flv,
       hz_parties               hp,
       hz_cust_accounts         hca,
       hz_cust_site_uses_all    site,
       ra_cust_trx_types_all    type,
       ra_customer_trx_all      trx,
       ar_payment_schedules_all aps
 WHERE flv.lookup_type          = 'CUSTOMER CLASS'
   AND hca.party_id             = hp.party_id
   AND hca.cust_account_id      = p_customer_id
   AND flv.lookup_code          = hca.customer_class_code
   AND aps.customer_trx_id      = trx.customer_trx_id
   AND trx.cust_trx_type_id     = type.cust_trx_type_id
   AND aps.customer_site_use_id = site.site_use_id
   AND class                   != 'PMT'
   AND hca.cust_account_id      = aps.customer_id
   AND type.attribute9          is not NULL                     -- solo cargo los comprobantes que juegan en el tema de los acuerdos, attribute9=1 o attribute9=-1
   AND Nvl(site.attribute3,'N') = 'Si'                           -- solo cargo los comprobantes de aquellos sites marcados para acuerdos
   --AND TYPE.ACCOUNTING_AFFECT_FLAG <> 'N'                -- 25/04/2016 Sacar comprobantes que en TIPO DE COMPROBANTE no tengan en yes el flag ABRIR CTA A COBRAR
   AND Nvl(TYPE.attribute14,'S') <> 'N'                    -- 01/06/2016 No mostrar comprobantes de SECADA y CEREALES
   AND aps.org_id               = mo_global.get_current_org_id;  -- solo cargo los comprobantes de la empresa donde estoy trabajando

v_dummy	varchar2(20);

BEGIN

	-- Evaluo cliente de AR.
	if (p_customer_id is not null) then

    -- ver si ya no existe en la tabla. si no existe lo coloco.
	  Begin
      select 'Existe'
	  	into v_dummy
		  from BOLINF.xx_ar_acuerdos_tmp
  		where cuit_id  = p_customer_id  and source = 'AR'
	  	and rownum < 2;
  	Exception
	  	when no_Data_found then

		for r_ar in c_ar (p_customer_id) Loop --{
			insert into BOLINF.xx_ar_acuerdos_tmp
			(
			  CUIT                        ,
			  CUIT_ID                     ,
			  CUIT_NAME                   ,
			  CUIT_TYPE                   ,
			  CUIT_TYPE_DSP               ,
			  SITE_ID                     ,
			  SITE                        ,
			  PAYMENT_SCHEDULE_ID         ,
			  AMOUNT                      ,
			  ACCTD_AMOUNT                ,
			  AMOUNT_DUE_REMAINING        ,
			  ACCTD_AMOUNT_DUE_REMAINING  ,
			  TRX_DATE                    ,
			  TRX_TYPE_NAME               ,
			  TRX_NUMBER                  ,
			  DUE_DATE                    ,
			  TRX_ID                      ,
			  TRX_TYPE                    ,
			  SOURCE                      ,
			  CURRENCY_CODE               ,
			  CURRENCY_CODE_APLIC         ,
			  EXCHANGE_RATE_TYPE          ,
			  EXCHANGE_RATE               ,
			  EXCHANGE_RATE_APLIC         ,
			  EXCHANGE_DATE               ,
			  PLANTA                      ,
			  DOCUMENTO_INTERNO           ,
			  SALESREP_ID                 ,
			  ORG_ID                      ,
			  XX_AR_COMPR_NRO             ,
			  XX_AR_REMIT_NRO             ,
			  XX_AR_IMP_TOTAL
			)
		Values (
			  r_ar.CUIT                        ,
			  r_ar.CUIT_ID                     ,
			  r_ar.CUIT_NAME                   ,
			  r_ar.CUIT_TYPE                   ,
			  r_ar.CUIT_TYPE_DSP               ,
			  r_ar.SITE_ID                     ,
			  r_ar.SITE                        ,
			  r_ar.PAYMENT_SCHEDULE_ID         ,
			  r_ar.AMOUNT                      ,
			  r_ar.ACCTD_AMOUNT                ,
			  r_ar.AMOUNT_DUE_REMAINING        ,
			  r_ar.ACCTD_AMOUNT_DUE_REMAINING  ,
			  r_ar.TRX_DATE                    ,
			  r_ar.TRX_TYPE_NAME               ,
			  r_ar.TRX_NUMBER                  ,
			  r_ar.DUE_DATE                    ,
			  r_ar.TRX_ID                      ,
			  r_ar.TRX_TYPE                    ,
			  r_ar.SOURCE                      ,
			  r_ar.CURRENCY_CODE               ,
			  r_ar.CURRENCY_CODE_APLIC         ,
			  r_ar.EXCHANGE_RATE_TYPE          ,
			  r_ar.EXCHANGE_RATE               ,
			  r_ar.EXCHANGE_RATE_APLIC         ,
			  r_ar.EXCHANGE_DATE               ,
			  r_ar.PLANTA                      ,
			  r_ar.DOCUMENTO_INTERNO           ,
			  r_ar.SALESREP_ID                 ,
			  r_ar.ORG_ID                      ,
			  r_ar.XX_AR_COMPR_NRO             ,
			  r_ar.XX_AR_REMIT_NRO             ,
			  r_ar.XX_AR_IMP_TOTAL
			);
	  End Loop; -- }
	  End;
	End if ;
END Grabar_Tabla_Acuerdos_Temp;


FUNCTION get_saldo_acuerdos   ( p_cuit              IN    VARCHAR2
                              , p_fecha_desde       IN    DATE
                              , p_fecha_hasta       IN    DATE
                              , p_currency_code     IN    VARCHAR2
                              , p_org_id            IN    NUMBER
                              , p_customer_id       IN    NUMBER
                              , p_vendor_id         IN    NUMBER
                              , p_corredor_id       IN    NUMBER
                              , p_pendiente_flag    IN    VARCHAR2
                              , p_documento_interno IN    VARCHAR2
                              , p_moneda_funcional  IN    VARCHAR2
                              , p_conversion_type   IN    VARCHAR2
                              , p_site              IN    VARCHAR2
                              , x_saldo_acuerdos    OUT   NUMBER
                              , x_errmsg            OUT   VARCHAR2
                              ) RETURN BOOLEAN
 IS
  l_saldo_acuerdos NUMBER;
 BEGIN

    BEGIN
      SELECT Sum(Nvl(amount,0))
      INTO   l_saldo_acuerdos
      FROM  BOLINF.xx_ar_acuerdos_tmp;
    EXCEPTION
      WHEN others THEN
        x_saldo_acuerdos:=  0;
    END;

    x_saldo_acuerdos:=  Round(nvl(l_saldo_acuerdos,0),2);

    RETURN(TRUE);
 EXCEPTION
      WHEN others THEN
           x_errmsg := 'Error al recuperar el Saldo Acuerdos';
           xx_debug_pk.debug('XX_AP_CTACTE_PK.get_saldo_acuerdos - '||x_errmsg);
           return(FALSE);
 END get_saldo_acuerdos;
-----------------------------------------------------------------------------------


END;
/