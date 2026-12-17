CREATE OR REPLACE PACKAGE BODY BOLINF.xx_ar_dif_cbio_pk AS

FUNCTION aplica_factura_primero(p_batch_id           in   NUMBER)
RETURN VARCHAR2
IS

  l_aplica_factura_org           VARCHAR2(1) := 'N';
  l_aplica_factura_site          VARCHAR2(1) := 'N';
  l_dff_customer_trx_id          VARCHAR2(250) := NULL;
  l_dff_tipo_cambio_orig         VARCHAR2(250) := NULL;
  l_usa_dff_site_org             VARCHAR2(1) := NULL;
  l_aplica_factura_primero_temp  VARCHAR2(1) := NULL;

BEGIN
  -- Busqueda para tomar valor fijo
  BEGIN
    SELECT ar_dfv.XX_AR_CUSTOMER_TRX_ID
          ,ar_dfv.XX_AR_TIPO_CAMBIO_APLIC_ORIG
    INTO l_dff_customer_trx_id
        ,l_dff_tipo_cambio_orig
    FROM ar_batches_all                  ab
        ,ar_batches_all_dfv              ar_dfv
    WHERE ab.rowid  = ar_dfv.row_id
    AND ab.batch_id = p_batch_id
    ;

	EXCEPTION
		WHEN NO_DATA_FOUND THEN
		  l_dff_customer_trx_id   := NULL;
      l_dff_tipo_cambio_orig  := NULL;
		WHEN OTHERS THEN
		  l_dff_customer_trx_id   := NULL;
      l_dff_tipo_cambio_orig  := NULL;
	END;

  IF l_dff_customer_trx_id IS NOT NULL THEN
  	IF l_dff_tipo_cambio_orig IS NULL THEN
      RETURN 'N';
  	ELSE
      RETURN 'Y';
  	END IF;
  ELSE
    l_usa_dff_site_org := 'Y';
  END IF;

	-- Busqueda a nivel de organizacion
	IF l_usa_dff_site_org = 'Y' THEN
	  BEGIN
	    SELECT NVL(xx_ar_aplica_factura, 'N')
	    INTO l_aplica_factura_org
      FROM hr_organization_units           hou
          ,hr_all_organization_units_dfv   haou
          ,ar_batches_all                  ab
      WHERE hou.row_id        = haou.row_id
      AND hou.organization_id = ab.org_id
      AND ab.batch_id         = p_batch_id
      ;
	  EXCEPTION
		  WHEN NO_DATA_FOUND THEN
		    l_aplica_factura_org := 'N';
		  WHEN OTHERS THEN
		    l_aplica_factura_org := 'N';
	  END;

    -- Busqueda a nivel cliente
    BEGIN
      select NVL(HCAS_DFV.XX_AR_APLICA_FACTURA, 'N')
      INTO l_aplica_factura_site
      FROM ar_batches_all               ab
          ,AR_BATCHES_ALL_DFV           AB_DFV
          ,hz_cust_site_uses_all        hcsu
          ,hz_cust_acct_sites_all       hcas
          ,hz_cust_acct_sites_all_dfv   hcas_dfv
      where AB.rowid = AB_DFV.ROW_ID
      and   HCAS.rowid = HCAS_DFV.ROW_ID
      and   HCSU.SITE_USE_ID = TO_NUMBER(AB_DFV.XX_AR_DIRECCION)
      and   hcas.cust_acct_site_id = hcsu.cust_acct_site_id
      AND ab.batch_id = p_batch_id
      ;

	  EXCEPTION
		  WHEN NO_DATA_FOUND THEN
		    l_aplica_factura_site := 'N';
		  WHEN OTHERS THEN
		    l_aplica_factura_site := 'N';
	  END;

    l_aplica_factura_primero_temp := NVL(l_aplica_factura_org, 'N');
    IF l_aplica_factura_site = 'Y' THEN
  	  l_aplica_factura_primero_temp := 'Y';
    END IF;
  END IF; --l_usa_dff_site_org = 'Y'

  RETURN l_aplica_factura_primero_temp;
END aplica_factura_primero
;

------------------------------------------------------------------------------
-- Funcion de generacion de notas de debitos o creditos en base a las
-- aplicaciones cross curency que haya tenido una factura contra un recibo.
-- si la sumatoria de las diferencias para un lote es positiva, genera una
-- nota de debito , si no , una nota de credito.
-- genera una factura unica por lote, y tantas lineas como relacion
-- factura/recibo exista en la aplicacion siempre y cuando la dif. sea
-- distinta de cero.
-------------------------------------------------------------------------
FUNCTION Genera_ND_o_Nc (p_batch_id         in    number,
            p_ar_aplica_fc     IN  VARCHAR2,
            p_error_out        in    varchar2,
            p_customer_Trx_id     out    number,
            p_trx_number         out    varchar,
            p_currency_code     out    varchar,
            p_amount         out    number,
            p_errmsg        out    varchar2)
            return boolean

IS
v_total_dif_cambio    number;
v_first            boolean;
v_sum        number;
v_aux        number;
v_trx_type    varchar2 (10);
v_line        number;
v_org_name      hr_organization_units.NAME%type;
v_trx_sequence    number;
v_error_line    boolean;
v_trx_generados    xx_ar_gen_trx_pk.xx_trx_gen_tbl_type;

v_receivable_application_id  NUMBER;
v_customer_id NUMBER;
v_bill_to_site_use_id NUMBER;
v_xx_ar_aplica_fc VARCHAR(1);
v_cant_comp NUMBER;
v_cant_comp0 NUMBER;                                                            -- 17/10/2017 no tomaba en cuenta los comprobantes sin ipuesto


v_signo_procesado NUMBER;
v_signo_actual NUMBER;
v_total_a_generar NUMBER;
v_attribute_customer_trx_id VARCHAR2(100);

-- FGM
v_tipo_cambio_nuevo     NUMBER;
v_tipo_cambio_orig      NUMBER;

v_customer_trx_type     VARCHAR2(500);  -- 27/01/2016 ampliar los 100 caracteres del campo descripcion en la tabla definitiva RA_CUSTOMER_TRX_LINES_ALL

-- 2020 - Concurso Vicentin -- determinar si el recibo es de accionista
v_tipo_cliente         VARCHAR2(100);
v_fecha_aplic          VARCHAR2(50);
v_fecha_aplic_date     DATE;                                                    -- 22/05/2020 Emitir X
------------------------------------------------------------------------------------
-- Cursor para determinar si es necesario emitir
-- un comprobante: una sola alicuota de IVA o varias con mismo signo en los importes
-- o varios: mas de una alicuota de IVA y diferentes signos en los importes
------------------------------------------------------------------------------------
cursor c_comp (p_batch_id NUMBER) is
/*
    select  lin.tax_rate tax_rate,
            sign(a.exchange_gain_loss) as signo,
            Round(sum(a.exchange_gain_loss),2) difcam  --Round(sum(a.exchange_gain_loss)*100 / (100+lin.tax_rate), 2) difcam --Round(sum(a.exchange_gain_loss),2) difcam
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
            and a.batch_id = p_batch_id
    group by lin.tax_rate, sign(a.exchange_gain_loss)
    order by 2 desc;   -- ordeno por monto, si hay dos alicuotas con mismo signo la segunda no se procesa porque ya fue generada en la anterior corrida
*/
select   tax_rate
        ,signo
        ,difcam
from
(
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
                and l.customer_trx_id in (select x.customer_trx_id from xx_ar_trans_to_apply_v x where x.batch_id = p_batch_id)  -- 16/11/2026 performance: evita FULL SCAN de RA_CUSTOMER_TRX_LINES_ALL
          ) lin
    where   1=1
            and lin.customer_trx_id = a.customer_trx_id
            and a.batch_id = p_batch_id
    group by lin.tax_rate, sign(a.exchange_gain_loss)
union all
    select  0 tax_rate,
              sign(a.exchange_gain_loss) as signo,
              Round(sum(a.exchange_gain_loss),2) difcam
    from  xx_ar_trans_to_Apply_v a
    where   1=1
            and a.batch_id = p_batch_id
            and a.customer_trx_id not in
                ( select l.customer_trx_id
                  from  ra_customer_trx_lines l,
                        ar_vat_tax t,
                        jl_zz_ar_tx_categry_v cat
                  where 1=1
                        and line_type='TAX'
                        and l.vat_tax_id = t.vat_tax_id
                        and nvl(l.extended_amount,0)<>0
                        and t.tax_type='VAT'
                        and nvl(t.global_attribute1,-1)=cat.tax_category_id
                        and cat.tax_category='VAT'
                )
    group by sign(a.exchange_gain_loss)
)
    where difcam <> 0   -- agregado el 16-09-2015 porque las lineas en 0 hacen generar un comprobante extra que no corresponde
    order by 2 desc;    -- ordeno por monto, si hay dos alicuotas con mismo signo la segunda no se procesa porque ya fue generada en la anterior corrida;


---------------------------------------------------------------------------------------
-- Cursor para generar lineas de comprobantes por <> 0 (generar todos las diferencias)
---------------------------------------------------------------------------------------
CURSOR c_igual_apl_trx (p_batch_id NUMBER) is
  SELECT v.customer_trx_id
        ,v.exchange_gain_loss
        ,v.trx_number
        ,v.receipt_number
        ,b.name
  FROM  XX_AR_TRANS_TO_APPLY_V V,
        AR_BATCHES_V B
  WHERE v.batch_id            = p_batch_id and
        v.currency_code      != v.receipt_currency_code  and
        v.exchange_gain_loss != 0 and
        v.batch_id            = b.batch_id;

---------------------------------------------------------------------------------------
-- Cursor para generar lineas de comprobantes por > 0
---------------------------------------------------------------------------------------
CURSOR c_mayor_apl_trx (p_batch_id NUMBER) is
  SELECT v.customer_trx_id
        ,v.exchange_gain_loss
        ,v.trx_number
        ,v.receipt_number
        ,b.name
  FROM  XX_AR_TRANS_TO_APPLY_V V,
        AR_BATCHES_V B
  WHERE v.batch_id            = p_batch_id and
        v.currency_code      != v.receipt_currency_code  and
        v.exchange_gain_loss  > 0 and
        v.batch_id            = b.batch_id;

---------------------------------------------------------------------------------------
-- Cursor para generar lineas de comprobantes por < 0
---------------------------------------------------------------------------------------
CURSOR c_menor_apl_trx (p_batch_id NUMBER) is
  SELECT v.customer_trx_id
        ,v.exchange_gain_loss
        ,v.trx_number
        ,v.receipt_number
        ,b.name
  FROM  XX_AR_TRANS_TO_APPLY_V V,
        AR_BATCHES_V B
  WHERE v.batch_id            = p_batch_id and
        v.currency_code      != v.receipt_currency_code  and
        v.exchange_gain_loss  < 0 and
        v.batch_id            = b.batch_id;

-- 27/01/2016 ampliar los 100 caracteres del campo descripcion en la tabla definitiva RA_CUSTOMER_TRX_LINES_ALL
---------------------------------------------------------------------------------------
-- Cursor para poner todas las facturas aplicadas en el comentario de la linea del comprobante por diferencia de cambio que se genera
---------------------------------------------------------------------------------------
CURSOR c_desc_comp (p_customer_trx_id NUMBER) is
  SELECT customer_trx_line_id,
         description,
         attribute12
  FROM  ra_customer_trx_lines
  WHERE customer_trx_id = p_customer_trx_id
        AND  line_type='LINE';


BEGIN

    /*   xx_debug_pk.force_on                              -- Fit0
                  (p_output          => 'DB_TABLE'
                  ,p_level           => 1
                  ,p_directory       => NULL
                  ,p_file            => NULL
                  ,p_other_statement => NULL
                  ,p_message_length  => 4000);*/

    xx_debug_pk.debug ( 'Genera_ND_o_Nc +');

    xx_msg_pk.set_output_mode (p_error_out);

    -- Verifico el importe sobre el cual se debera generar los montos
    -- de diferencia de cambio.
    v_total_dif_cambio := 0;
    select Round(sum(exchange_gain_loss),2)
    into v_total_dif_cambio
    from xx_ar_trans_to_Apply_v
    where currency_code != receipt_currency_code and
            batch_id = p_batch_id;

    xx_debug_pk.debug ('Suma de dif. de cambio:' || v_total_dif_cambio);
    if (v_total_dif_cambio is null) then
        v_total_dif_cambio := 0;
    end if;

    if (Abs(Nvl(v_total_dif_cambio,0)) <= 0.05 ) then -- {
        p_errmsg:= ' No es necesario generar NDebito o NCredito.';
        xx_debug_pk.debug (p_errmsg);
        return true;
    end if; -- }

    SELECT   receivable_application_id
            ,customer_id
            ,bill_to_site_use_id
    INTO    v_receivable_application_id
           ,v_customer_id
           ,v_bill_to_site_use_id
    FROM    XX_AR_TRANS_TO_APPLY_V
    WHERE   batch_id = p_batch_id
            AND currency_code      != receipt_currency_code
            AND exchange_gain_loss != 0
            AND  rownum<=1;


    v_xx_ar_aplica_fc := p_ar_aplica_fc;  -- FGM
    --Seteo el DFF que indica si aplica primero factura o ND/NC. mlujan 150514
    --Ademas para aplicar, o no, ajuste a la ND/NC.
    /* FGM Esto se comenta porque ahora viene de la pantalla.
    BEGIN
        SELECT nvl(hod.xx_ar_aplica_factura,'N')
          INTO v_xx_ar_aplica_fc
          FROM hr_all_organization_units     ho
             , hr_all_organization_units_dfv hod
         WHERE ho.organization_id  = fnd_global.org_id
           AND ho.ROWID            = hod.row_id;
    EXCEPTION
        WHEN no_data_found THEN
          xx_debug_pk.debug ('no_data_found al buscar DFF');
          v_xx_ar_aplica_fc := NULL;
        WHEN others THEN
          xx_debug_pk.debug ('others al buscar DFF');
          v_xx_ar_aplica_fc := NULL;
    END;
    */

    --tengo que generar mas de un comprobante solo si hay <> signos
    BEGIN
    select count(distinct(sign(exchange_gain_loss)))
    into v_cant_comp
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
                and l.customer_trx_id in (select x.customer_trx_id from xx_ar_trans_to_apply_v x where x.batch_id = p_batch_id)  -- 16/11/2026 performance: evita FULL SCAN de RA_CUSTOMER_TRX_LINES_ALL
          ) lin
    where   1=1
            and lin.customer_trx_id = a.customer_trx_id
            and a.batch_id = p_batch_id;
    EXCEPTION
        WHEN no_data_found THEN
          v_cant_comp := 1;
        WHEN others THEN
          v_cant_comp := 1;
    END;

    BEGIN                                                                       -- 17/10/2017 no tomaba en cuenta los comprobantes sin ipuesto
    select count(distinct(sign(exchange_gain_loss)))
    into v_cant_comp0
    from  xx_ar_trans_to_Apply_v a
    where   1=1
            and a.batch_id = p_batch_id
            and a.customer_trx_id not in
                ( select l.customer_trx_id
                  from  ra_customer_trx_lines l,
                        ar_vat_tax t,
                        jl_zz_ar_tx_categry_v cat
                  where 1=1
                        and line_type='TAX'
                        and l.vat_tax_id = t.vat_tax_id
                        and nvl(l.extended_amount,0)<>0
                        and t.tax_type='VAT'
                        and nvl(t.global_attribute1,-1)=cat.tax_category_id
                        and cat.tax_category='VAT'
                );
    EXCEPTION WHEN OTHERS THEN
      v_cant_comp0:=0;
    END;

    v_cant_comp:=v_cant_comp+v_cant_comp0;                                      -- 17/10/2017 no tomaba en cuenta los comprobantes sin ipuesto



    v_attribute_customer_trx_id:='XX_AR_CUSTOMER_TRX_ID'; -- el id del primer comprobante por dif de cambio va en el ATTRIBUTE4(XX_AR_CUSTOMER_TRX_ID) de la tabla AR_BATCHES_ALL
    v_signo_procesado:=NULL;
    FOR p_comp IN c_comp(p_batch_id) LOOP

      v_signo_actual := p_comp.signo;
      IF v_signo_procesado IS NULL THEN                         -- primer corrida v_signo_procesado no tiene valor
        v_signo_procesado := v_signo_actual;
        xx_debug_pk.debug('Generando diferencia de cambio con signo '||v_signo_actual||' para batch_id: '||p_batch_id||'  Tasa: '||p_comp.tax_rate||'  Importe: '||p_comp.difcam,1);

      ELSIF v_signo_procesado<>v_signo_actual THEN              -- registro con signo diferente del anteriormente procesado, se debe emitir un nuevo comprobante con este registro
        v_signo_procesado := v_signo_actual;
        xx_debug_pk.debug('Generando diferencia de cambio con signo '||v_signo_actual||' para batch_id: '||p_batch_id||'  Tasa: '||p_comp.tax_rate||'  Importe: '||p_comp.difcam,1);

      ELSE                                                      -- el signo de p_comp.difcam actual es igual al anteriormente procesados => es otro registro con igual signo pero distinta alicuota de IVA, en consecuencia hay que saltar el registro porque ya fue incluido esta linea en el comprobante previamente generado (se incluyen todas las lineas del mismo signo en cada comprobante que se genera)
        xx_debug_pk.debug('No se procesa la linea porque ya fue incluida en un comprobante previo: signo '||v_signo_actual||' para batch_id: '||p_batch_id||'  Tasa: '||p_comp.tax_rate||'  Importe: '||p_comp.difcam,1);
        CONTINUE; -- salta el registro

      END IF;

      -- 25/03/2015
      IF v_signo_actual > 0 THEN --if (v_total_dif_cambio > 0) then -- {
          -- es una nota de debito
          v_trx_type := 'ND';
          xx_debug_pk.debug ('Es nota de debito');
      ELSE
          -- es una nota de credito.
          xx_debug_pk.debug ('Es nota de credito');
          v_trx_type := 'NC';
      END IF; --}

      -- 2020 - Concurso Vicentin -- determinar si el recibo es de accionista
      SELECT  Nvl(hca.customer_class_code,'X')
      INTO    v_tipo_cliente
      FROM    hz_cust_accounts hca,
              hz_cust_acct_sites_all hcas,
              hz_cust_site_uses_all hcsu
      WHERE   hcsu.cust_acct_site_id = hcas.cust_acct_site_id
              AND hcas.cust_account_id = hca.cust_account_id
              AND HCSU.SITE_USE_ID=v_bill_to_site_use_id;

      -- 2020 - Concurso Vicentin -- determinar si el recibo es de accionista
      --        Si es accionista y la aplicacion tiene fecha 29/02/2020, entonces emitir comprobante X con esa fecha
      IF v_tipo_cliente='ACCIONISTAS' AND fnd_profile.value('ORG_ID')=83 THEN
        SELECT To_Char(Nvl(APPLY_DATE,SYSDATE),'DD/MM/YYYY'), Nvl(APPLY_DATE,SYSDATE)
        INTO   v_fecha_aplic, v_fecha_aplic_date
        FROM AR_RECEIVABLE_APPLICATIONS
        WHERE receivable_application_id=v_receivable_application_id;
/*
        SELECT To_Char(Nvl(APPLY_DATE,SYSDATE),'DD/MM/YYYY')
        INTO   v_fecha_aplic
        FROM AR_RECEIVABLE_APPLICATIONS
        WHERE receivable_application_id=v_receivable_application_id;  */

        IF v_fecha_aplic='29/02/2020' THEN
            xx_debug_pk.debug ('Generacion de cabecera, Solo para Accionistas aplicados con fecha 29/02/2020 en VIC, se genera comporbante X con esa fecha');
            if NOT(Generar_Cab_Accionistas(
                        v_receivable_application_id,
                        v_trx_type,
                        v_customer_id,
                        v_bill_to_site_use_id,
                        v_fecha_aplic_date,                                     -- 22/05/2020 Emitir X
                        v_trx_sequence,
                        v_org_name,
                        p_errmsg)) then
              xx_msg_pk.error (' Error en generando cabecera (Generar_Cab)');
              return false;
            end if ;
        ELSE
            xx_debug_pk.debug ('Generacion de cabecera');
            if NOT(Generar_Cab(
                        v_receivable_application_id,
                        v_trx_type,
                        v_customer_id,
                        v_bill_to_site_use_id,
                        v_trx_sequence,
                        v_org_name,
                        p_errmsg)) then
              xx_msg_pk.error (' Error en generando cabecera (Generar_Cab)');
              return false;
            end if ;
        END IF;
      ELSE
          xx_debug_pk.debug ('Generacion de cabecera');
          if NOT(Generar_Cab(
                      v_receivable_application_id,
                      v_trx_type,
                      v_customer_id,
                      v_bill_to_site_use_id,
                      v_trx_sequence,
                      v_org_name,
                      p_errmsg)) then
            xx_msg_pk.error (' Error en generando cabecera (Generar_Cab)');
            return false;
          end if ;
      END IF;

      -- 2020 - Concurso Vicentin -- determinar si el recibo es de accionista
      /*
      xx_debug_pk.debug ('Generacion de cabecera');
      if not ( Generar_Cab (
                v_receivable_application_id,
                v_trx_type,
                v_customer_id,
                v_bill_to_site_use_id,
                v_trx_sequence,
                v_org_name,
                p_errmsg)) then
          xx_msg_pk.error (' Error en generando cabecera (Generar_Cab)');
          return false;
      end if;  */

      -- TABLA TEMPORARIA PARA CREAR LINEAS DE FACTURAS
      DELETE FROM BOLINF.XX_AR_AUX_LINES;   -- 16/11/2026 limpia tablas temporales: un reintento en la misma transaccion (ej. error en build_trx) duplicaba lineas
      IF v_cant_comp = 1 THEN        -- si solo hay un signo, entonces hay que procesar todas las lineas, solo filtramos por diferencia_de_cambio <> 0
          --v_condicion := 'v.exchange_gain_loss !=0';
          FOR p_lin IN c_IGUAL_apl_trx(p_batch_id) LOOP
            INSERT INTO BOLINF.XX_AR_AUX_LINES
              (
              customer_trx_id,
              exchange_gain_loss,
              trx_number,
              receipt_number,
              batch_name
              )
              VALUES
              (
              p_lin.customer_trx_id,
              p_lin.exchange_gain_loss,  --p_lin.exchange_gain_loss*100 / (100+p_comp.tax_rate),
              p_lin.trx_number,
              p_lin.receipt_number,
              p_lin.name
              );
          END LOOP;

      ELSE
        IF v_signo_actual > 0 THEN   -- si se generan dos comprobantes, => si el signo actual es >0 generamos la condicion para procesar todas las lineas >0
          --v_condicion := 'v.exchange_gain_loss >0';
          FOR p_lin IN c_MAYOR_apl_trx(p_batch_id) LOOP
            INSERT INTO BOLINF.XX_AR_AUX_LINES
              (
              customer_trx_id,
              exchange_gain_loss,
              trx_number,
              receipt_number,
              batch_name
              )
              VALUES
              (
              p_lin.customer_trx_id,
              p_lin.exchange_gain_loss,  --p_lin.exchange_gain_loss*100 / (100+p_comp.tax_rate),
              p_lin.trx_number,
              p_lin.receipt_number,
              p_lin.name
              );
          END LOOP;

        ELSE                         -- si se generan dos comprobantes, => si el signo actual es <0 generamos la condicion para procesar todas las lineas <0
          --v_condicion := 'v.exchange_gain_loss <0';
          FOR p_lin IN c_MENOR_apl_trx(p_batch_id) LOOP
            INSERT INTO BOLINF.XX_AR_AUX_LINES
              (
              customer_trx_id,
              exchange_gain_loss,
              trx_number,
              receipt_number,
              batch_name
              )
              VALUES
              (
              p_lin.customer_trx_id,
              p_lin.exchange_gain_loss,  --p_lin.exchange_gain_loss*100 / (100+p_comp.tax_rate),
              p_lin.trx_number,
              p_lin.receipt_number,
              p_lin.name
              );
          END LOOP;
        END IF;
      END IF;
      v_line := 0;
      xx_debug_pk.debug ('Generacion de linea para receiv.id:' ||v_receivable_application_id);
      if not ( Generar_Lineas_cae_por_tax (
                v_org_name,
                v_trx_sequence,
                v_line,
                p_batch_id,
--                v_condicion,
                p_errmsg)) then
          xx_msg_pk.error (' Error generando linea (Generar_Lineas)');
          v_error_line := true;
      end if ;

      -- si se detecto algun error en alguna linea no sigue generando.
      if (v_error_line)  then
          return false;
      end if;

      -- arreglo de redondeo.
      select sum (extended_Amount)
      into v_sum
      from xx_ar_cust_trx_lines
      where trx_sequence = v_trx_sequence;
      xx_debug_pk.debug ('monto de cbte recien grabado:' || v_sum);
      xx_debug_pk.debug ('monto de dif de cambio ' || p_comp.difcam);

      v_total_a_generar:=0;
      IF v_cant_comp = 1 THEN        -- si solo hay un signo, entonces hay que procesar todas las lineas, solo filtramos por diferencia_de_cambio <> 0
          --v_condicion := 'v.exchange_gain_loss !=0';
          FOR p_total IN c_IGUAL_apl_trx(p_batch_id) LOOP
            v_total_a_generar := v_total_a_generar+p_total.exchange_gain_loss;
          END LOOP;
      ELSE
        IF v_signo_actual > 0 THEN   -- si se generan dos comprobantes, => si el signo actual es >0 generamos la condicion para procesar todas las lineas >0
          --v_condicion := 'v.exchange_gain_loss >0';
          FOR p_total IN c_MAYOR_apl_trx(p_batch_id) LOOP
            v_total_a_generar := v_total_a_generar+p_total.exchange_gain_loss;
          END LOOP;
        ELSE                         -- si se generan dos comprobantes, => si el signo actual es <0 generamos la condicion para procesar todas las lineas <0
          --v_condicion := 'v.exchange_gain_loss <0';
          FOR p_total IN c_MENOR_apl_trx(p_batch_id) LOOP
            v_total_a_generar := v_total_a_generar+p_total.exchange_gain_loss;
          END LOOP;
        END IF;
      END IF;

      if (v_sum != v_total_a_generar ) then --para redondear comparar el importe generado con la suma de todos las diferencias del signo que se proceso  --if (v_sum != p_comp.difcam ) then para redondear comparar el importe generado con la suma de todos las diferencias del signo que se proceso
          v_aux := v_sum - v_total_a_generar;
          xx_debug_pk.debug ('monto del redondeo, v_aux: ' || v_aux);
          update xx_ar_cust_trx_lines
          set unit_selling_price = unit_selling_price - v_aux,
              extended_amount = extended_amount - v_aux
          where trx_sequence = v_trx_sequence and rownum < 2;
      end if;
      -- fin arreglo por redondeo.


      -- generacion de comprobante.
      xx_debug_pk.debug ( 'llamada a generacion de cbte secuencia: ' || v_trx_sequence);

      xx_ar_gen_trx_pk.build_trx (
                     p_solo_valida      =>'N',
                     p_depura           =>'Y',
                     p_salida_errores   => p_error_out,
                     p_trx_sequence     => v_trx_sequence,
                     p_trx_generados    => v_trx_generados,
                     p_errmsg           => p_errmsg,
                     p_genera_dist      => 'Y');   -- 16/11/2026 Dif.Cambio a cuentas de ingreso de las facturas aplicadas


      xx_debug_pk.debug ('Aplica Factura Primero: '||v_xx_ar_aplica_fc);
      -- si no completo la tabla de generados es un error.
      if (v_trx_generados.count != 0) then
        if (v_trx_generados(1).customer_trx_id is null) then
            return false;
        end if;

        p_customer_trx_id := v_trx_generados(1).customer_trx_id;
        p_trx_number  := v_trx_generados(1).trx_number ;

        if Nvl(v_xx_ar_aplica_fc,'N') != 'Y' then --mlujan.15052014
          -- intenta revertir lo que hizo.
          -- 2020 - Concurso Vicentin -- determinar si el recibo es de accionista
          --if not ( ajusta_cbte (v_trx_type, p_customer_trx_id, 'AR', p_errmsg)) then  --FGM para que diferencie la actividad entre AP y AR
          --  xx_msg_pk.error (p_errmsg);
          --  return false;
          --end if ;
          -------------------------------------
          -- 2020 - Concurso Vicentin -- determinar si el recibo es de accionista
          IF v_tipo_cliente='ACCIONISTAS' AND fnd_profile.value('ORG_ID')=83 THEN
            IF Nvl(v_fecha_aplic, To_Char(SYSDATE,'DD/MM/YYYY'))='29/02/2020' THEN
                xx_debug_pk.debug ('Generacion de AJUSTE al comprobante por diferencia de cambio, Solo para Accionistas aplicados con fecha 29/02/2020 en VIC, se genera ajuste con fecha 29/02/2020');
                if not ( ajusta_cbte_accionistas (v_trx_type, p_customer_trx_id, 'AR', v_fecha_aplic_date, p_errmsg)) then  --FGM para que diferencie la actividad entre AP y AR
                    xx_msg_pk.error (p_errmsg);
                    return false;
                end if ;
            ELSE
                if not ( ajusta_cbte (v_trx_type, p_customer_trx_id, 'AR', p_errmsg)) then  --FGM para que diferencie la actividad entre AP y AR
                    xx_msg_pk.error (p_errmsg);
                    return false;
                end if ;
            END IF;
          ELSE
            if not ( ajusta_cbte (v_trx_type, p_customer_trx_id, 'AR', p_errmsg)) then  --FGM para que diferencie la actividad entre AP y AR
              xx_msg_pk.error (p_errmsg);
              return false;
            end if ;
          END IF;
-------------------------------------
        end if; --Fin IF Nvl(v_xx_ar_aplica_fc,'N') != 'Y'

        -- 27/01/2016 ampliar los 100 caracteres del campo descripcion en la tabla definitiva RA_CUSTOMER_TRX_LINES_ALL
        BEGIN
          SELECT ty.name
          INTO   v_customer_trx_type
          FROM   ra_customer_trx t,
                 ra_cust_trx_types ty
          WHERE t.customer_trx_id=p_customer_trx_id
                and t.cust_trx_type_id=ty.cust_trx_type_id;
        EXCEPTION
          WHEN OTHERS THEN v_customer_trx_type:='x';
        END;
        IF v_customer_trx_type='ND DIF CBIO' OR v_customer_trx_type='NC DIF CBIO' THEN
          FOR p_desc_comp IN c_desc_comp(p_customer_trx_id) LOOP
            UPDATE ra_customer_trx_lines_all
            SET description = p_desc_comp.description||SubStr(p_desc_comp.attribute12,1,140),
                attribute12 = NULL
            WHERE customer_trx_line_id = p_desc_comp.customer_trx_line_id;
          END LOOP;
        END IF;


        -- actualiza el batch source con el id de tipo de trx
        if not (update_batch (p_batch_id, p_customer_trx_id, v_attribute_customer_trx_id, p_errmsg))then
            xx_msg_pk.error (p_errmsg);
            return false;
        end if ;
        v_attribute_customer_trx_id:='XX_AR_CUSTOMER_TRX_ID2'; -- cuando se generan dos comprobantes => el id del segundo va en el ATTRIBUTE9(XX_AR_CUSTOMER_TRX_ID2) de la tabla AR_BATCHES_ALL

------------------------------------ eseeete return me cortaba        return true;
      else
        return false;
      end if;

    END LOOP;

    -- FGM Actualizacion de tipo de cambio, guardo el original en otro atributo
    -- del mismo dff. Esto se hace para que coincida la cuenta corriente unificada
    IF Nvl(p_ar_aplica_fc, 'N') = 'Y' THEN
      xx_debug_pk.debug ( 'Modificacion del tipo de cambio');

      SELECT Round(Sum(ata.TOT_AMOUNT_APPLIED_FROM) / Sum(ata.TOT_AMOUNT_APPLIED), 4)   tipo_cambio_nuevo
            ,ab_dfv.xx_ar_tipo_cambio_aplic
            --,Round(ab_dfv.xx_ar_tipo_cambio_aplic, 3)   tipo_cambio_orig
      INTO v_tipo_cambio_nuevo
          ,v_tipo_cambio_orig
      FROM XX_AR_TRX_TO_APPLY_V  ata
          ,ar_batches            ab
          ,ar_batches_all_dfv    ab_dfv
      WHERE ab.ROWID = ab_dfv.row_id
      AND   ata.batch_id = ab.batch_id
      AND   ata.batch_id = p_batch_id
      GROUP BY ab_dfv.xx_ar_tipo_cambio_aplic
      ;

      xx_debug_pk.debug ( 'Modificacion del tipo de cambio v_tipo_cambio_nuevo= '||v_tipo_cambio_nuevo);
      xx_debug_pk.debug ( 'Modificacion del tipo de cambio v_tipo_cambio_orig= '||v_tipo_cambio_orig);

      UPDATE ar_batches_all
      SET ATTRIBUTE10 = v_tipo_cambio_orig
         ,ATTRIBUTE7  = v_tipo_cambio_nuevo
      WHERE batch_id = p_batch_id
      ;

      xx_debug_pk.debug ( 'Modificacion del tipo de cambio Cant. Updates = '||SQL%ROWCOUNT );
      xx_debug_pk.debug ( 'Modificacion del tipo de cambio p_batch_id = '||p_batch_id);
      COMMIT;
    END IF;

    RETURN TRUE;

    xx_debug_pk.debug ( 'Genera_ND_o_Nc -');
END;

-----------------------------------------------------------
FUNCTION AJUSTA_CBTE (p_trx_type           in    varchar2,
                      p_customer_trx_id    in    number,
                      p_orig               in    varchar2 default 'AR',  --FGM para que diferencie la actividad entre AP y AR
                      p_errmsg             out   varchar2) return boolean
IS
v_payment_schedule_id number;
v_adj_rec           ar_adjustments%rowtype;
v_new_adjust_id     number;
v_receivables_trx_id     number;
v_new_adjust_number     ar_adjustments.adjustment_number%type;
l_return_status         VARCHAR2(100);
l_msg_count             NUMBER;
l_msg_data              VARCHAR2 (1000);
l_mesg                  VARCHAR2 (1000);


BEGIN

   xx_debug_pk.debug ( 'Ajusta_Cbte +');

    Begin

    -- Debe existir una sola cuota, porque es IMMEDIATE
    select payment_schedule_id
    into v_payment_schedule_id
    from ar_payment_schedules
    where customer_trx_id = p_customer_trx_id;

    Exception
        when others then
        p_errmsg := 'Error leyendo cuenta corriente para ' || 'customer_trx_id:' || p_customer_trx_id;
        return false;
    End;


    -- obtencion de la actividad de dif. de cambio.
    if not (Get_Activity_DifC (p_trx_type,p_orig,v_receivables_trx_id,p_errmsg)) then --FGM para que diferencie la actividad entre AP y AR
        return false;
    end if;

    -- Comienzo con el ajuste...
    v_adj_rec.type := 'INVOICE';
        v_adj_rec.payment_schedule_id := v_payment_schedule_id;
        v_adj_rec.receivables_trx_id  := v_receivables_trx_id;
        v_adj_rec.apply_date :=trunc (sysdate);
        v_adj_rec.gl_date :=trunc (sysdate);
        v_adj_rec.created_from :='ADJ-API';
        v_adj_rec.comments :='Ajuste por Diferencia de Cambio ';

    xx_debug_pk.debug ( 'v_adj_rec.receivables_trxc_id:' || v_receivables_trx_id);

      ar_adjust_pub.create_adjustment (
               p_api_name                 => 'AR_ADJUST_PUB'
              ,p_api_version              => 1.0
              ,p_init_msg_list            => FND_API.G_FALSE
              ,p_chk_approval_limits       => FND_API.G_FALSE
              ,p_commit_flag              => FND_API.G_FALSE
              ,p_validation_level         => FND_API.G_VALID_LEVEL_FULL
              ,p_return_status            => l_return_status
              ,p_msg_count                => l_msg_count
              ,p_msg_data                 => l_msg_data
              ,p_adj_Rec                  => v_adj_rec
              ,p_new_adjust_id  => v_new_adjust_id
              ,p_new_adjust_number  => v_new_adjust_number
        );

    if (l_return_status = fnd_api.g_ret_sts_unexp_error or
        l_Return_status = fnd_api.g_ret_sts_error) then
                xx_debug_pk.debug ('error en funcion  de ajuste:' || l_return_status);
                xx_msg_pk.error ('funcion  de ajuste retorna Error.');

                xx_debug_pk.debug ('l_msg_count:' || l_msg_count);
                xx_debug_pk.debug ('l_msg_data:' || l_msg_data);

        if (l_msg_count =1) then
            xx_Debug_pk.debug (l_msg_data);
             xx_msg_pk.error (l_msg_data);
        else
            if (l_msg_count > 1) then
                loop
                l_mesg := fnd_msg_pub.get;
                xx_Debug_pk.debug (l_mesg);
                xx_msg_pk.error (l_mesg);
                end loop;
            end if;
        end if;
        return false;
        end if ;

       xx_debug_pk.debug ( 'Ajusta_Cbte -');
    return true;
END;



-- 2020 - Concurso Vicentin -- determinar si el recibo es de accionista
FUNCTION AJUSTA_CBTE_ACCIONISTAS (p_trx_type	       in	   varchar2,
		                              p_customer_trx_id  in    number,
					                        p_orig             in    varchar2 default 'AR',  --FGM para que diferencie la actividad entre AP y AR
                                  p_fecha_aplic      in    date,                   -- 22/05/2020 Emitir X
                                  p_errmsg           out   varchar2) return boolean
IS
v_payment_schedule_id   number;
v_adj_rec               ar_adjustments%rowtype;
v_new_adjust_id         number;
v_receivables_trx_id    number;
v_new_adjust_number     ar_adjustments.adjustment_number%type;
l_return_status         VARCHAR2(100);
l_msg_count             NUMBER;
l_msg_data              VARCHAR2 (1000);
l_mesg                  VARCHAR2 (1000);
BEGIN

   xx_debug_pk.debug ( 'Ajusta_Cbte +');
    Begin
    -- Debe existir una sola cuota, porque es IMMEDIATE
    select payment_schedule_id
    into v_payment_schedule_id
    from ar_payment_schedules
    where customer_trx_id = p_customer_trx_id;

    Exception
        when others then
        p_errmsg := 'Error leyendo cuenta corriente para ' || 'customer_trx_id:' || p_customer_trx_id;
        return false;
    End;

    -- obtencion de la actividad de dif. de cambio.
    if not (Get_Activity_DifC (p_trx_type,p_orig,v_receivables_trx_id,p_errmsg)) then --FGM para que diferencie la actividad entre AP y AR
        return false;
    end if;

    -- Comienzo con el ajuste...
    v_adj_rec.type := 'INVOICE';
        v_adj_rec.payment_schedule_id := v_payment_schedule_id;
        v_adj_rec.receivables_trx_id  := v_receivables_trx_id;
        v_adj_rec.apply_date := Trunc(p_fecha_aplic); --trunc (sysdate);
        v_adj_rec.gl_date := Trunc(p_fecha_aplic);    --trunc (sysdate);
        v_adj_rec.created_from :='ADJ-API';
        v_adj_rec.comments :='Ajuste por Diferencia de Cambio ';

    xx_debug_pk.debug ( 'v_adj_rec.receivables_trxc_id:' || v_receivables_trx_id);

      ar_adjust_pub.create_adjustment (
               p_api_name                 => 'AR_ADJUST_PUB'
              ,p_api_version              => 1.0
              ,p_init_msg_list            => FND_API.G_FALSE
              ,p_chk_approval_limits      => FND_API.G_FALSE
              ,p_commit_flag              => FND_API.G_FALSE
              ,p_validation_level         => FND_API.G_VALID_LEVEL_FULL
              ,p_return_status            => l_return_status
              ,p_msg_count                => l_msg_count
              ,p_msg_data                 => l_msg_data
              ,p_adj_Rec                  => v_adj_rec
              ,p_new_adjust_id            => v_new_adjust_id
              ,p_new_adjust_number        => v_new_adjust_number
        );

    if (l_return_status = fnd_api.g_ret_sts_unexp_error or
        l_Return_status = fnd_api.g_ret_sts_error) then
                xx_debug_pk.debug ('error en funcion  de ajuste:' || l_return_status);
                xx_msg_pk.error ('funcion  de ajuste retorna Error.');

                xx_debug_pk.debug ('l_msg_count:' || l_msg_count);
                xx_debug_pk.debug ('l_msg_data:' || l_msg_data);

        if (l_msg_count =1) then
            xx_Debug_pk.debug (l_msg_data);
             xx_msg_pk.error (l_msg_data);
        else
            if (l_msg_count > 1) then
                loop
                l_mesg := fnd_msg_pub.get;
                xx_Debug_pk.debug (l_mesg);
                xx_msg_pk.error (l_mesg);
                end loop;
            end if;
        end if;
        return false;
        end if ;
       xx_debug_pk.debug ( 'Ajusta_Cbte -');
    return true;
END;


------------------------------------------------------------------------
FUNCTION Generar_Cab (  p_receivable_trx_id    IN    number,
            p_trx_type        in    varchar2,
            p_bill_to_customer_id    in    number,
            p_bill_to_site_use_id    in    number,
            p_trx_sequence        out    number,
            p_org_name        out    varchar2,
            p_errmsg        out    varchar2)
            return boolean
IS
v_org_id    number;
v_tax_calc    varchar2(2);
v_term_id    number;
v_bill_to_customer_ref    hz_cust_accounts.orig_system_reference%type;
v_name        ra_cust_trx_types_all.name%type;
v_user_id    number;
v_batch_source_id number;
v_batch_source_name    ra_batch_sources_all.name%type;
v_bill_to_address_id number;
v_cust_trx_type_id number;
v_date        date;
v_ok_cab    boolean;
v_planta    varchar2(30);
BEGIN

    xx_debug_pk.debug ('Generar_Cab (+)  ');

    -- obtencion de la secuencia.
    xx_debug_pk.debug ('antes de obtencion de secuencia  ');
    select XX_AR_CUST_TRX_S.nextval
    into p_trx_sequence
    from dual;

    v_ok_cab:= true;

    -- obtencion del tipo de trx de nd o nc
    xx_debug_pk.debug ('antes de obtencion de trxtype  ');
    if not (Get_Cust_Trx_Type_DifC (p_trx_type, v_cust_trx_type_id,  v_name, v_tax_calc, p_errmsg))then
            xx_msg_pk.error (p_errmsg);
            v_ok_cab := false;
    else
        xx_debug_pk.debug ('calcula impuesto?');
        if (v_tax_calc = 'Y') then
            p_errmsg := 'El tipo de transaccion para dif. de ' ||
            'cambio (' || v_name || ') no deberia calcular impuestos.';
            xx_msg_pk.error (p_errmsg);
            v_ok_cab := false;
        end if ;
    end if;

    xx_debug_pk.debug ('obtencion de tipo trx:' || v_cust_trx_type_id);

    v_planta      := fnd_profile.value ('XX_AR_PLANTA');
    xx_debug_pk.debug ('obtencion de Planta:' || v_planta);
    if (v_planta is null) then
        xx_msg_pk.error ('La planta no puede ser nula. verifique perfil asociado XX_AR_PLANTA');
        v_ok_cab := false;
    end if;

    -- obtener el id de address en base a site use.
    v_org_id  := fnd_profile.value('ORG_ID');
    v_user_id := fnd_global.user_id;
    v_date       := trunc(sysdate);

    -- obtencion de la organizacion
    if not (xx_util_pk.get_org_name(v_org_id,p_org_name, p_errmsg)) then
        v_ok_cab := false;
        xx_msg_pk.error (p_errmsg);
    end if;

    -- el termino de pago es IMMEDIATE siempre
    v_term_id := 5;

    -- obtener el ref dado el id
    if not (xx_ar_gral_pk.get_customer_ref (p_bill_to_customer_id,
        v_bill_to_customer_ref,
        p_errmsg)) then
        v_ok_cab := false;
        xx_msg_pk.error (p_errmsg);
    end if;

    -- obtener el id de direccion dato el site use id
    if not (xx_ar_gral_pk.get_address_id (p_bill_to_site_use_id,
        v_bill_to_address_id,
        p_errmsg)) then
        v_ok_cab := false;
        xx_msg_pk.error (p_errmsg);
    end if;

    if not (xx_ar_gral_pk.Get_Batch_Source_id (
        v_cust_trx_type_id,
        null, -- p_branch_code lo deduce de perfil.
        'INV',
        v_bill_to_address_id,
        v_bill_to_address_id,
        sysdate,
        v_batch_source_id,
        v_batch_source_name,
        p_errmsg ) ) then
         xx_msg_pk.error (p_errmsg);
        v_ok_cab := false;
    end if;

    IF not ( v_ok_cab ) then
        return false;
    end if;

    -- comienzo con la insersion de las tablas customs de vicentin.
    Insert into  XX_AR_CUST_TRX_ALL
        (
        origen,
        org_name,
        trx_sequence,
        trx_type,
        term_id,
        bill_to_customer_id,
        bill_to_customer_ref,
        bill_to_Address_id,
        bill_to_Address_ref,
        bill_to_site_use_id,
        cust_trx_type_id,
        batch_source_name,
        trx_date,
        gl_Date,
        currency_code,  -- es la funcional seguro.
        attribute1, -- atributo de la planta
        last_update_date,
        last_updated_by,
        creation_date,
        created_by
        )
        Values
        ('DIF CAMBIO',
        p_org_name,
        p_trx_sequence,
        p_trx_type, -- ND, NC
        v_term_id,
        p_bill_to_customer_id,
        v_bill_to_customer_ref,
        v_bill_to_Address_id,
        null,
        p_bill_to_site_use_id,
        v_cust_trx_type_id,
        v_batch_source_name,
        v_date,
        v_date,
        Arp_Global.Functional_Currency,
        v_planta,
        v_date,
        v_user_id,
        v_date,
        v_user_id
        );

    xx_debug_pk.debug ('Generar_Cab (-)  ');
    return v_ok_cab;

    Exception
        when others then
        p_errmsg := ' Error inesperado Genera_Cab:' || SQLERRM;
        xx_msg_pk.error (p_errmsg);
        return false;
END;

----------------------------------------------------------------------------------------------------------------------------------------------------
-- 2020 - Concurso Vicentin -- determinar si el recibo es de accionista
-- Generacion de cabecera, Solo para Accionistas aplicados con fecha 29/02/2020 en VIC, se genera comporbante X con esa fecha.
FUNCTION Generar_Cab_Accionistas
         (  p_receivable_trx_id    IN    number,
            p_trx_type        in    varchar2,
            p_bill_to_customer_id    in    number,
            p_bill_to_site_use_id    in    number,
            p_fecha_aplic           IN    date,                                 -- 22/05/2020 Emitir X
            p_trx_sequence        out    number,
            p_org_name        out    varchar2,
            p_errmsg        out    varchar2)
            return boolean
IS
v_org_id    number;
v_tax_calc    varchar2(2);
v_term_id    number;
v_bill_to_customer_ref    hz_cust_accounts.orig_system_reference%type;
v_name        ra_cust_trx_types_all.name%type;
v_user_id    number;
v_batch_source_id number;
v_batch_source_name    ra_batch_sources_all.name%type;
v_bill_to_address_id number;
v_cust_trx_type_id number;
v_date        date;
v_ok_cab    boolean;
v_planta    varchar2(30);
BEGIN

    xx_debug_pk.debug ('Generar_Cab_Accionistas (+)  ');

    -- obtencion de la secuencia.
    xx_debug_pk.debug ('antes de obtencion de secuencia  ');
    select XX_AR_CUST_TRX_S.nextval
    into p_trx_sequence
    from dual;

    v_ok_cab:= true;

    -- obtencion del tipo de trx de nd o nc
    xx_debug_pk.debug ('antes de obtencion de trxtype  ');
    if not (Get_Cust_Trx_Type_DifC (p_trx_type, v_cust_trx_type_id,  v_name, v_tax_calc, p_errmsg))then
            xx_msg_pk.error (p_errmsg);
            v_ok_cab := false;
    else
        xx_debug_pk.debug ('calcula impuesto?');
        if (v_tax_calc = 'Y') then
            p_errmsg := 'El tipo de transaccion para dif. de ' ||
            'cambio (' || v_name || ') no deberia calcular impuestos.';
            xx_msg_pk.error (p_errmsg);
            v_ok_cab := false;
        end if ;
    end if;

    xx_debug_pk.debug ('obtencion de tipo trx:' || v_cust_trx_type_id);

    v_planta      := fnd_profile.value ('XX_AR_PLANTA');
    xx_debug_pk.debug ('obtencion de Planta:' || v_planta);
    if (v_planta is null) then
        xx_msg_pk.error ('La planta no puede ser nula. verifique perfil asociado XX_AR_PLANTA');
        v_ok_cab := false;
    end if;

    -- obtener el id de address en base a site use.
    v_org_id  := fnd_profile.value('ORG_ID');
    v_user_id := fnd_global.user_id;
    v_date       := trunc(sysdate);

    -- obtencion de la organizacion
    if not (xx_util_pk.get_org_name(v_org_id,p_org_name, p_errmsg)) then
        v_ok_cab := false;
        xx_msg_pk.error (p_errmsg);
    end if;

    -- el termino de pago es IMMEDIATE siempre
    v_term_id := 5;

    -- obtener el ref dado el id
    if not (xx_ar_gral_pk.get_customer_ref (p_bill_to_customer_id,
        v_bill_to_customer_ref,
        p_errmsg)) then
        v_ok_cab := false;
        xx_msg_pk.error (p_errmsg);
    end if;

    -- obtener el id de direccion dato el site use id
    if not (xx_ar_gral_pk.get_address_id (p_bill_to_site_use_id,
        v_bill_to_address_id,
        p_errmsg)) then
        v_ok_cab := false;
        xx_msg_pk.error (p_errmsg);
    end if;

    if not (xx_ar_gral_pk.Get_Batch_Source_id (
        v_cust_trx_type_id,
        null, -- p_branch_code lo deduce de perfil.
        'INV',
        v_bill_to_address_id,
        v_bill_to_address_id,
        --sysdate,                                                              -- 22/05/2020 Emitir X
        p_fecha_aplic,                                                          -- 22/05/2020 Emitir X
        v_batch_source_id,
        v_batch_source_name,
        p_errmsg ) ) then
         xx_msg_pk.error (p_errmsg);
        v_ok_cab := false;
    end if;

    IF not ( v_ok_cab ) then
        return false;
    end if;

    -- comienzo con la insersion de las tablas customs de vicentin.
    Insert into  XX_AR_CUST_TRX_ALL
        (
        origen,
        org_name,
        trx_sequence,
        trx_type,
        term_id,
        bill_to_customer_id,
        bill_to_customer_ref,
        bill_to_Address_id,
        bill_to_Address_ref,
        bill_to_site_use_id,
        cust_trx_type_id,
        batch_source_name,
        trx_date,
        gl_Date,
        currency_code,  -- es la funcional seguro.
        attribute1, -- atributo de la planta
        last_update_date,
        last_updated_by,
        creation_date,
        created_by
        )
        Values
        ('DIF CAMBIO',
        p_org_name,
        p_trx_sequence,
        p_trx_type, -- ND, NC
        v_term_id,
        p_bill_to_customer_id,
        v_bill_to_customer_ref,
        v_bill_to_Address_id,
        null,
        p_bill_to_site_use_id,
        v_cust_trx_type_id,
        v_batch_source_name,
        To_Date('29/02/2020','dd/mm/yyyy'), --v_date,
        To_Date('29/02/2020','dd/mm/yyyy'), --v_date,
        Arp_Global.Functional_Currency,
        v_planta,
        v_date,
        v_user_id,
        v_date,
        v_user_id
        );

    xx_debug_pk.debug ('Generar_Cab_Accionistas (-)  ');
    return v_ok_cab;

    Exception
        when others then
        p_errmsg := ' Error inesperado Generar_Cab_Accionistas:' || SQLERRM;
        xx_msg_pk.error (p_errmsg);
        return false;
END;
----------------------------------------------------------------------------------------------------------------------------------------------------


-----------------------------------------------------------------------------------------
FUNCTION Generar_Lineas_cae_por_tax
         (p_org_name        IN   VARCHAR2,
          p_trx_sequence    IN   VARCHAR2,
          p_trx_line        IN   OUT NUMBER,
          p_batch_id        IN   NUMBER,
--          p_condicion       IN   VARCHAR2,
          p_errmsg          OUT  VARCHAR2) RETURN BOOLEAN
-----------------------------------------------------------------------------------------
IS
v_ok      boolean;
v_user_id number default fnd_global.user_id;
v_date    date default trunc(sysdate);
v_nulo    number default null;

v_vat_tax_id      number;
v_tax_rate        number;
v_memo_line_id    number;
v_monto           number;
v_montot_tax      number;

v_cantidad        number;
v_master_org_id   number;
v_warehouse_id    number;
v_description     VARCHAR2(5000);  -- 01/06/2011
v_line_number     number;
v_link_to_line_number    number;

v_first                  BOOLEAN;
v_exchange_gain_loss     NUMBER;
v_trx_number             VARCHAR2(10000);
v_control_trx_number     VARCHAR2(10000);
v_lot_name               VARCHAR2(1000);
v_control_lot_name       VARCHAR2(1000);
aux_vat_tax_id           NUMBER;
aux_tax_rate             NUMBER;
v_tax_id                 NUMBER;
v_dist_ccid              NUMBER;   -- 16/11/2026 Dif.Cambio a cuentas de ingreso de las facturas aplicadas
v_memo_ccid              NUMBER;   -- 16/11/2026 Dif.Cambio a cuentas de ingreso de las facturas aplicadas

V1 VARCHAR2(100);
V2 VARCHAR2(150);

/*
CURSOR c_apl_trx IS
  SELECT v.customer_trx_id
        ,v.exchange_gain_loss
        ,v.trx_number
        ,v.receipt_number
        ,b.name
  FROM  XX_AR_TRANS_TO_APPLY_V V,
        AR_BATCHES_V B
  WHERE v.batch_id       = p_batch_id and
        v.currency_code != v.receipt_currency_code  and
        p_condicion      --and                                   --v.exchange_gain_loss !=0 and
        v.batch_id       = b.batch_id;
*/
CURSOR c_apl_trx IS
  SELECT customer_trx_id
        ,exchange_gain_loss
        ,trx_number
        ,receipt_number
        ,batch_name
  FROM  BOLINF.XX_AR_AUX_LINES;


/* -- 16/11/2026 Dif.Cambio a cuentas de ingreso de las facturas aplicadas (cursor original)
CURSOR c_aux_comp_mas_imp IS
  SELECT   customer_trx_id
          ,exchange_gain_loss
          ,trx_number
          ,receipt_number
          ,lot_name
          ,vat_tax_id
          ,tax_rate
  FROM    bolinf.xx_aux_como_mas_imp
  ORDER BY tax_rate;
  --ORDER BY vat_tax_id,tax_rate;
*/
-- 16/11/2026 Dif.Cambio a cuentas de ingreso de las facturas aplicadas
-- la diferencia de cambio de cada comprobante se prorratea segun sus distribuciones REV
-- (por cuenta contable) y se agrupa por alicuota de IVA + cuenta de ingreso.
-- Si el comprobante no tiene distribuciones REV, dist_ccid queda NULL y se usa la cuenta del memo de dif. de cambio.
CURSOR c_aux_comp_mas_imp IS
  SELECT   a.customer_trx_id
          ,a.exchange_gain_loss * NVL(d.amt / d.tot, 1)  exchange_gain_loss
          ,a.trx_number
          ,a.receipt_number
          ,a.lot_name
          ,a.vat_tax_id
          ,a.tax_rate
          ,d.code_combination_id                         dist_ccid
  FROM    bolinf.xx_aux_como_mas_imp a
          LEFT JOIN
          (SELECT  g.customer_trx_id
                  ,g.code_combination_id
                  ,SUM(g.amount)                                              amt
                  ,SUM(SUM(g.amount)) OVER (PARTITION BY g.customer_trx_id)   tot
           FROM    ra_cust_trx_line_gl_dist_all g
           WHERE   g.account_class    = 'REV'
                   AND g.account_set_flag = 'N'
                   AND g.customer_trx_id IN (SELECT x.customer_trx_id FROM bolinf.xx_aux_como_mas_imp x)
           GROUP BY g.customer_trx_id, g.code_combination_id
           HAVING  SUM(g.amount) <> 0
          ) d
          ON  d.customer_trx_id = a.customer_trx_id
          AND d.tot <> 0
  ORDER BY a.tax_rate, d.code_combination_id, a.trx_number;

BEGIN
  xx_debug_pk.debug ('Generar_Lineas (+1)  ');

  -- 16/11/2026 Dif.Cambio a cuentas de ingreso de las facturas aplicadas
  -- cuenta de ingreso del memo de dif. de cambio (se usa cuando el comprobante no tiene distribuciones REV)
  IF NOT (Get_Memo_DifC (v_memo_line_id , p_errmsg)) then
      xx_msg_pk.error (p_errmsg);
      return false;
  END IF;
  BEGIN
    SELECT gl_id_rev
    INTO   v_memo_ccid
    FROM   ar_memo_lines_all_b
    WHERE  memo_line_id = v_memo_line_id
           AND rownum = 1;
  EXCEPTION
    WHEN OTHERS THEN
      v_memo_ccid := NULL;
  END;
  xx_debug_pk.debug ('Cuenta de ingreso del memo de dif. de cambio (gl_id_rev): ' || v_memo_ccid);
  v_ok := true;

  v_master_org_id := oe_sys_parameters.value('MASTER_ORGANIZATION_ID');
  xx_debug_pk.debug ('v_master_org:' || v_master_org_id) ;

  v_exchange_gain_loss := 0;
  v_trx_number         := null;
  v_control_trx_number := null;
  v_lot_name           := null;
  v_first              := true;

  DELETE FROM bolinf.xx_aux_como_mas_imp;   -- 16/11/2026 limpia tablas temporales: un reintento en la misma transaccion (ej. error en build_trx) duplicaba lineas
  -- armo una tabla con cada comprobante que tiene diferencia de cambio y el iva que lo grava (se asume una unica alicuota de iva por comprobante)
  FOR r_apl_trx IN c_apl_trx LOOP
      BEGIN
-------------------------------------------------
--  aca puedo poner un parametro mas y ver si:
--  solo tengo en cuenta los negativos
--  solo tengo en cuenta los positivos
--  sumo todos (negativos y positivos son de la misma alicuota)

--    esta tabla me dice si la diferencia a generar es + o - y se relaciona con la tabla ra_customer_trx_lines l
--    SELECT v.exchange_gain_loss
--    FROM  XX_AR_TRANS_TO_APPLY_V V,
--    WHERE a.customer_trx_id = l.customer_trx_id
--------------------------------------------------
        select
              l.vat_tax_id,
              l.tax_rate
        into  aux_vat_tax_id
             ,aux_tax_rate
        from ra_customer_trx_lines l
            ,ar_vat_tax t
            ,jl_zz_ar_tx_categry_v cat
        where customer_trx_id = r_apl_trx.customer_trx_id
              and line_type='TAX'
              and l.vat_tax_id = t.vat_tax_id
              and nvl(l.extended_amount,0)<>0
              and t.tax_type='VAT'
              and nvl(t.global_attribute1,-1)=cat.tax_category_id
              and cat.tax_category='VAT'
              and rownum<=1;
      EXCEPTION
        WHEN OTHERS THEN BEGIN
          aux_vat_tax_id := -1;
          aux_tax_rate   := 0;
        END;
      END;


      INSERT INTO bolinf.xx_aux_como_mas_imp
          (customer_trx_id
          ,exchange_gain_loss
          ,trx_number
          ,receipt_number
          ,lot_name
          ,vat_tax_id
          ,tax_rate)
      VALUES
          (r_apl_trx.customer_trx_id
          ,r_apl_trx.exchange_gain_loss
          ,r_apl_trx.trx_number
          ,r_apl_trx.receipt_number
          ,r_apl_trx.batch_name
          ,aux_vat_tax_id
          ,aux_tax_rate);
  END LOOP;

  -- recorro el cursor, sumarizo los comprobantes con misma alicuota iva y genero una linea LINE y una TAX por cada grupo
  v_first := TRUE;
  FOR r_aux_comp_mas_imp IN c_aux_comp_mas_imp LOOP
      IF v_first THEN
        v_first                 := FALSE;
        v_trx_number            := r_aux_comp_mas_imp.trx_number;
        v_control_trx_number    := r_aux_comp_mas_imp.trx_number;
        v_exchange_gain_loss    := r_aux_comp_mas_imp.exchange_gain_loss;
        v_vat_tax_id            := r_aux_comp_mas_imp.vat_tax_id;
        v_tax_rate              := r_aux_comp_mas_imp.tax_rate;
        v_dist_ccid             := r_aux_comp_mas_imp.dist_ccid;   -- 16/11/2026 Dif.Cambio a cuentas de ingreso de las facturas aplicadas
        v_lot_name              := r_aux_comp_mas_imp.lot_name;
        v_control_lot_name      := r_aux_comp_mas_imp.lot_name;
      ELSE
        -- mismo iva ==> acumulo importe, sino inserto la linea generada y me preparo para procesar la proxima alicuota.
        --IF v_vat_tax_id = r_aux_comp_mas_imp.vat_tax_id then
        --IF v_tax_rate = r_aux_comp_mas_imp.tax_rate then   -- 16/11/2026 Dif.Cambio a cuentas de ingreso de las facturas aplicadas
        IF v_tax_rate = r_aux_comp_mas_imp.tax_rate AND NVL(v_dist_ccid,-1) = NVL(r_aux_comp_mas_imp.dist_ccid,-1) then
            v_exchange_gain_loss := v_exchange_gain_loss + r_aux_comp_mas_imp.exchange_gain_loss;
            IF v_control_trx_number <> r_aux_comp_mas_imp.trx_number THEN
                IF Length(v_trx_number    ||', '||r_aux_comp_mas_imp.trx_number)<3000 THEN
                  v_trx_number         := v_trx_number    ||', '||r_aux_comp_mas_imp.trx_number;
                END IF;
                v_control_trx_number := r_aux_comp_mas_imp.trx_number;
            END IF;
            IF v_control_lot_name<>r_aux_comp_mas_imp.lot_name THEN
                v_lot_name        := v_lot_name||', '||r_aux_comp_mas_imp.lot_name;
                v_control_lot_name:= r_aux_comp_mas_imp.lot_name;
            END IF;
        ELSE
            -- si la linea original tiene impuesto==> inserto una linea tipo LINE y una tipo TAX, de lo contrario solo inserto una linea tipo LINE.
            IF v_vat_tax_id=(-1) THEN
                v_monto       := v_exchange_gain_loss;
                v_montot_tax  := 0;
            ELSE
                v_monto       := ROUND(v_exchange_gain_loss*100/(v_tax_rate+100),2);
                v_montot_tax  := ROUND(v_exchange_gain_loss*v_tax_rate/(v_tax_rate+100),2);
            END IF;

            IF NOT (Get_Memo_DifC (v_memo_line_id , p_errmsg)) then
                xx_msg_pk.error (p_errmsg);
                return false;
            END IF;
            v_warehouse_id        := v_master_org_id;
            p_trx_line            := p_trx_line + 1;
            v_line_number         := p_trx_line;
            v_link_to_line_number := p_trx_line;
            v_description         := 'Recibo: ' ||v_lot_name|| '- Comprobantes: ' || v_trx_number;
            v_cantidad            := 1;

            Insert into  XX_AR_CUST_TRX_LINES_ALL
                (
                  org_name,
                  trx_sequence,
                  line_sequence,
                  link_line_sequence,
                  quantity,
                  unit_selling_price,
                  extended_amount,
                  line_type,
                  description,
                  memo_line_id,
                  warehouse_id,
                  vat_tax_id,
                  tax_rate,
                  global_attribute_category,  -- FIX T-NO GRAVADA
                  global_attribute3,          -- FIX T-NO GRAVADA
                  dist_ccid,                  -- 16/11/2026 Dif.Cambio a cuentas de ingreso de las facturas aplicadas
                  last_update_date,
                  last_updated_by,
                  creation_date,
                  created_by
                )
            Values
                (
                  p_org_name,
                  p_trx_sequence,
                  p_trx_line,
                  v_link_to_line_number,
                  v_cantidad,
                  v_monto,
                  v_monto,
                  'LINE',
                  SubStr(v_description,1,100),
                  v_memo_line_id,
                  v_warehouse_id,
                  NULL, --v_vat_tax_id,
                  NULL, --v_tax_rate,
                  CASE WHEN v_vat_tax_id = -1 THEN 'JL.AR.ARXTWMAI.LINES' ELSE NULL END,  -- FIX T-NO GRAVADA
                  CASE WHEN v_vat_tax_id = -1 THEN 'T-NO GRAVADA' ELSE NULL END,           -- FIX T-NO GRAVADA
                  NVL(v_dist_ccid, v_memo_ccid),                                           -- 16/11/2026 Dif.Cambio a cuentas de ingreso de las facturas aplicadas
                  v_date,
                  v_user_id,
                  v_date,
                  v_user_id
                );

            -- si la linea original tiene impuesto==> inserto una linea tipo TAX.
            IF v_vat_tax_id<>(-1) THEN
                    v_memo_line_id := null;
                    p_trx_line     := p_trx_line + 1;

                    Insert into  XX_AR_CUST_TRX_LINES_ALL
                    (
                      org_name,
                      trx_sequence,
                      line_sequence,
                      link_line_sequence,
                      quantity,
                      unit_selling_price,
                      extended_amount,
                      line_type,
                      description,
                      memo_line_id,
                      warehouse_id,
                      vat_tax_id,
                      tax_rate,
                      last_update_date,
                      last_updated_by,
                      creation_date,
                      created_by
                    )
                    Values
                    (
                      p_org_name,
                      p_trx_sequence,
                      p_trx_line,
                      v_link_to_line_number,
                      v_nulo,
                      v_nulo,
                      v_montot_tax,
                      'TAX',
                      SubStr(v_description,1,100),
                      v_memo_line_id,
                      v_warehouse_id,
                      v_vat_tax_id,
                      v_tax_rate,
                      v_date,
                      v_user_id,
                      v_date,
                      v_user_id
                    );

            END IF;  -- si la linea original tiene impuesto==> inserto una linea tipo TAX.
            --reinicializo variables para procesar la proxima alicuota
            v_trx_number            := r_aux_comp_mas_imp.trx_number;
            v_exchange_gain_loss    := r_aux_comp_mas_imp.exchange_gain_loss;
            v_vat_tax_id            := r_aux_comp_mas_imp.vat_tax_id;
            v_tax_rate              := r_aux_comp_mas_imp.tax_rate;
            v_dist_ccid             := r_aux_comp_mas_imp.dist_ccid;   -- 16/11/2026 Dif.Cambio a cuentas de ingreso de las facturas aplicadas
            v_lot_name              := r_aux_comp_mas_imp.lot_name;
            v_control_lot_name      := r_aux_comp_mas_imp.lot_name;
            v_control_trx_number    := r_aux_comp_mas_imp.trx_number;

        END IF;  -- mismo iva ==> acumulo importe, sino inserto la linea generada y me preparo para procesar la proxima alicuota.

      END IF; -- IF v_first THEN

  END LOOP; -- FOR r_aux_comp_mas_imp IN c_aux_comp_mas_imp LOOP
            -- insertar el ultimo registro procesado (linea mas impuesto)
            -- si la linea original tiene impuesto==> inserto una linea tipo LINE y una tipo TAX, de lo contrario solo inserto una linea tipo LINE.
            IF v_vat_tax_id=(-1) THEN
                v_monto       := v_exchange_gain_loss;
                v_montot_tax  := 0;
            ELSE
                v_monto       := ROUND(v_exchange_gain_loss*100/(v_tax_rate+100),2);
                v_montot_tax  := ROUND(v_exchange_gain_loss*v_tax_rate/(v_tax_rate+100),2);
            END IF;
            IF NOT (Get_Memo_DifC (v_memo_line_id , p_errmsg)) then
                      xx_msg_pk.error (p_errmsg);
                      return false;
            END IF;

            v_warehouse_id        := v_master_org_id;
            p_trx_line            := p_trx_line + 1;
            v_line_number         := p_trx_line;
            v_link_to_line_number := p_trx_line;
            v_description         := SubStr('Recibo: ' ||v_lot_name|| '- Comprobantes: ' || v_trx_number,1,5000);
            v_cantidad            := 1;

            Insert into  XX_AR_CUST_TRX_LINES_ALL
                (
                  org_name,
                  trx_sequence,
                  line_sequence,
                  link_line_sequence,
                  quantity,
                  unit_selling_price,
                  extended_amount,
                  line_type,
                  description,
                  attribute12,          -- 27/01/2016 ampliar los 100 caracteres del campo descripcion en la tabla definitiva RA_CUSTOMER_TRX_LINES_ALL
                  memo_line_id,
                  warehouse_id,
                  vat_tax_id,
                  tax_rate,
                  global_attribute_category,  -- FIX T-NO GRAVADA
                  global_attribute3,          -- FIX T-NO GRAVADA
                  dist_ccid,                  -- 16/11/2026 Dif.Cambio a cuentas de ingreso de las facturas aplicadas
                  last_update_date,
                  last_updated_by,
                  creation_date,
                  created_by
                )
            Values
                (
                  p_org_name,
                  p_trx_sequence,
                  p_trx_line,
                  v_link_to_line_number,
                  v_cantidad,
                  v_monto,
                  v_monto,
                  'LINE',
                  SubStr(v_description,1,100),
                  SubStr(v_description,101,150), -- 27/01/2016 ampliar los 100 caracteres del campo descripcion en la tabla definitiva RA_CUSTOMER_TRX_LINES_ALL
                  v_memo_line_id,
                  v_warehouse_id,
                  NULL, --v_vat_tax_id,
                  NULL, --v_tax_rate,
                  CASE WHEN v_vat_tax_id = -1 THEN 'JL.AR.ARXTWMAI.LINES' ELSE NULL END,  -- FIX T-NO GRAVADA
                  CASE WHEN v_vat_tax_id = -1 THEN 'T-NO GRAVADA' ELSE NULL END,           -- FIX T-NO GRAVADA
                  NVL(v_dist_ccid, v_memo_ccid),                                           -- 16/11/2026 Dif.Cambio a cuentas de ingreso de las facturas aplicadas
                  v_date,
                  v_user_id,
                  v_date,
                  v_user_id
                );

            -- si la linea original tiene impuesto==> inserto una linea tipo TAX.
            IF v_vat_tax_id<>(-1) THEN
                    v_memo_line_id := null;
                    v_description  := null;
                    p_trx_line     := p_trx_line + 1;

                    Insert into  XX_AR_CUST_TRX_LINES_ALL
                    (
                      org_name,
                      trx_sequence,
                      line_sequence,
                      link_line_sequence,
                      quantity,
                      unit_selling_price,
                      extended_amount,
                      line_type,
                      description,
                      memo_line_id,
                      warehouse_id,
                      vat_tax_id,
                      tax_rate,
                      last_update_date,
                      last_updated_by,
                      creation_date,
                      created_by
                    )
                    Values
                    (
                      p_org_name,
                      p_trx_sequence,
                      p_trx_line,
                      v_link_to_line_number,
                      v_nulo,
                      v_nulo,
                      v_montot_tax,
                      'TAX',
                      SubStr(v_description,1,100),
                      v_memo_line_id,
                      v_warehouse_id,
                      v_vat_tax_id,
                      v_tax_rate,
                      v_date,
                      v_user_id,
                      v_date,
                      v_user_id
                    );
            END IF;  -- si la linea original tiene impuesto==> inserto una linea tipo TAX.

    xx_debug_pk.debug ('Generar_Line (-)  ');
  return v_ok;

END;

----**********************************---------------------------------------------------------------------------------------------------------------------------------




-----------------------------------------------------------------------------------------
FUNCTION Generar_Lineas_cae
         (p_org_name        in   varchar2,
          p_trx_sequence    in   varchar2,
          p_trx_line        in   out number,
          p_batch_id        IN   NUMBER,  --p_inv_customer_trx_id     in     number,
          p_errmsg          out  varchar2)
            return boolean
-----------------------------------------------------------------------------------------
IS
v_ok    boolean;
v_user_id number default fnd_global.user_id;
v_date         date default trunc(sysdate);
v_nulo    number default null;

v_vat_tax_id      number;
v_tax_rate        number;
v_memo_line_id  number;
v_monto              number;
v_montot_tax    number;

v_cantidad        number;
v_master_org_id    number;
v_warehouse_id  number;
v_description      VARCHAR2(5000);  -- 01/06/2011
v_line_number      number;
v_link_to_line_number    number;

v_first                   BOOLEAN;
v_exchange_gain_loss      NUMBER;
v_trx_number              VARCHAR2(5000);
v_control_trx_number      VARCHAR2(5000);
--v_receipt_number          VARCHAR2(1000);
--v_control_receipt_number  VARCHAR2(1000);
v_lot_name                VARCHAR2(1000);
v_control_lot_name        VARCHAR2(1000);
aux_vat_tax_id             NUMBER;
aux_tax_rate               NUMBER;
v_tax_id                   NUMBER;

CURSOR c_apl_trx IS
/*    SELECT customer_trx_id
        ,exchange_gain_loss
        ,trx_number
        ,receipt_number
  FROM   XX_AR_TRANS_TO_APPLY_V
    WHERE  batch_id       = p_batch_id and
           currency_code != receipt_currency_code  and
           exchange_gain_loss !=0;*/
    SELECT v.customer_trx_id
        ,v.exchange_gain_loss
        ,v.trx_number
        ,v.receipt_number
            ,b.name
  FROM   XX_AR_TRANS_TO_APPLY_V V,
         AR_BATCHES_V B
    WHERE  v.batch_id       = p_batch_id and
           v.currency_code != v.receipt_currency_code  and
           v.exchange_gain_loss !=0 and
             v.batch_id = b.batch_id;


CURSOR c_aux_comp_mas_imp IS
  SELECT   customer_trx_id
          ,exchange_gain_loss
          ,trx_number
          ,receipt_number
          ,lot_name
          ,vat_tax_id
          ,tax_rate
  FROM    bolinf.xx_aux_como_mas_imp
  ORDER BY tax_rate;
  --ORDER BY vat_tax_id,tax_rate;

BEGIN
    xx_debug_pk.debug ('Generar_Lineas (++)  ');
    v_ok := true;

    v_master_org_id := oe_sys_parameters.value('MASTER_ORGANIZATION_ID');
    xx_debug_pk.debug ('v_master_org:' || v_master_org_id) ;

  v_exchange_gain_loss := 0;
  v_trx_number         := null;
  v_control_trx_number := null;
  --v_act_trx_number     := null;
  --v_receipt_number     := null;
  v_lot_name           := null;
  v_first              := true;

  -- armo una tabla con cada comprobante que tiene diferencia de cambio y el iva que lo grava (se asume una unica alicuota de iva por comprobante)
  FOR r_apl_trx IN c_apl_trx LOOP
      BEGIN
/*
-- leo 10/07/2012  Cambio la query agregando la tabla jl_zz_ar_tx_categry_v para no levantar las percepciones como si fueran IVA
        select
                l.vat_tax_id
               ,l.tax_rate
        into  aux_vat_tax_id
             ,aux_tax_rate
        from ra_customer_trx_lines l
              ,ar_vat_tax t
        where customer_trx_id = r_apl_trx.customer_trx_id
                and line_type='TAX'
                and l.vat_tax_id = t.vat_tax_id
                and t.tax_type='VAT'
                and rownum<=1;
*/
        select
                l.vat_tax_id,
                      l.tax_rate
        into  aux_vat_tax_id
             ,aux_tax_rate
        from ra_customer_trx_lines l
              ,ar_vat_tax t
                  ,jl_zz_ar_tx_categry_v cat
        where customer_trx_id = r_apl_trx.customer_trx_id
                and line_type='TAX'
                and l.vat_tax_id = t.vat_tax_id
              and nvl(l.extended_amount,0)<>0
                and t.tax_type='VAT'
                      and nvl(t.global_attribute1,-1)=cat.tax_category_id
                and cat.tax_category='VAT'
                and rownum<=1;
      EXCEPTION
        WHEN OTHERS THEN BEGIN
          aux_vat_tax_id := -1;
          aux_tax_rate   := 0;
        END;
      END;

      INSERT INTO bolinf.xx_aux_como_mas_imp
          (customer_trx_id
          ,exchange_gain_loss
          ,trx_number
          ,receipt_number
          ,lot_name
          ,vat_tax_id
          ,tax_rate)
      VALUES
          (r_apl_trx.customer_trx_id
          ,r_apl_trx.exchange_gain_loss
          ,r_apl_trx.trx_number
          ,r_apl_trx.receipt_number
          ,r_apl_trx.name
          ,aux_vat_tax_id
          ,aux_tax_rate);
  END LOOP;


  -- recorro el cursor, sumarizo los comprobantes con misma alicuota iva y genero una linea LINE y una TAX por cada grupo
  v_first := TRUE;
  FOR r_aux_comp_mas_imp IN c_aux_comp_mas_imp LOOP
      IF v_first THEN
        v_first                 := FALSE;
        v_trx_number            := r_aux_comp_mas_imp.trx_number;
        v_control_trx_number    := r_aux_comp_mas_imp.trx_number;
        v_exchange_gain_loss    := r_aux_comp_mas_imp.exchange_gain_loss;
        v_vat_tax_id            := r_aux_comp_mas_imp.vat_tax_id;
        v_tax_rate              := r_aux_comp_mas_imp.tax_rate;

        v_lot_name              := r_aux_comp_mas_imp.lot_name;
        v_control_lot_name      := r_aux_comp_mas_imp.lot_name;

      ELSE
        -- mismo iva ==> acumulo importe, sino inserto la linea generada y me preparo para procesar la proxima alicuota.
        --IF v_vat_tax_id = r_aux_comp_mas_imp.vat_tax_id then
        IF v_tax_rate = r_aux_comp_mas_imp.tax_rate then
            v_exchange_gain_loss := v_exchange_gain_loss + r_aux_comp_mas_imp.exchange_gain_loss;
            IF v_control_trx_number <> r_aux_comp_mas_imp.trx_number THEN
                v_trx_number         := v_trx_number    ||', '||r_aux_comp_mas_imp.trx_number;
                v_control_trx_number := r_aux_comp_mas_imp.trx_number;
            END IF;
            IF v_control_lot_name<>r_aux_comp_mas_imp.lot_name THEN
                v_lot_name        := v_lot_name||', '||r_aux_comp_mas_imp.lot_name;
                v_control_lot_name:= r_aux_comp_mas_imp.lot_name;
            END IF;

        ELSE

            -- si la linea original tiene impuesto==> inserto una linea tipo LINE y una tipo TAX, de lo contrario solo inserto una linea tipo LINE.
            IF v_vat_tax_id=(-1) THEN
                    v_monto       := v_exchange_gain_loss;
                v_montot_tax  := 0;
            ELSE
                    v_monto       := ROUND(v_exchange_gain_loss*100/(v_tax_rate+100),2);
                v_montot_tax  := ROUND(v_exchange_gain_loss*v_tax_rate/(v_tax_rate+100),2);
            END IF;

                  IF NOT (Get_Memo_DifC (v_memo_line_id , p_errmsg)) then
                      xx_msg_pk.error (p_errmsg);
                      return false;
                  END IF;
                  v_warehouse_id        := v_master_org_id;
            p_trx_line            := p_trx_line + 1;
                  v_line_number         := p_trx_line;
            v_link_to_line_number := p_trx_line;
                  v_description         := 'Recibo: ' ||v_lot_name|| '- Comprobantes: ' || v_trx_number;
            v_cantidad            := 1;

                Insert into  XX_AR_CUST_TRX_LINES_ALL
                (
                  org_name,
                  trx_sequence,
                  line_sequence,
                  link_line_sequence,
                  quantity,
                  unit_selling_price,
                  extended_amount,
                  line_type,
                  description,
                  memo_line_id,
                  warehouse_id,
                  vat_tax_id,
                  tax_rate,
              last_update_date,
                  last_updated_by,
                  creation_date,
                  created_by
                )
                Values
                (
                  p_org_name,
                  p_trx_sequence,
                  p_trx_line,
                  v_link_to_line_number,
                  v_cantidad,
                  v_monto,
                  v_monto,
                  'LINE',
                SubStr(v_description,1,100),
                  v_memo_line_id,
                  v_warehouse_id,
                  NULL, --v_vat_tax_id,
                  NULL, --v_tax_rate,
                  v_date,
                  v_user_id,
                  v_date,
                  v_user_id
                );

            -- si la linea original tiene impuesto==> inserto una linea tipo TAX.
            IF v_vat_tax_id<>(-1) THEN
                v_memo_line_id := null;
                    p_trx_line     := p_trx_line + 1;

                    Insert into  XX_AR_CUST_TRX_LINES_ALL
                    (
                       org_name,
                      trx_sequence,
                      line_sequence,
                      link_line_sequence,
                      quantity,
                      unit_selling_price,
                      extended_amount,
                      line_type,
                      description,
                      memo_line_id,
                      warehouse_id,
                      vat_tax_id,
                      tax_rate,
                      last_update_date,
                      last_updated_by,
                      creation_date,
                      created_by
                    )
                    Values
                    (
                      p_org_name,
                      p_trx_sequence,
                      p_trx_line,
                  v_link_to_line_number,
                      v_nulo,
                      v_nulo,
                      v_montot_tax,
                      'TAX',
                      SubStr(v_description,1,100),
                      v_memo_line_id,
                      v_warehouse_id,
                      v_vat_tax_id,
                      v_tax_rate,
                      v_date,
                      v_user_id,
                      v_date,
                      v_user_id
                    );
            END IF;  -- si la linea original tiene impuesto==> inserto una linea tipo TAX.

            --reinicializo variables para procesar la proxima alicuota
            v_trx_number            := r_aux_comp_mas_imp.trx_number;
            v_exchange_gain_loss    := r_aux_comp_mas_imp.exchange_gain_loss;
            v_vat_tax_id            := r_aux_comp_mas_imp.vat_tax_id;
            v_tax_rate              := r_aux_comp_mas_imp.tax_rate;
            v_lot_name              := r_aux_comp_mas_imp.lot_name;
            v_control_lot_name      := r_aux_comp_mas_imp.lot_name;
            v_control_trx_number    := r_aux_comp_mas_imp.trx_number;


        END IF;  -- mismo iva ==> acumulo importe, sino inserto la linea generada y me preparo para procesar la proxima alicuota.

      END IF; -- IF v_first THEN

  END LOOP; -- FOR r_aux_comp_mas_imp IN c_aux_comp_mas_imp LOOP

            -- insertar el ultimo registro procesado (linea mas impuesto)
            -- si la linea original tiene impuesto==> inserto una linea tipo LINE y una tipo TAX, de lo contrario solo inserto una linea tipo LINE.
            IF v_vat_tax_id=(-1) THEN
                    v_monto       := v_exchange_gain_loss;
                v_montot_tax  := 0;
            ELSE
                    v_monto       := ROUND(v_exchange_gain_loss*100/(v_tax_rate+100),2);
                v_montot_tax  := ROUND(v_exchange_gain_loss*v_tax_rate/(v_tax_rate+100),2);
            END IF;

                  IF NOT (Get_Memo_DifC (v_memo_line_id , p_errmsg)) then
                      xx_msg_pk.error (p_errmsg);
                      return false;
                  END IF;
                  v_warehouse_id        := v_master_org_id;
            p_trx_line            := p_trx_line + 1;
                  v_line_number         := p_trx_line;
            v_link_to_line_number := p_trx_line;
                  v_description         := 'Recibo: ' ||v_lot_name|| '- Comprobantes: ' || v_trx_number;
            v_cantidad            := 1;

                Insert into  XX_AR_CUST_TRX_LINES_ALL
                (
                  org_name,
                  trx_sequence,
                  line_sequence,
                  link_line_sequence,
                  quantity,
                  unit_selling_price,
                  extended_amount,
                  line_type,
                  description,
                  memo_line_id,
                  warehouse_id,
                  vat_tax_id,
                  tax_rate,
              last_update_date,
                  last_updated_by,
                  creation_date,
                  created_by
                )
                Values
                (
                  p_org_name,
                  p_trx_sequence,
                  p_trx_line,
                  v_link_to_line_number,
                  v_cantidad,
                  v_monto,
                  v_monto,
                  'LINE',
                SubStr(v_description,1,100),
                  v_memo_line_id,
                  v_warehouse_id,
                  NULL, --v_vat_tax_id,
                  NULL, --v_tax_rate,
                  v_date,
                  v_user_id,
                  v_date,
                  v_user_id
                );

            -- si la linea original tiene impuesto==> inserto una linea tipo TAX.
            IF v_vat_tax_id<>(-1) THEN
                v_memo_line_id := null;
                v_description  := null;
                    p_trx_line     := p_trx_line + 1;

                    Insert into  XX_AR_CUST_TRX_LINES_ALL
                    (
                       org_name,
                      trx_sequence,
                      line_sequence,
                      link_line_sequence,
                      quantity,
                      unit_selling_price,
                      extended_amount,
                      line_type,
                      description,
                      memo_line_id,
                      warehouse_id,
                      vat_tax_id,
                      tax_rate,
                      last_update_date,
                      last_updated_by,
                      creation_date,
                      created_by
                    )
                    Values
                    (
                      p_org_name,
                      p_trx_sequence,
                      p_trx_line,
                  v_link_to_line_number,
                      v_nulo,
                      v_nulo,
                      v_montot_tax,
                      'TAX',
                      SubStr(v_description,1,100),
                      v_memo_line_id,
                      v_warehouse_id,
                      v_vat_tax_id,
                      v_tax_rate,
                      v_date,
                      v_user_id,
                      v_date,
                      v_user_id
                    );
            END IF;  -- si la linea original tiene impuesto==> inserto una linea tipo TAX.

    xx_debug_pk.debug ('Generar_Line (-)  ');
  return v_ok;

END;




FUNCTION Generar_Lineas (p_org_name        in     varchar2,
            p_trx_sequence        in    varchar2,
            p_trx_line        in    out number,
            p_inv_customer_trx_id     in     number,
            p_monto_dif_cambio     in     number,
            p_trx_number        in    varchar2,
            p_Receipt_number    in    varchar2,
            p_errmsg        out    varchar2)
            return boolean
IS
v_ok    boolean;
v_user_id     number default fnd_global.user_id;
v_date         date default trunc(sysdate);

v_total_cbte    number;
v_vat_tax_id    number;
v_tax_rate    number;
v_memo_line_id    number;

v_monto        number;
v_master_org_id    number;

v_cantidad    number;
v_unit_price    number;
v_warehouse_id  number;
--v_description    ra_customer_trx_lines.description%type;
v_description    VARCHAR2(5000); -- 01/06/2011
v_line_number    number;
v_link_to_line_number    number;

-----------------------------------------------------------
cursor c_lines is
select vat_tax_id, tax_rate, line_type, sum (extended_amount) total_linea
        from ra_customer_trx_lines
        where customer_trx_id = p_inv_customer_trx_id
        group by tax_rate, vat_tax_id , line_type
        order by line_type;
------------------------------------------------------------

v_rate        number;

BEGIN

    xx_debug_pk.debug ('Generar_Lineas (+++)  ');
    v_ok := true;

    v_master_org_id := oe_sys_parameters.value('MASTER_ORGANIZATION_ID');
    xx_debug_pk.debug ('v_master_org:' || v_master_org_id) ;
    xx_debug_pk.debug ('monto total dif.cambio:' || p_monto_dif_cambio) ;

    -- sumo el total de la factura que aplica.
    select sum (extended_amount)
    into v_total_cbte
    from ra_customer_trx_lines
    where customer_trx_id = p_inv_customer_trx_id;

    select exchange_rate
    INTO v_rate
    from ra_customer_trx
    where customer_trx_id = p_inv_customer_trx_id;

    For r_line in c_lines Loop -- {

        p_trx_line     := p_trx_line + 1;
        v_memo_line_id := null;
        v_description  := null;
        v_cantidad     := 1;

        xx_debug_pk.debug ('Monto Linea Fact:' || r_line.total_linea);
        v_monto      := round ( (r_line.total_linea * p_monto_dif_cambio)/v_total_cbte, 2);
        v_unit_price := v_monto;

        xx_debug_pk.debug ('Monto a generar:' || v_monto);

        if (r_line.line_type = 'LINE') then
            if not (Get_Memo_DifC (v_memo_line_id , p_errmsg)) then
                xx_msg_pk.error (p_errmsg);
                return false;
            end if;
            v_warehouse_id := v_master_org_id;
            v_line_number :=  p_trx_line;
            v_vat_tax_id  := null;
            v_tax_rate := null;
            v_description := 'Recibo:' || p_receipt_number; -- || '- Fact:' || p_trx_number || ' Tasa:' || v_rate;
        else
            v_link_to_line_number := v_line_number;
            v_cantidad := null;
            v_unit_price := null;
            v_vat_tax_id := r_line.vat_tax_id;
            v_tax_rate   := r_line.tax_rate;
        end if ;

        Insert into  XX_AR_CUST_TRX_LINES_ALL
        (
        org_name,
        trx_sequence,
        line_sequence,
        link_line_sequence,
        quantity,
        unit_selling_price,
        extended_amount,
        line_type,
        description,
        memo_line_id,
        warehouse_id,
        vat_tax_id,
        tax_rate,
        last_update_date,
        last_updated_by,
        creation_date,
        created_by
        )
        Values
        (
        p_org_name,
        p_trx_sequence,
        p_trx_line,
        v_link_to_line_number,
        v_cantidad,
        v_unit_price,
        v_monto,
        r_line.line_type,
        SubStr(v_description,1,100), -- 01/06/2011
        v_memo_line_id,
        v_warehouse_id,
        v_vat_tax_id,
        v_tax_rate,
        v_date,
        v_user_id,
        v_date,
        v_user_id
        );

    End loop; --}


    xx_debug_pk.debug ('Generar_Line (-)  ');
        return v_ok;

        Exception
                when others then
                p_errmsg := ' Error inesperado Genera_Line:' || SQLERRM;
                xx_msg_pk.error (p_errmsg);
                return false;
END;


-----------------------------------------------
FUNCTION Get_Activity_DifC (p_tipo_trx          in      varchar2,
							p_orig              in      varchar2 default 'AR',  --FGM para que diferencie la actividad entre AP y AR
			                p_rec_act_id        out     number,
                            p_errmsg	        out	    varchar2)
                            return boolean
IS
v_trx_type varchar2(10);
v_uso      varchar2(100);

BEGIN

    if (p_tipo_trx = 'ND' )then
        v_trx_type := 'DM';
    else
        v_trx_type := 'CM';
    end if ;

	--FGM para que diferencie la actividad entre AP y AR
	--------------------------------------------------------------
	if p_orig = 'AP' then
	  v_uso := 'DIFCAMPRO';
	else
	  v_uso := 'DIFCAM';
	end if;
	--------------------------------------------------------------

    select receivables_trx_id
    into p_rec_act_id
    from ar_Receivables_trx a, ar_Receivables_trx_all_dfv b
    where a.rowid =  b.rowid
    and type = 'ADJUST'
     and nvl (inactive_date,sysdate) >= sysdate
    and xx_ar_uso = v_uso   --FGM para que diferencie la actividad entre AP y AR
	and xx_ar_tipo_trx = v_trx_type;

    return true;

    Exception
        when others then
            p_errmsg := 'No se encuentra actividad de Ajuste para Dif. de Cambio. ' ||
            ' para el uso:' || p_tipo_trx || SQLERRM;
            return false;

END;
----------------------------------------------------------------
FUNCTION Get_Cust_Trx_Type_DifC (p_type in varchar2,
        p_cust_trx_type_id out number,
        p_name        out    varchar2,
        p_tax_calc    out    varchar2,
        p_errmsg    out    varchar2)
        return boolean
IS
v_type    VARCHAR2(10);
BEGIN
    if (p_type = 'ND') then
        v_type := 'DM' ;
    end if;
    if (p_type = 'NC') then
        v_type := 'CM' ;
    end if;

    select name, cust_trx_type_id ,tax_calculation_flag
    into p_name, p_cust_trx_type_id, p_tax_calc
    from ra_cust_trx_types a, ra_cust_trx_types_all_dfv b
    where type = v_type and
    nvl (a.end_date,sysdate) >= sysdate and
    a.rowid = b.rowid and
    xx_ar_uso = 'DIFCAM';

    return true;

    Exception
        when no_data_found then
        p_errmsg:= 'No se encuentra un tipo de transaccion para diferencia de cambio con el uso:' || p_type;
        return false;

        when too_many_rows then
        p_errmsg:= 'Multiples registros para el tipo de transaccion para diferencia de cambio con el uso:' || p_type;
        return false;
END;


-------------------------------------------------------------------------------------------------------
FUNCTION Get_Memo_DifC (p_memo_line_id    out    number,
            p_errmsg    out    varchar2)
            return boolean
IS
BEGIN

    select memo_line_id
    into p_memo_line_id
    from ar_memo_lines_b a, AR_MEMO_LINES_ALL_B_DFV b
    where a.rowid = b.rowid  and
    nvl (end_date,sysdate) >= sysdate and
    xx_Ar_uso = 'DIFCAM';

    return true;

      Exception
                when no_data_found then
                p_errmsg:= 'No se encuentra un Memo para diferencia de cambio ';
                return false;

                when too_many_rows then
                p_errmsg:= 'Multiples registros para el memo de dif.de cambio';
                return false;

END;

FUNCTION Aplica_Recibo (
                          p_cash_receipt_id             in     number
                        , p_applied_payment_schedule_id in     number
                        , p_amount_applied              in     number
                        , p_amount_applied_from         in     number
                      /*, p_trans_to_receipt_rate       in     number*/
                        , x_return_status                  out varchar2
                        , x_msg_count                      out number
                        , x_msg_data                       out varchar2
                        ) return boolean
IS

  l_error_out             VARCHAR2(150);
  x_errmsg                VARCHAR2(500);
  l_return_status         VARCHAR2(100);
  l_msg_count             NUMBER;
  l_times                 NUMBER;
  l_msg_data              VARCHAR2(1000);
  l_msg_data_cur          VARCHAR2(3000);
  l_cash_receipt_id       NUMBER;
  l_payment_schedule_id   NUMBER;
  l_amount_applied        NUMBER;
  l_amount_applied_from   NUMBER;
  l_trans_to_receipt_rate NUMBER;

BEGIN

   l_cash_receipt_id       := p_cash_receipt_id ;
   l_payment_schedule_id   := p_applied_payment_schedule_id ;
   l_amount_applied        := p_amount_applied ;
   l_amount_applied_from   := p_amount_applied_from ;
   --l_trans_to_receipt_rate := p_trans_to_receipt_rate ;

   ar_receipt_api_pub.Apply
                     (
                       p_api_version               => 1.0
                     , p_init_msg_list             => FND_API.G_FALSE
                     , p_commit                    => FND_API.G_FALSE
                     , p_validation_level          => FND_API.G_VALID_LEVEL_FULL
                     , x_return_status             => l_return_status
                     , x_msg_count                 => l_msg_count
                     , x_msg_data                  => l_msg_data
                     , p_cash_receipt_id           => l_cash_receipt_id
                     , p_applied_payment_schedule_id => l_payment_schedule_id
                     , p_amount_applied            => l_amount_applied
                     , p_amount_applied_from       => l_amount_applied_from
                   --, p_trans_to_receipt_rate     => l_trans_to_receipt_rate
                     , p_comments                  => 'Aplicado desde api'
                     );


   x_return_status := l_return_status;
   x_msg_count     := l_msg_count;
   x_msg_data      := l_msg_data;


   /*-------------------------------------------+
        |  Store Debug from the message stack        |
        +-------------------------------------------*/
        if (l_msg_count > 0 and l_return_Status != 'S' ) then

        for i in 1..FND_MSG_PUB.Count_Msg
        loop --{

            xx_debug_pk.debug( 'AplicaRecibo.'
                               ||FND_MSG_PUB.Get(p_encoded=>FND_API.G_FALSE));
            xx_msg_pk.error( 'Aplicacion de Recibo.'
                               ||FND_MSG_PUB.Get(p_encoded=>FND_API.G_FALSE));
        end loop; --}
        end if ;

   IF ( l_return_status != 'S' ) THEN
        RETURN(FALSE);
   ELSE
        RETURN(TRUE);
   END IF;

END Aplica_Recibo;

FUNCTION Desaplica_Recibo (
                            p_cash_receipt_id             in     number
                          , p_applied_payment_schedule_id in     number
                          , x_return_status                  out varchar2
                          , x_msg_count                      out number
                          , x_msg_data                       out varchar2
                          ) return boolean

IS

  l_error_out            VARCHAR2(150);
  x_errmsg               VARCHAR2(500);
  l_return_status        VARCHAR2(100);
  l_msg_count            NUMBER;
  l_times                NUMBER;
  l_msg_data             VARCHAR2(1000);
  l_msg_data_cur         VARCHAR2(3000);
  l_cash_receipt_id      NUMBER;
  l_payment_schedule_id  NUMBER;

BEGIN

   l_cash_receipt_id     := p_cash_receipt_id ;
   l_payment_schedule_id := p_applied_payment_schedule_id ;

   ar_receipt_api_pub.UnApply
                     (
                       p_api_version               => 1.0
                     , p_init_msg_list             => FND_API.G_FALSE
                     , p_commit                    => FND_API.G_FALSE
                     , p_validation_level          => FND_API.G_VALID_LEVEL_FULL
                     , x_return_status             => l_return_status
                     , x_msg_count                 => l_msg_count
                     , x_msg_data                  => l_msg_data
                     , p_cash_receipt_id             => l_cash_receipt_id
                     , p_applied_payment_schedule_id => l_payment_schedule_id
                     );


   x_return_status := l_return_status;
   x_msg_count     := l_msg_count;
   x_msg_data      := l_msg_data;

   IF ( l_return_status != 'S' ) THEN
        RETURN(FALSE);
   ELSE
        RETURN(TRUE);
   END IF;

END Desaplica_Recibo;

Function Update_Batch ( p_batch_id                  in   number,
                        p_customer_trx_id           in   number,
                        p_attribute_customer_trx_id in   varchar2,
                        p_errmsg                    out  varchar2)
        return boolean
IS
v_rowid    rowid;
v_count_upd          NUMBER;
BEGIN


    select rowid
    into v_rowid
    from ar_batches
    where batch_id = p_batch_id;

    if not (xx_util_pk.dff_update_val('AR'
                      ,'AR_BATCHES'
                       ,v_rowid
                       ,'XX_AR_LOTE_RECIBO'
                       , p_attribute_customer_trx_id --,'XX_AR_CUSTOMER_TRX_ID'
                       ,p_customer_trx_id
                       ,'N'
                       ,'Y'
                       ,v_count_upd
                       ,p_errmsg
                       ) ) then

        return false;
    end if;
    return true;

END;


END XX_AR_DIF_CBIO_PK;
/