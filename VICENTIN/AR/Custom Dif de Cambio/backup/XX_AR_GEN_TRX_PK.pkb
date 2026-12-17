CREATE OR REPLACE PACKAGE BODY BOLINF.xx_ar_gen_trx_pk AS

/* $Header: XX_ARGENB_PK.sql 1.1 03/08/27 23:08:54 porting ship $ */

-------------------------------
    -- Excepion a utilizar
    -------------------------------
    fail_api             EXCEPTION;
    PRAGMA exception_init (fail_api,  -20100);
---------------------------

PROCEDURE DEPURAR ( errbuf             out varchar2 ,
                     retcode            out varchar2)
IS
BEGIN

    Delete from XX_AR_CUST_TRX
    where status = 'OK';

    Delete from XX_AR_CUST_TRX_LINES
    where status = 'OK';

END;

-----------------------------------------------------------------------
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
IS
v_trx_generados  xx_trx_gen_tbl_type;
v_total    number;
v_trx_date    date;
v_errmsg    varchar2(2000);
BEGIN
   -- inicializo el entorno
   mo_global.init('AR');
   --




    v_trx_date := to_date(p_trx_date,'RRRR/MM/DD HH24:MI:SS');

    build_trx (p_solo_valida,
        p_depura,
        v_trx_date,
        'CONC_OUT',
        p_trx_sequence,
        p_trx_number,
        p_origen,
        p_batch_source_name,
        p_customer_ref,
        v_trx_generados,
        v_errmsg);

    -- listar los trx generados.

     v_total :=  v_trx_generados.count;
     if (v_trx_generados.count != 0) then
        xx_msg_pk.msg ('  ');
        xx_msg_pk.msg (' ***********************************************************');
        xx_msg_pk.msg (' *              Reporte de Comprobantes Generados          *');
        xx_msg_pk.msg (' ***********************************************************');
        xx_msg_pk.msg (' Total Comprobantes Generados: ' || v_trx_generados.count );
        xx_msg_pk.msg (' ***********************************************************');
        for i in 1.. v_total loop
        xx_msg_pk.msg ('Comprobante:' || v_trx_generados(i).trx_number
            || ' Id:' || v_trx_generados(i).customer_trx_id
            || ' Ref:' || v_trx_generados(i).ct_reference
            || ' Fecha:' || v_trx_generados(i).trx_date);
        end loop;
    end if;


END;

-------------------------------------------------
--
-- Build_Trx
-- Funcion que recorre una tabla y en base a ella, genera transacciones de
-- facturas en AR. Genera FC, NC y ND. En el caso que se las NC aplique a
-- facturas, las aplica.
-- Las tablas en las cuales se basa para generar las transacciones son
-- XX_AR_CUST_TRX_ALL (Cabeceras) y XX_AR_CUST_tRX_LINES_ALL (lines)
-- PARAMETROS:
-- p_solo_valida    si esta en Y, valida los datos de la tabla y no genera
--            caso contrario genera las transacciones
-- p_depura        si esta en Y, por cada transaccion que genera depura
--            las tablas
--            intermedias.
-- p_salida_errores:    tipo de salida para los errores.
-- p_trx_sequence  :    no obligatorio. actua de filtro si se pasa valor
-- p_trx_number    :    no obligatorio. actua de filtro si se pasa valor
-- p_origen        :    no obligatorio. actua de filtro si se pasa valor
-- p_batch_source_name:    no obligatorio. actua de filtro si se pasa valor
-- p_customer_ref  :    no obligatorio. actua de filtro si se pasa valor
-- p_trx_generados :    Tabla que muestra TODOS los trx que fueron generados OK
-------------------------------------------------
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
                     p_genera_dist      in      varchar2 default null)
IS

v_lines_tbl                 ar_invoice_api_pub.trx_line_tbl_type;
v_line_tax            number;
v_dist_tbl                   ar_invoice_api_pub.Trx_Dist_Tbl_Type;
v_auto_trx_numb_flag        varchar2(10);
v_last                number;
p_customer_trx_id           number;
v_header_rec                ar_invoice_api_pub.Trx_Header_Tbl_Type;
v_batch_rec                 ar_invoice_api_pub.batch_source_rec_type;
v_line_number               RA_CUSTOMER_TRX_LINES_ALL.LINE_NUMBER%type;
v_dist_number             number;
v_trx_number            ra_customer_trx_all.trx_number%type;
v_salescredit_lines_tbl     ar_invoice_api_pub.Trx_Salescredits_Tbl_Type;
v_ret                boolean;
l_item_desc   VARCHAR2(240); --FGM

--------------------------------------------------------------------
-- Cursor que recorre las cabeceras que ya fueron mapeadas sin errores.
-- si una cabecera quedo con una linea con error, ya queda con errores
-- la cabecera y esta no es procesada hasta tanto se corrija el error.
--------------------------------------------------------------------

Cursor c_cab_map
is
Select  *  from xx_ar_cust_Trx
Where status = 'MAP'  and
    ((p_trx_sequence is null or trx_sequence = p_trx_sequence) and
     (p_origen is null or origen = p_origen ) and
     (p_trx_date is null or trx_date = p_trx_Date ) and
     (p_trx_number is null or trx_number = p_trx_number ) and
     (p_batch_source_name is null or batch_source_name =
            p_batch_source_name ) and
     (p_customer_ref is null or bill_to_customer_ref = p_customer_ref ))
--  XX Modificacion MGonzalez 12-sep-2006
 Order By trx_type ;
--  XX Fin Modificacion MGonzalez 12-sep-2006

-------------------------------------------------------------------
-- Cursor que recorre las lineas mapeadas de una cabecera en particular.
-------------------------------------------------------------------
Cursor c_line_map(p_trx_sequence    in varchar2)
is
Select  rowid row_id, a.*  from xx_ar_cust_Trx_lines a
Where   status = 'MAP'  and
    trx_sequence = p_trx_sequence and
    (line_type = 'LINE')
Order by trx_sequence, line_sequence;

-------------------------------------------------------------------
Cursor c_tax_map(p_trx_sequence        in number,
         p_line_sequence    in number)
is
Select rowid row_id,a.*  from xx_ar_cust_Trx_lines  a
Where status = 'MAP'
    and trx_sequence = p_trx_sequence
    and link_line_sequence = p_line_sequence
    and line_type = 'TAX'
Order by trx_sequence, line_sequence ;
-------------------------------------------------------------------

BEGIN

   IF 1=0 THEN
     BEGIN
       xx_debug_pk.force_on
                  (p_output          => 'CONC_OUT'
                  ,p_level           => 1
                  ,p_directory       => NULL
                  ,p_file            => NULL
                  ,p_other_statement => NULL
                  ,p_message_length  => 4000
                  );
     EXCEPTION
       WHEN others THEN
        RAISE_APPLICATION_ERROR(-20000
                                ,'Error al llamar al procedimiento ' ||
                                 'XX_DEBUG_PK.FORCE_ON. '            ||
                                 SQLERRM
                                );
     END;
   END IF;




    -- seteo de la salida de errores.
    xx_msg_pk.set_output_mode (p_salida_errores);

    xx_debug_pk.debug ('BUILD_TRX (++)',1);

    xx_debug_pk.debug ('BUILD_TRX Parametros: p_solo_valida: '||p_solo_valida||'  p_depura: '||p_depura||'  p_trx_date: '||p_trx_date||'  p_trx_sequence: '||p_trx_sequence||'  p_trx_number: '||p_trx_number||'  p_origen: '||p_origen||'  p_batch_source_name: '||p_batch_source_name||'  p_customer_ref: '||p_customer_ref,1);

    p_trx_generados.delete;

    -- validar y mapear todo junto
    -- independientemente que dio error o no
    -- sigue intentando generar la transaccion.
    Validate_Trx  (p_trx_date, p_trx_sequence, p_trx_number, p_origen, p_customer_ref, p_batch_source_name, p_errmsg);

    -- si valida y no genera nada, se va
    if (p_solo_valida = 'Y') then
        return;
    end if ;

    ---  Completo los datos de la cabecera de las facturas.
    For r_cab in c_cab_map   loop  -- {

        -- por cada transaccion hace un savepoint.
        SavePoint Trx;

        BEGIN -- { begin de atrapar exceptions.

        xx_debug_pk.debug (' r_cab.staus: ' || r_cab.status);
        xx_debug_pk.debug (' r_cab.org_name: ' || r_cab.org_name);

        -- coloco el tipo de trx como que es inv. cuando es nc.
        --## bug que no acepta nc la api.##
    --# R12 COMENTADO CGRANGEAT - API soporta tipos no INV
    --    update_trx_type (r_Cab.trx_type, r_cab.cust_trx_type_id,'INV');

                --  XX Modificacion MGonzalez 12-sep-2006
                --  Valido que si es una NC exista la factura a la cual se aplica
                if (r_cab.appl_trx_sequence is not null) then
                  if not (xx_ar_nc_pk.cm_validation (p_inv_trx_sequence   => r_cab.appl_trx_sequence,
                                                     p_errmsg             => p_errmsg)) then
                    xx_msg_pk.error(p_errmsg);
                    raise fail_Api;
                  end if;
                end if;


                --  XX Fin Modificacion MGonzalez 12-sep-2006

        if not (xx_ar_r_trx_pub_pk.create_Header (
            v_header_rec,
            v_batch_rec ,
            r_cab.trx_date, r_cab.trx_date, -- trx y gl date
            r_cab.batch_source_id,
            r_cab.trx_sequence    ,
            r_cab.trx_number    ,
             r_cab.term_id        ,
            r_cab.primary_salesrep_id,
            r_cab.cust_trx_type_id    ,
            r_cab.bill_to_customer_id,
            r_cab.ship_to_customer_id,
            r_cab.bill_to_site_use_id,
            r_cab.ship_to_site_use_id,
            r_cab.bill_to_address_id,
            r_cab.ship_to_address_id,
            r_cab.currency_code    ,
            r_cab.exchange_rate_type,
            r_cab.exchange_rate,
            r_cab.exchange_date,
            r_Cab.attribute_category    ,
            r_Cab.attribute1        ,
            r_Cab.attribute2        ,
            r_Cab.attribute3        ,
            r_Cab.attribute4        ,
            r_Cab.attribute5        ,
            r_Cab.attribute6        ,
            r_Cab.attribute7        ,
            r_Cab.attribute8        ,
            r_Cab.attribute9        ,
            r_Cab.attribute10        ,
            r_cab.attribute11        ,
            r_cab.attribute12        ,
            r_cab.attribute13        ,
            r_cab.attribute14        ,
            r_cab.attribute15        ,
            p_errmsg)) then
            xx_msg_pk.error ('Error generando la cabecera: ' ||
                '.Secuencia:' || r_cab.trx_sequence ||
                '.Numero:' || r_cab.trx_sequence
            );
            raise fail_api;
        end if ;

xx_debug_pk.debug ('XX_AR_GEN_TRX_PK Posterior a xx_ar_r_trx_pub_pk.create_Header',1);


        -- procesamiento de las lineas.
        v_lines_tbl.delete;

        For r_line in c_line_map  (r_cab.trx_sequence) loop -- {

      -- --------------------------------------------------------------------------------------------
      -- FGM Cuando tenga inventory_item_id que busque la descripcion del articulo en la aplicacion
      -- --------------------------------------------------------------------------------------------
      IF r_line.inventory_item_id IS NOT NULL THEN
        BEGIN
          SELECT description
          INTO l_item_desc
          FROM mtl_system_items
          WHERE inventory_item_id = r_line.inventory_item_id
          AND ROWNUM < 2
          ;
        EXCEPTION
          WHEN NO_DATA_FOUND THEN
            l_item_desc := r_line.description;
          WHEN OTHERS THEN
            l_item_desc := r_line.description;
        END;
      ELSE
        l_item_desc := r_line.description;
      END IF;

xx_debug_pk.debug ('XX_AR_GEN_TRX_PK Previo a XX_AR_R_TRX_PUB_PK.createLine',1);

      if not ( XX_AR_R_TRX_PUB_PK.createLine (
        v_lines_tbl,
        r_cab.trx_sequence,
        r_line.line_sequence,
              r_line.line_type,
        null,
        null,
              r_line.uom_code,
              r_line.quantity,
              r_line.unit_selling_price, --p_amount,
        r_line.extended_amount,  -- si viene con valor lo respeto.
            l_item_desc,   -- FGM r_line.description,    --description
        r_line.inventory_item_id,
        r_line.warehouse_id,
        r_line.memo_line_id,
              r_line.vat_tax_id,  -- v_vat_tax_id,
        r_line.tax_rate,  -- v_vat_tax_rate
              r_line.global_attribute_category,
        r_line.global_attribute1,
        r_line.global_attribute2,
        r_line.global_attribute3,
        r_line.global_attribute4,
        r_line.global_attribute5,
        r_line.global_attribute6,
        r_line.global_attribute7,
        r_line.global_attribute8,
        r_line.global_attribute9,
        r_line.global_attribute10,
        r_line.global_attribute11,
        r_line.global_attribute12,
        r_line.global_attribute13,
        r_line.global_attribute14,
        r_line.global_attribute15,
        r_line.global_attribute16,
        r_line.global_attribute17,
        r_line.global_attribute18,
        r_line.global_attribute19,
        r_line.global_attribute20,
        r_line.attribute_category,  -- attribute category
        r_line.attribute1,
        r_line.attribute2,
        r_line.attribute3,
        r_line.attribute4,
        r_line.attribute5,
        r_line.attribute6,
        r_line.attribute7,
        r_line.attribute8,
        r_line.attribute9,
        r_line.attribute10,
        r_line.attribute11,
        r_line.attribute12,
        r_line.attribute13,
        r_line.attribute14,
        r_line.attribute15,
                          v_line_number,
                          p_errmsg) ) then --{
        xx_msg_pk.error ('Error generando la linea: ' ||
          '.Secuencia:' || r_cab.trx_sequence ||
          '.Numero:' || r_cab.trx_sequence ||
          '.Linea:' || r_line.line_sequence
        );

        raise fail_api;
      end if; --}

xx_debug_pk.debug ('XX_AR_GEN_TRX_PK Posterior a XX_AR_R_TRX_PUB_PK.createLine',1);


      v_line_tax := 0;
      for r_tax in c_tax_map
        (r_cab.trx_sequence,r_line.line_sequence) loop -- {

          xx_debug_pk.debug('Dump de lineas de TAX +', 20);
          xx_debug_pk.debug('NroLinea:' || r_line.line_sequence);

xx_debug_pk.debug ('XX_AR_GEN_TRX_PK Previo a XX_AR_R_TRX_PUB_PK.createLine LINEAS TAX',1);


          if not ( XX_AR_R_TRX_PUB_PK.createLine(v_lines_tbl,
                              r_tax.trx_sequence,
                              r_tax.line_sequence,
                              r_tax.line_type,
            null,  -- prev.cust_trx_line.
            r_line.line_sequence, -- previous de tipo tax..
            null, -- uom code
            null, -- quantity,
            null, -- total
            r_tax.extended_amount, -- total
                r_tax.description,    --description
            null, null ,null, -- memo y articulo
                  r_tax.vat_tax_id,
            r_tax.tax_rate,
            null,
            r_tax.global_attribute1,
            r_tax.global_attribute2,
            r_tax.global_attribute3,
            r_tax.global_attribute4,
            r_tax.global_attribute5,
            r_tax.global_attribute6,
            r_tax.global_attribute7,
            r_tax.global_attribute8,
            r_tax.global_attribute9,
            r_tax.global_attribute10,
            r_tax.global_attribute11,
            r_tax.global_attribute12,
            r_tax.global_attribute13,
            r_tax.global_attribute14,
            r_tax.global_attribute15,
            r_tax.global_attribute16,
            r_tax.global_attribute17,
            r_tax.global_attribute18,
            r_tax.global_attribute19,
            r_tax.global_attribute20,
            r_tax.attribute_category,  -- attribute category
            r_tax.attribute1,
            r_tax.attribute2,
            r_tax.attribute3,
            r_tax.attribute4,
            r_tax.attribute5,
            r_tax.attribute6,
            r_tax.attribute7,
            r_tax.attribute8,
            r_tax.attribute9,
            r_tax.attribute10,
            r_tax.attribute11,
            r_tax.attribute12,
            r_tax.attribute13,
            r_tax.attribute14,
            r_tax.attribute15,
                              v_line_tax,
                              p_errmsg) ) then --{
            xx_msg_pk.error ('Error generando la linea de tax: ' ||
              '.Secuencia:' || r_cab.trx_sequence ||
              '.Numero:' || r_cab.trx_sequence ||
              '.Linea:' || r_line.line_sequence
            );

            raise fail_api;
              end if; --}

xx_debug_pk.debug ('XX_AR_GEN_TRX_PK Posterior a XX_AR_R_TRX_PUB_PK.createLine LINEAS TAX',1);


        end loop;  --} lineas de tax
        end loop;  --} lineas de tipo line.
-----------------------------------------------------------------------------------------------------
--Cambio de cgrangeat
    IF NVL(p_genera_dist, 'N') = 'Y' THEN
        -- procesamiento de las distribuciones.

        v_dist_tbl.delete;

        For r_line in c_line_map  (r_cab.trx_sequence) loop -- {

xx_debug_pk.debug ('XX_AR_GEN_TRX_PK Previo a XX_AR_R_TRX_PUB_PK.createDist',1);
            if not ( XX_AR_R_TRX_PUB_PK.createDist (
                                v_dist_tbl,
                                r_line.line_sequence,
                                r_cab.trx_sequence,
                                r_line.line_sequence,
                                'REV',
                                r_line.extended_amount,
                                r_line.extended_amount,
                                NULL,
                                r_line.dist_ccid,
                                NULL,
                                NULL,
                                NULL,
                                NULL,
                                NULL,
                                NULL,
                                NULL,
                                NULL,
                                NULL,
                                NULL,
                                NULL,
                                NULL,
                                NULL,
                                NULL,
                                NULL,
                                NULL,
                                NULL,
                                NULL,
                                NULL,
                                NULL,
                                NULL,
                                NULL,
                                NULL,
                                NULL,
                                NULL,
                                NULL,
                                NULL,
                                NULL,
                                NULL,
                                NULL,
                                NULL,
                                NULL,
                                NULL,
                                NULL,
                                NULL,
                                NULL,
                                NULL,
                                v_dist_number,
                                p_errmsg) ) then --{

                    xx_msg_pk.error ('Error generando la distribucion: ' ||
                      '.Secuencia:' || r_cab.trx_sequence ||
                      '.Numero:' || r_cab.trx_sequence ||
                      '.Linea:' || r_line.line_sequence
                    );

                       raise fail_api;
xx_debug_pk.debug ('XX_AR_GEN_TRX_PK Posterior a XX_AR_R_TRX_PUB_PK.createDist',1);
                  end if; --}

        end loop;  --} lineas de tipo distribucion.
    END IF;
-------------------------------------------------------------------------------------------------------------
        -- funcion que se fija si es numeracion manual o no .
        if not (xx_ar_gral_pk.get_auto_trx_numb_flag
            (r_cab.batch_source_id, v_auto_trx_numb_flag,
            p_errmsg))then
            xx_msg_pk.error(p_errmsg);

            raise fail_api;
        end if ;

        xx_debug_pk.debug ('v_auto_trx_numb_flag:' ||
            v_auto_trx_numb_flag);

xx_debug_pk.debug ('XX_AR_GEN_TRX_PK Previo a XX_AR_R_TRX_PUB_PK.generateTrx',1);
        -- Creacion de la transaccion en AR...
        if not (XX_AR_R_TRX_PUB_PK.generateTrx (
                v_batch_rec,
                v_header_rec,
                v_lines_tbl,
                v_dist_tbl,
                v_salescredit_lines_tbl,
                'Y', -- complete_flag
                                v_auto_trx_numb_flag, --create trx_nuber
                p_customer_trx_id,
                v_trx_number,
                p_errmsg
                ) ) then --{

            -- actualizacion de cabecera
            Update_Cabecera_Status (r_cab.trx_sequence, p_customer_trx_id, 'ERROR');

            xx_msg_pk.error ('Comprobante: ' || v_trx_number ||
            ' Secuencia:' || r_cab.trx_sequence ||
            '. No se puede generar por errores');

            raise fail_Api;
        else

xx_debug_pk.debug ('XX_AR_GEN_TRX_PK Posterior a XX_AR_R_TRX_PUB_PK.generateTrx',1);

            -- actualizacion de cabecera
            Update_Cabecera_Status (r_cab.trx_sequence, p_customer_trx_id, 'OK');

            p_errmsg := 'Comprobante: ' || v_trx_number ||
                  ' Secuencia:' || r_cab.trx_sequence ||
                  ' Id:' || p_customer_Trx_id ||
                  ' .Generado Exitosamente.' ;
      xx_debug_pk.debug (p_errmsg);
            --xx_msg_pk.msg (p_errmsg);

            --# R12 CGRANGEAT - Cambio para actualizar datos de zx_lines.
        --    if (r_cab.trx_type = 'NC' or r_cab.trx_type = 'ND') then
        --        update_zxlines (r_cab.trx_type, p_customer_trx_id);
        --    end if ;
      --# R12 FIN CGRANGEAT - Cambio para actualizar datos de zx_lines.

            -- #por bug de nc que se hace como que es factura
            --# hay que actualizar la clase generada de la cta cte.
      --# R12 COMENTADO CGRANGEAT - API soporta tipos no INV
        --    if (r_cab.trx_type = 'NC') then
        --        update_paysh (p_customer_trx_id);
        --    end if ;
            -- Verificacion de las notas de creditos.
            if (r_cab.appl_trx_sequence is not null) then
                if not (xx_ar_nc_pk.cm_application (p_cm_customer_trx_id => p_customer_trx_id  ,
                                                                  p_inv_trx_sequence   => r_cab.appl_trx_sequence,
                                                    p_errmsg             => p_errmsg)) then
                xx_msg_pk.error(p_errmsg);

                raise fail_Api;
                end if;
            end if;

            -- Verifica si se depura el repositorio.
            if (p_depura = 'Y') then -- {
                Depura_Repositorio (r_cab.trx_sequence);
            end if ; --}

            -- actualizo la cantidad de cbtes generados.
            v_last := p_trx_generados.count ;
                v_last := v_last + 1;
            p_Trx_generados (v_last).customer_trx_id:=
                        p_customer_Trx_id;
            p_Trx_generados (v_last).trx_number:= v_trx_number;
            p_Trx_generados (v_last).trx_date:= r_cab.trx_date;
            p_Trx_generados (v_last).ct_reference:=
                    r_cab.trx_sequence;

        end if; --}

    -- # bug fix provisorio, cambio de tipo de trx de la cab.
  --# R12 COMENTADO CGRANGEAT - API soporta tipos no INV
--    update_trx_type (r_Cab.trx_type, r_cab.cust_trx_type_id,'CM');

        EXCEPTION
            WHEN fail_api
            THEN
                p_errmsg             := 'BUILD_TRX: (fail_api) xx_ar_gen_pk-';
                        xx_debug_pk.debug(p_errmsg);
                        xx_msg_pk.error(p_errmsg);
            rollback to Trx;

        WHEN OTHERS
        THEN
            p_errmsg             := 'BUILD_TRX: (fail_api)-' || SQLERRM;
                xx_msg_pk.error(p_errmsg);
             xx_debug_pk.debug(p_errmsg);
        rollback to Trx;

    END;

    End Loop; -- { fin de cursor de cabeceras.

    xx_debug_pk.debug ('- BUILD_TRX: parametro seq:' || p_trx_sequence,1);
END;

--------------------------------------------------------------------------
-- Funcionde validacion de comprobantes.
-- Recorre las transacciones que estan como NEW o como ERROR
-- y las trata validar y mapear los valores, obteniendo el id en caso que
-- sea necesario.
--------------------------------------------------------------------------
PROCEDURE VALIDATE_TRX  (
        p_trx_date        in date,
        p_trx_sequence        in varchar2,
        p_trx_number        in varchar2,
        p_origen        in    varchar2,
        p_customer_ref        in    varchar2,
        p_batch_source_name    in    varchar2,
        p_errmsg in out varchar2)
IS
  v_type_name        ra_cust_trx_types.name%type;
  V_ok                boolean ;
  -- esta vble, v_ok_nc, solo se usa para validar el termino de pago en las NC, para
  -- poder permitir el procesamiento de las transacciones
  v_ok_nc         BOOLEAN;
  V_first_error        boolean ;
  V_ok_line         boolean ;
  v_ret                boolean ;

  -- Cursor de cabeceras de NEW Y ERROR.
  Cursor c_cab (p_org_name     in varchar2,
                p_trx_sequence    in varchar2)
  Is
    Select  *
    from xx_ar_cust_Trx_all
    Where org_name = p_org_name
    and (status = 'NEW' or status ='ERROR')
    and ((p_trx_sequence is null or trx_sequence = p_trx_sequence) and
           (p_origen is null or origen = p_origen ) and
           (p_trx_date is null or trx_date = p_trx_Date ) and
           (p_trx_number is null or trx_number = p_trx_number ) and
           (p_batch_source_name is null or batch_source_name =
                          p_batch_source_name ) and
           (p_customer_ref is null or bill_to_customer_ref = p_customer_ref )) ;

  ------------------------------------------------------------
  -- Cursor de lineas de new y error.
  Cursor c_line ( p_org_name in varchar2,
                  p_trx_sequence in varchar2) Is
    Select rowid row_id,a.*  from xx_ar_cust_Trx_lines_all a
    Where org_name = p_org_name and
      (status = 'NEW' or status = 'ERROR')  and
      trx_sequence = p_trx_sequence and
      (line_type = 'LINE')
    Order by trx_sequence, line_sequence;

  ------------------------------------------------------------
  Cursor c_tax (p_org_name        in varchar2,
                p_trx_sequence  in varchar2)  IS
  Select rowid row_id,a.*  from xx_ar_cust_Trx_lines_all a
  Where org_name = p_org_name and
    (status = 'NEW' or status = 'ERROR')  and trx_sequence = p_trx_sequence
    and (line_type = 'TAX')
  Order by trx_sequence, line_sequence;
  ------------------------------------------------------------

  v_memo_line_id    number;
  v_warehouse_id    number;
  v_inventory_item_id    number;
  v_term_name        ra_terms.name%type;
  v_term_id        number;
  v_tax_code    ar_vat_tax.tax_code%type;
  v_tax_rate    ar_vat_tax.tax_rate%type;
  v_cust_trx_type_id    number;
  v_org_name        xx_ar_cust_trx.org_name%type;
  v_org_id        number;

  v_bill_to_customer_id    number;
  v_ship_to_customer_id    number;
  v_bill_to_site_use_id    number;
  v_ship_to_site_use_id    number;
  v_bill_to_address_id    number;
  v_ship_to_address_id    number;
  v_uom_code        mtl_units_of_measure.unit_of_measure%type;
  v_description         ra_customer_trx_lines.description%type;
  v_currency_code         fnd_currencies.currency_code%type;
  v_salesrep_id        number;
  v_tax_id number;
  v_estado_cab        varchar2(10);
  v_batch_source_name    ra_batch_sources.name%type;
  v_batch_source_id    number;
  v_cai     varchar2(50);
  v_vto     varchar2(50);
  v_master_org_id    number;
  v_auto_trx_numb_flag    varchar2(2);
  v_global_attribute2    ra_customer_trx_lines.global_attribute2%type;
  v_global_attribute3    ra_customer_trx_lines.global_attribute3%type;
  v_global_attribute_category    ra_customer_trx_lines.global_attribute_category%type;
  v_type            ra_cust_trx_types_all.type%type;
  v_creation_sign        ra_cust_trx_types_all.creation_sign%type;
  v_tax_calculation_flag  ra_cust_trx_types_all.tax_calculation_flag%type;
BEGIN

  xx_debug_pk.debug ('Validate_Trx + ',1);

    v_master_org_id := oe_sys_parameters.value('MASTER_ORGANIZATION_ID');
        xx_debug_pk.debug ('Org.Inventarios:' || v_master_org_id);
    v_org_id := fnd_profile.value('ORG_ID');
        xx_debug_pk.debug ('Organizacion a procesar:' || v_org_id);

     if not (xx_util_pk.get_org_name (v_org_id, v_org_name,
                        p_errmsg)) then
            xx_msg_pk.ERROR (p_errmsg);
      xx_debug_pk.debug ('Error ' ||p_errmsg);
            return ;
    END IF ;

  xx_debug_pk.debug ('Nombre de la Organizacion a procesar:' || v_org_name);

    xx_msg_pk.msg (' *******************************************************************');
    xx_msg_pk.msg (' *****  Proceso Diarios de Transferencia de Comprobantes de AR ');
    xx_msg_pk.msg (' *****  Fecha     :'  || p_trx_date || ' Origen:'  || p_origen);
    xx_msg_pk.msg (' *****  Lote      :'  || p_batch_source_name);
    xx_msg_pk.msg (' *****  Secuencia:'  || p_trx_sequence || ' Numero:' || p_trx_number);
    xx_msg_pk.msg (' *****  Cliente  :'  || p_customer_Ref);
    xx_msg_pk.msg (' *******************************************************************');
    xx_msg_pk.msg ('   ');

    For r_cab  in c_cab (v_org_name, p_trx_sequence)  loop -- {

    -- las variables utilizadas por id deben quedar en nulo
    v_cust_Trx_type_id := null;
    v_batch_source_id  := null;
    v_term_id       := null;
    v_currency_code       := null;
    v_salesrep_id       := null;

    v_bill_to_customer_id   :=null;
    v_ship_to_customer_id    :=null;
    v_bill_to_site_use_id   :=null;
    v_ship_to_site_use_id    :=null;
    v_bill_to_Address_id    :=null;
    v_ship_to_Address_id    :=null;

        xx_debug_pk.debug('---> Validando Secuencia: ' || r_cab.trx_sequence);
    v_ok := TRUE;
  v_ok_nc := TRUE;

    v_first_error := true;


    If  (r_cab.trx_sequence is null ) then
        p_errmsg := 'La secuencia provista no puede ser nula';
         Handle_Error (v_first_error, v_ok, p_errmsg, r_cab.trx_sequence, r_Cab.trx_number);
    End if;

    -- mapeo de la moneda
     xx_mapping_pk.map_value_char ('GL_CURRENCIES',
                        r_cab.currency_code, v_currency_code, p_errmsg);

    -- el tipo de transaccion no puede ser nulo.
    v_cust_trx_type_id := r_cab.cust_trx_type_id;
    if (r_cab.cust_trx_type_id is null and
        r_cab.cust_trx_type_name is null ) then
        p_errmsg :='El tipo de transaccion no puede ser nulo';
         Handle_Error (v_first_error, v_ok, p_errmsg, r_cab.trx_sequence, r_Cab.trx_number);
    else
        if (r_cab.cust_trx_type_name is not null) then
            xx_mapping_pk.map_value_char ('RA_CUST_TRX_TYPES',
            r_cab.cust_trx_type_name, v_type_name, p_errmsg);

            -- obtencion del id del tipo de transaccion
            if not (xx_ar_gral_pk.get_cust_trx_type_id (v_type_name,
                v_cust_trx_type_id, p_errmsg)) then
                 Handle_Error (v_first_error, v_ok, p_errmsg, r_cab.trx_sequence, r_Cab.trx_number);
            end if ;
        end if ;
    End if ;

    if (v_cust_trx_type_id is not null) then
        if not (xx_ar_gral_pk.Get_Datos_Trx_Type (v_cust_trx_type_id,
            v_type,
            v_creation_sign ,
            v_tax_calculation_flag  ,
            p_errmsg        )) then
             Handle_Error (v_first_error, v_ok, p_errmsg, r_cab.trx_sequence, r_Cab.trx_number);
        end if;
    end if ;

    -- datos del tpo de trx
    xx_debug_pk.debug ('cust_trx_type_id:' || v_cust_trx_type_id ||
            ' v_type:' || v_type ||
            ' v_creation_sign:' || v_creation_sign  ||
            ' v_tax_calculation_flag:' || v_tax_calculation_flag);

    if (r_cab.trx_type = 'ND' and v_type != 'DM' ) then
        p_errmsg := 'Intenta crear una Nota de Debito con un tipo de trx que no es de tipo DM';
         Handle_Error (v_first_error, v_ok, p_errmsg, r_cab.trx_sequence, r_Cab.trx_number);
    end if ;

    if (r_cab.trx_type = 'FC' and v_type != 'INV' ) then
        p_errmsg := 'Intenta crear una con Factura un tipo de trx que no es de tipo INV';
         Handle_Error (v_first_error, v_ok, p_errmsg, r_cab.trx_sequence, r_Cab.trx_number);
    end if ;


  if (r_cab.trx_type = 'NC' ) then
      if (v_type != 'CM' ) then
        p_errmsg :=
        'Intenta crear una Nota de credito con un tipo de trx que no es de tipo CM';
         Handle_Error (v_first_error, v_ok, p_errmsg, r_cab.trx_sequence, r_Cab.trx_number);
      end if;

        if (r_Cab.term_name is not null or r_cab.term_id is not null)then
          p_errmsg:=
          'Las notas de creditos deben tener termino de pago en nulo. El termino '
          ||'de pago informado no será tenido en cuenta durante la generación de la '
          ||' Nota de Crédito.';
           Handle_Error (v_first_error, v_ok_nc, p_errmsg, r_cab.trx_sequence, r_Cab.trx_number);
        end if ;
      --# R12 CAMBIO CGRANGEAT - API soporta tipos no INV
      --r_cab.term_id := 5; -- Termino Seed data = IMMEDIATE
      --r_cab.term_id := NULL; -- Termino Seed data = IMMEDIATE
      --# R12 CAMBIO CGRANGEAT - API soporta tipos no INV

      v_term_id := NULL; -- mod 25-jul-13
    -- mod 25-jul-13 agregado ELSE
  ELSE
    v_term_id := r_cab.term_id;
      if (r_cab.term_id is null and r_cab.term_name is not null) then

        xx_mapping_pk.map_value_char ('RA_TERMS',r_cab.term_name,
        v_term_name, p_errmsg);
        xx_debug_pk.debug ('Mapping de terminos:' || v_term_name);

        if not (xx_ar_gral_pk.get_term_id (v_term_name
                                          ,v_term_id
                                          ,p_errmsg)) THEN
           Handle_Error (v_first_error, v_ok, p_errmsg, r_cab.trx_sequence, r_Cab.trx_number);
        END IF ;
      end if ;
    END IF ;
  xx_debug_pk.DEBUG ('v_term_id:' || v_term_id);

    -- el batch no puede ser nulo
    -- siempre el NAME tiene que tener valor porque es un filtro.
    If ( r_cab.batch_source_name is null ) then
        p_errmsg :='El origen de lote no puede ser nulo. ';
         Handle_Error (v_first_error, v_ok, p_errmsg, r_cab.trx_sequence, r_Cab.trx_number);
    Else
          -- si no encuentra mapping, le coloca el mismo valor que trae.
            xx_mapping_pk.map_value_char ('RA_BATCH_SOURCES',
            r_cab.batch_source_name, v_batch_source_name, p_errmsg);
            xx_debug_pk.debug('Mapping de source:' || v_batch_source_name);

            if not (xx_ar_gral_pk.get_batch_source_id (v_batch_source_name,
            v_batch_source_id, p_errmsg)) then
             Handle_Error (v_first_error, v_ok, p_errmsg, r_cab.trx_sequence, r_Cab.trx_number);
            end if ;

        -- me fijo si el batch source tiene numeracion automatica
        -- o manual.
        if (v_batch_source_id is not null) then
            if not (xx_ar_gral_pk.get_auto_trx_numb_flag (v_batch_source_id,
                v_auto_trx_numb_flag, p_errmsg))then
                 Handle_Error (v_first_error, v_ok, p_errmsg, r_cab.trx_sequence, r_Cab.trx_number);
            end if;
        end if ;

        -- si la numeracion es MANUAL, debe traer trx_number.
        if (r_cab.trx_number is null and v_auto_trx_numb_flag = 'N')
            then
            p_errmsg := 'El batch source tiene numeracion MANUAL y ' ||
            'el numero de transaccion informado es nulo.';
             Handle_Error (v_first_error, v_ok, p_errmsg, r_cab.trx_sequence, r_Cab.trx_number);
        end if ;

        -- si la numeracion es AUTOMATICA, no puede traer trx_number
        if (r_cab.trx_number is not null and
            v_auto_trx_numb_flag='Y') then
            p_errmsg := 'El batch source tiene numeracion AUTOMATICA y esta ' ||
            'pasando el numero de transaccion con valor distinto de nulo';
             Handle_Error (v_first_error, v_ok, p_errmsg, r_cab.trx_sequence, r_Cab.trx_number);
        end if ;

        --si la numeracion es MANUAL, tiene que tener formato valido.
        if (v_auto_trx_numb_flag = 'N') then
            if not ( xx_ar_gral_pk.validar_formato_numero
            (v_batch_source_id,r_cab.trx_number,p_errmsg)) then
                 Handle_Error (v_first_error, v_ok, p_errmsg, r_cab.trx_sequence, r_Cab.trx_number);
            end if ;
        end if ;

        if (v_batch_source_id is not null) then
            if not (xx_ar_gral_pk.get_datos_cai (v_batch_Source_id,
                    v_cai, v_vto, p_errmsg)) then
                     Handle_Error (v_first_error, v_ok, p_errmsg, r_cab.trx_sequence, r_Cab.trx_number);
            else
                if (r_cab.trx_date > v_vto) then
                    p_errmsg := 'La fecha de transaccion: ' ||r_cab.trx_date ||
                    ' es mayor a la fecha del'||
                ' vencimiento del CAI:'|| v_vto ;
                     Handle_Error (v_first_error, v_ok, p_errmsg, r_cab.trx_sequence, r_Cab.trx_number);
            end if;
        end if;


        end if;

    end if ;

    -- termino de pago..
  -- Esta logica se la traslada mas arriba 25-jul-13
    --if (r_cab.term_id is null and r_cab.term_name is not null) then
  --
  --          xx_mapping_pk.map_value_char ('RA_TERMS',r_cab.term_name,
  --            v_term_name, p_errmsg);
  --          xx_debug_pk.debug ('Mapping de terminos:' || v_term_name);
  --
    --    if not (xx_ar_gral_pk.get_term_id (v_term_name,v_term_id,
    --        p_errmsg)) then
    --         Handle_Error (v_first_error, v_ok, p_errmsg, r_cab.trx_sequence, r_Cab.trx_number);
  --          end if ;
    --end if ;

    -- obtencion de id Representantes de ventas.....
    v_salesrep_id := r_cab.primary_salesrep_id;
    if (r_cab.primary_salesrep_id is null and
        r_cab.primary_salesrep_number is not null ) then
        if not (xx_ar_gral_pk.get_salesrep_id
            (r_cab.primary_salesrep_number,
            v_salesrep_id,
            p_errmsg)) then
             Handle_Error (v_first_error, v_ok, p_errmsg, r_cab.trx_sequence, r_Cab.trx_number);
            end if ;
    end if ;

    -- cliente de facturacion
    v_bill_to_customer_id := r_cab.bill_to_customer_id;
     If (r_cab.bill_to_customer_ref is null ) then
          p_errmsg :='El cliente de facturacion (campo referencia) ' ||
            'no puede ser nulo. Verifique orig_system_reference en tabla de clientes. ';
             Handle_Error (v_first_error, v_ok, p_errmsg, r_cab.trx_sequence, r_Cab.trx_number);
    else
        if (r_cab.bill_to_customer_id is null) then
            if not (xx_ar_gral_pk.get_customer_id(r_cab.bill_to_customer_ref,v_bill_to_customer_id, p_errmsg)) then
                 Handle_Error (v_first_error, v_ok, p_errmsg, r_cab.trx_sequence, r_Cab.trx_number);
            end if;
        end if;
      End if;

     -- Direccion de facturacion
    v_bill_to_site_use_id := r_cab.bill_to_site_use_id;
    v_bill_to_address_id  := r_cab.bill_to_address_id;
       If ( r_cab.bill_to_address_ref is not null ) then
        if not (xx_ar_gral_pk.get_site_use_id(r_cab.bill_to_address_ref,'BILL_TO', v_bill_to_address_id,
            v_bill_to_site_use_id, p_errmsg)) then
             Handle_Error (v_first_error, v_ok, p_errmsg, r_cab.trx_sequence, r_Cab.trx_number);
        end if;
      End if;

    -- cliente de envio
    v_ship_to_customer_id := r_cab.ship_to_customer_id;
     If (r_cab.ship_to_customer_ref is not null ) then
        if not(xx_ar_gral_pk.get_customer_id(r_cab.ship_to_customer_ref,
            v_ship_to_customer_id, p_errmsg)) then
             Handle_Error (v_first_error, v_ok, p_errmsg, r_cab.trx_sequence, r_Cab.trx_number);
        end if;
      End if;

     -- Direccion de facturacion
    v_ship_to_site_use_id := r_cab.ship_to_site_use_id;
    v_ship_to_address_id := r_cab.ship_to_address_id;
       If (r_cab.ship_to_address_ref is not null ) then
        if not (xx_ar_gral_pk.get_site_use_id(r_cab.ship_to_address_ref,
            'SHIP_TO', v_ship_to_address_id,
            v_ship_to_site_use_id, p_errmsg)) then
             Handle_Error (v_first_error, v_ok, p_errmsg, r_cab.trx_sequence, r_Cab.trx_number);
        end if;
      End if;

    -- Secuencia univoca.
    if not (Cbte_Unico(r_cab.trx_sequence , p_errmsg)) then
         Handle_Error (v_first_error, v_ok, p_errmsg, r_cab.trx_sequence, r_Cab.trx_number);
        end if ;

    v_ok_line           := true;

    for r_line in c_line (v_org_name, r_cab.trx_sequence) loop

        v_memo_line_id           := null;
        v_warehouse_id           := null;
        v_inventory_item_id       := null;
        v_uom_code              := null;
        v_description              := null;
        v_global_Attribute_category := null;
        v_global_attribute2      := null;
        v_global_attribute3      := null;
        v_tax_code              := null;
        v_tax_id              := null;

         xx_debug_pk.debug ('--> Validando Linea:'||
            r_line.line_sequence,1);

        /* ## saco la validacion porque a veces se da el caso.
        if (r_cab.trx_type = 'NC' and r_line.quantity > 0) then
            p_errmsg := 'No puede generar una linea de tipo Line de nota de credito con cantidad positiva: ' ||
                    r_line.quantity;
            Handle_Error (v_first_error, v_ok_line, p_errmsg, r_cab.trx_sequence, r_cab.trx_number,
                r_line.line_sequence);
        end if ;
        ***/

        if (r_line.quantity is null or r_line.unit_selling_price is null) then
            p_errmsg := 'Para las lineas de tipo LINE debe completar la cantidad y el precio unitario.';
            Handle_Error (v_first_error, v_ok_line, p_errmsg, r_cab.trx_sequence, r_cab.trx_number,
                r_line.line_sequence);
        end if;


         If (r_line.description is null and
            r_line.memo_line_name is null and
            r_line.memo_line_id is null and
            r_line.inventory_item_id is null and
            r_line.item_code is null) then
                p_errmsg:='La descripcion no puede ser nula' ||
                ' si no informa Articulo o Memo Line';
            Handle_Error (v_first_error, v_ok_line, p_errmsg, r_cab.trx_sequence, r_cab.trx_number,
                r_line.line_sequence);
        End if ;

        -- Mapeo de la unidad de medida.
          xx_mapping_pk.map_value_char ('MTL_UNITS_OF_MEASURE',
                        r_line.uom_code, v_uom_code, p_errmsg);
        xx_debug_pk.debug ('mapping de unidad de medida:' || v_uom_code);
        if (v_uom_code is not null) then
             if not (xx_ar_gral_pk.existe_uom_code(v_uom_code, p_errmsg)) then
                                Handle_Error (v_first_error, v_ok_line, p_errmsg, r_cab.trx_sequence,r_cab.trx_number,
                                r_line.line_sequence);
            end if ;
        end if;

        v_warehouse_id := r_line.warehouse_id;
        if (r_line.warehouse is not null) then
            if not (xx_util_pk.get_org_id(r_line.warehouse,
                v_warehouse_id, p_errmsg)) then
                Handle_Error (v_first_error, v_ok_line,p_errmsg, r_cab.trx_sequence,r_cab.trx_number,
                r_line.line_sequence);
                        end if ;
        end if ;

        -- No pueden ser el memo y el articulo distinto de nulo.
        if ((r_line.inventory_item_id is not null or
            r_line.item_code is not null ) and
            (r_line.memo_line_id is not null or
            r_line.memo_line_name is not null)) then
            p_errmsg:= 'Debe informar el articulo o el memo , '
            || 'no ambos a la vez.';
            Handle_Error (v_first_error, v_ok_line,p_errmsg, r_cab.trx_sequence,r_cab.trx_number,
                        r_line.line_sequence);
        end if ;

        -- manejo del MEMO.
        v_memo_line_id := r_line.memo_line_id ;
        if (r_line.memo_line_name is not null) then
            -- antes aca obtener el id del memo.
            if not (xx_ar_gral_pk.get_memo_line_id
            (r_line.memo_line_name,v_memo_line_id,p_errmsg))then
            Handle_Error (v_first_error, v_ok_line,p_errmsg, r_cab.trx_sequence,r_cab.trx_number,
                    r_line.line_sequence);
                end if ;
        end if ;

        v_description := r_line.description;
        if (v_memo_line_id is not null ) then

            if (v_description is null) then
                if not (xx_ar_gral_pk.Get_Memo_Line_Name
                    (v_memo_line_id, v_description,
                    p_errmsg)) then
                    Handle_Error (v_first_error, v_ok_line,p_errmsg, r_cab.trx_sequence,r_cab.trx_number,
                                r_line.line_sequence);
                end if;
            end if;
            if not (xx_ar_gral_pk.Get_Item_Globals (
                              v_memo_line_id,
                              v_cust_trx_type_id,
                              v_global_attribute_category,
                              v_global_attribute2,
                              v_global_attribute3,
                              v_tax_code,
                              v_tax_id,
                              p_errmsg)) then
                Handle_Error (v_first_error, v_ok_line,p_errmsg, r_cab.trx_sequence,r_cab.trx_number,
                        r_line.line_sequence);
            end if ;
        end if ;

        -- manejo del ARTICULO.
        v_inventory_item_id := r_line.inventory_item_id;
        if (r_line.item_code is not null) then

            -- antes aca obtener el id del memo.
            if not (xx_ar_gral_pk.get_inventory_item_id
            (r_line.item_code,v_master_org_id,
                v_inventory_item_id,p_errmsg))then
                Handle_Error (v_first_error, v_ok_line,p_errmsg, r_cab.trx_sequence,r_cab.trx_number,
                    r_line.line_sequence);
                end if ;
        end if;

        if (v_inventory_item_id is not null ) then

            if (v_description is null) then
                if not (xx_ar_gral_pk.Get_Item_Desc(
                    v_inventory_item_id,
                    v_master_org_id,
                                        v_description, p_errmsg)) then
                Handle_Error (v_first_error, v_ok_line,p_errmsg, r_cab.trx_sequence,r_cab.trx_number,
                        r_line.line_sequence);
                end if;
                        end if;

            if not (xx_ar_gral_pk.Get_Item_Globals (
                              v_master_org_id,
                              v_inventory_item_id,
                              v_cust_trx_type_id,
                              v_global_attribute_category,
                              v_global_attribute2,
                              v_global_attribute3,
                              v_tax_code,
                              v_tax_id,
                              p_errmsg)) then
                Handle_Error (v_first_error, v_ok_line, p_errmsg
                    , r_cab.trx_sequence
                    , r_cab.trx_number
                    , r_line.line_sequence);
            end if ;
        end if ;

        -- 29-jul-2005 E.Pereiro si la linea ya tiene seteado el valor
        -- estos no se modifican
      v_global_attribute_category:= nvl(r_line.global_attribute_category,
                                                          v_global_attribute_category);
      v_global_attribute2 := nvl(r_line.global_attribute2,
                                                  v_global_attribute2);
      v_global_attribute3 := nvl(r_line.global_attribute3,
                              v_global_attribute3);
        v_tax_code          := nvl(r_line.tax_code, v_tax_code);
        v_tax_id                := nvl(r_line.vat_tax_id, v_tax_id);


        -- Si el tipo de trx NO CALCULA impuesto los codigos tienen
        -- que ir nulo, ya que si no el sistema calcula igual,
        -- indep. del flag. Entonces si calcula impuesto, se los envia
        -- y el motor calcula en base a este grupo de impuesto.

        if (v_tax_calculation_flag = 'N' ) then
            v_tax_code := null;
            v_tax_id := null;
        end if ;

        -- si llega a esta altura, indep. que sea memo o articulo
        -- tiene que tener los campos globales llenos.

        if (r_line.line_type = 'LINE' and
            (v_global_attribute_category is null or
            v_global_attribute2 is null or
            v_global_attribute3 is null)) then
            p_errmsg := 'Los campos globales DEBEN tener valor.' || 'Verifique el Memo o el Articulo utilizado y consulte los valores impositivos en los flexfields globalizados.';
            Handle_Error (v_first_error, v_ok_line,p_errmsg, r_cab.trx_sequence,r_cab.trx_number, r_line.line_sequence);
        end if ;

    -- R12 Manejo de CM.
    IF r_cab.trx_type = 'NC' THEN
       v_uom_code := NULL;
    END IF;

        -- actualiza los datos de la linea.
        Update_Datos_Lineas (v_ok_line,
                        r_line.row_id     ,
                        v_org_id          ,
                        v_global_attribute_category     ,
                        v_global_attribute2             ,
                        v_global_attribute3             ,
                        v_description            ,
                        v_inventory_item_id             ,
                        v_memo_line_id                  ,
                        v_uom_code            ,
                        v_warehouse_id            ,
                        v_tax_code                      ,
                        v_tax_id
                        );
    end loop;  --}

    -- recorro TODAS las lineas de tax juntas.
    for r_tax in c_tax (v_org_name, r_cab.trx_sequence) loop --{

        if (v_tax_calculation_flag = 'Y') then
            p_errmsg:= 'El tipo de transaccion Calcula ' ||
                'impuesto y esta enviando lineas de tipo "TAX". se duplicarian.';
            Handle_Error (v_first_error, v_ok_line,p_errmsg, r_cab.trx_sequence,r_cab.trx_number,
                r_tax.line_sequence);
        end if ;

        if (r_tax.quantity is not null or r_tax.unit_selling_price is not  null) then
            p_errmsg :=
            'Para las lineas de tipo TAX NO debe completar la cantidad y el precio unitario.Solo precio total.';
            Handle_Error (v_first_error, v_ok_line, p_errmsg, r_cab.trx_sequence, r_cab.trx_number,
            r_tax.line_sequence);
        end if;

        if (r_tax.extended_amount is null ) then
            p_errmsg := 'Para las lineas de tipo TAX debe completar el monto total.';
            Handle_Error (v_first_error, v_ok_line, p_errmsg, r_cab.trx_sequence, r_cab.trx_number,
                r_tax.line_sequence);
        end if;


        -- mapeo de codigo de tax.
        v_tax_code := r_tax.tax_code;
        v_tax_id   := r_tax.vat_tax_id;
        v_tax_rate := null;

        if (r_tax.tax_code is not null) then
                 xx_mapping_pk.map_value_char ('AR_VAT_TAXES',
                            r_tax.tax_code, v_tax_code, p_errmsg);
            xx_debug_pk.debug ('mapping de tax_:' || v_tax_code);
        end if ;


        if (v_tax_code is not null and v_tax_id is null) then
            if not (xx_ar_gral_pk.get_tax_id
                (v_tax_code, v_tax_id,p_errmsg)) then
            Handle_Error (v_first_error, v_ok_line,p_errmsg, r_cab.trx_sequence,r_cab.trx_number,
                r_tax.line_sequence);
            end if;
        end if;

        -- obtencion del tax rate.
        if not (xx_ar_gral_pk.get_tax_rate (v_tax_id, v_tax_rate,
            p_errmsg)) then
            Handle_Error (v_first_error, v_ok_line,p_errmsg, r_cab.trx_sequence,r_cab.trx_number,
                    r_tax.line_sequence);
        end if;

        Update_Datos_Tax (v_ok_line, r_tax.row_id, v_tax_code,
            v_tax_id, v_tax_rate);

    end loop; -- }

    -- verifico que si al menos una linea tiene error, la cab. queda error.
    if (not v_ok or Existen_lineas_con_Errores (r_cab.trx_sequence)) then
        v_estado_cab := 'ERROR';
    else
        v_estado_cab := 'MAP';
    end if ;

    Update_Datos_Cabecera  (r_Cab.trx_sequence       ,
                                v_org_id                ,
                                v_estado_cab            ,
                                v_cust_trx_type_id      ,
                                v_batch_Source_id       ,
                                v_term_id               ,
                v_currency_code        ,
                                v_bill_to_customer_id   ,
                                v_bill_to_address_id   ,
                                v_bill_to_site_use_id    ,
                                v_ship_to_customer_id   ,
                                v_ship_to_address_id   ,
                                v_ship_to_site_use_id    ,
                                v_salesrep_id           );

    end loop; -- }

        xx_debug_pk.debug ('Validate_Trx - ',1);
End;
---------------------------------------------------------
Function Linea_Unica (p_trx_sequence    in varchar2,
        p_line_sequence        in varchar2,
                p_errmsg                in out  varchar2)
                return boolean
Is
v_dummy number;
begin
        xx_debug_pk.debug ('Linea Unica + ',1);

        Begin
        select count(*)
        into v_dummy
        from xx_ar_cust_trx_lines
        where trx_sequence = p_trx_sequence and
            line_sequence = p_line_sequence
        group by trx_sequence, line_sequence
        having count(*) > 1;

        p_errmsg := 'Ya existe un la linea:' ||  p_line_sequence ||
                ' para el trx_sequence:' || p_trx_sequence;

        xx_debug_pk.debug ('linea duplicada para sequencia:' ||
            p_trx_sequence);
        return false;

        Exception
            when no_data_found then
                return true;
        End;

        xx_debug_pk.debug ('Linea Unica + ',1);

    return true;
end;

---------------------------------------------------------
Function Cbte_Unico(p_trx_sequence    in varchar2,
                p_errmsg                in out  varchar2)
                return boolean
Is
v_dummy    varchar(20);
begin
    xx_debug_pk.debug ('Cte_Unico  + ',1);
    if (p_trx_sequence is not null) then
        Begin
        SELECT 'Existe'
          INTO v_dummy
          FROM RA_CUSTOMER_TRX RAT
             , XX_AR_CUST_TRX  XXT
         WHERE CT_REFERENCE         = p_trx_sequence
           AND XXT.TRX_SEQUENCE     = p_trx_sequence
       AND XXT.CUST_TRX_TYPE_ID = RAT.CUST_TRX_TYPE_ID
           AND WAYBILL_NUMBER IS NULL       -- CDI 01/11/2018
           AND ROWNUM < 2;

        p_errmsg :=
        'Ya existe un comprobante para la Secuencia Univoca:' || p_trx_sequence;
        xx_debug_pk.debug (p_errmsg);
        return false;

        Exception
            when no_data_found then
                xx_debug_pk.debug ('Cte_Unico  - ',1);
                return true;
        End;
    end if ;
    xx_debug_pk.debug ('Cte_Unico  - ',1);
    return true;
end;

--------------------------------------------------------------------
Procedure  Handle_Error (p_first_error    in out    boolean,
             p_ok  in out boolean,
                         p_errmsg in varchar2,
                         p_valor1 in varchar2 default null, -- pasa el trx_sequence
                         p_valor2 in varchar2 default null, -- pasa el trx_number
                         p_valor3 in varchar2 default null, -- pasa el trx_line
                         p_valor4 in varchar2 default null,
                         p_valor5 in varchar2 default null)
IS
Begin

    if (p_first_error ) then
        -- es una cabecera.
        p_first_error := false;
        xx_msg_pk.msg('  ------------------------------------------------------------------------');
        xx_msg_pk.msg('  Secuencia: ' || p_valor1  || ' Transaccion:' || p_valor2);
        xx_msg_pk.msg('  ------------------------------------------------------------------------');
    end if;

    if (p_ok and p_valor3 is not null) then
        -- prmiera linea
        xx_msg_pk.msg(' Linea: ' || p_valor3 );
    end if ;

        p_ok := false;
        xx_msg_pk.error (p_message =>  '*)' || p_errmsg,
                p_attribute_category => 'AR-INTERFACE-TRX',
                p_attribute1         => p_valor1,
                p_attribute2         => p_valor2,
                p_attribute3         => p_valor3,
                p_attribute4         => p_valor4,
                p_attribute5         => p_valor5 );
End;

------------------------------------------------------------------
PROCEDURE Depura_Repositorio  ( p_trx_sequence    in     varchar)
IS
BEGIN

    delete from xx_ar_cust_trx
    where trx_sequence = p_trx_sequence ;

    delete from xx_ar_cust_trx_lines
    where trx_sequence = p_trx_sequence ;

END;

------------------------------------------------------------------
PROCEDURE Update_Cabecera_Status  ( p_trx_sequence    in     varchar,
                    p_customer_trx_id    in    number,
                    p_status    in    varchar)
IS
BEGIN
    xx_debug_pk.debug ('Update_Cabecera_Status +' , 1);
    update xx_ar_cust_trx
    set status = p_status,
        customer_trx_id = p_customer_trx_id
    where trx_sequence = p_trx_sequence;
xx_debug_pk.debug ('Update_Cabecera_Status -' , 1);

END;
--------------------------------------------------------------
FUNCTION Existen_Lineas_con_errores  (p_trx_sequence in number )
    return boolean
IS
v_line_with_errors    number;
BEGIN

    v_line_with_errors := 0;

    select count(*)
        into v_line_with_errors
        from xx_ar_cust_trx_lines
        where trx_sequence = p_trx_sequence and status = 'ERROR';

    if (nvl (v_line_with_errors,0) > 0) then
        return true;
    else
        return false;
    end if ;

END;


--------------------------------------------------------------
PROCEDURE Update_Datos_Tax (
            p_ok_line        in      boolean,
            p_row_id     in    ROWID,
            p_tax_code     in    varchar2,
            p_tax_id     in    number,
            p_tax_rate     in     number)
IS
BEGIN

     xx_debug_pk.debug ('Update_Datos_Tax + ',1);
     if not (p_ok_line) then
                Update xx_ar_cust_trx_lines
                set status = 'ERROR'
        where rowid = p_row_id;
        xx_debug_pk.debug ('Update_Datos_Tax - ',1);
        return ;
    end if ;

    -- si llega aca es que NO dio errores.
    Update xx_ar_cust_trx_lines
    set status = 'MAP',
        tax_code = p_tax_code,
        tax_rate = p_tax_rate,
        vat_tax_id   = p_Tax_id
    where rowid = p_row_id;
     xx_debug_pk.debug ('Update_Datos_Tax - ',1);
END;


----------------------------------------------------------------
PROCEDURE Update_Datos_Lineas (p_ok_line    in     boolean,
            p_row_id        in    ROWID,
            p_org_id            in    number,
            p_global_attribute_category    in    varchar2,
            p_global_attribute2        in    varchar2,
            p_global_attribute3        in    varchar2,
            p_description            in    varchar2,
            p_inventory_item_id        in    number,
            p_memo_line_id            in    number,
            p_uom_code            in    varchar2,
            p_warehouse_id            in    number,
            p_tax_code            in    varchar2,
            p_tax_id            in    number
        )

IS
BEGIN

    xx_debug_pk.debug ('Update_Datos_Lineas + ',1);

    if not (p_ok_line) then
        Update xx_ar_cust_trx_lines
        set status = 'ERROR'
        where rowid = p_row_id;
        xx_debug_pk.debug ('Update_Datos_Lineas - ',1);
        return ;
    end if;

    -- Actualizacion de la linea con el estado MAPPING...
    update xx_ar_cust_trx_lines
    set   global_attribute_category = p_global_attribute_category,
        global_attribute2 = p_global_attribute2,
        global_attribute3 = p_global_attribute3,
        description          = p_description,
        uom_code            = p_uom_code,
        memo_line_id      = p_memo_line_id,
        warehouse_id      = p_warehouse_id,
        inventory_item_id = p_inventory_item_id,
        tax_code          = p_tax_code,
        vat_tax_id        = p_tax_id,
        org_id            = p_org_id,
        status            = 'MAP'
    where rowid = p_row_id;

    xx_debug_pk.debug ('Update_Datos_Lineas - ',1);
END;

-------------------------------------------------------------------
PROCEDURE Update_Datos_Cabecera  (p_trx_sequence    in    varchar2,
                p_org_id        in    number,
                p_estado_cab        in    varchar2,
                p_cust_trx_type_id    in    number,
                p_batch_Source_id    in    number,
                p_term_id        in    number,
                p_currency_code        in    varchar2,
                p_bill_to_customer_id    in    number,
                p_bill_to_address_id    in    number,
                p_bill_to_site_use_id    in    number,
                p_ship_to_customer_id    in    number,
                p_ship_to_address_id    in    number,
                p_ship_to_site_use_id    in    number,
                p_salesrep_id        in    number)

IS
BEGIN

    xx_debug_pk.debug ('Update_Datos_Cabecera + ',1);

    update xx_ar_cust_trx
        set status = p_estado_cab
                ,cust_trx_type_id = p_cust_trx_type_id
                ,batch_source_id  = p_batch_source_id
                ,term_id          = p_term_id
        ,currency_code    = p_currency_code
                ,org_id           = p_org_id
                ,bill_to_customer_id = p_bill_to_customer_id
                ,bill_to_address_id = p_bill_to_address_id
                ,ship_to_customer_id = p_ship_to_customer_id
                ,ship_to_address_id = p_ship_to_address_id
                ,bill_to_site_use_id = p_bill_to_site_use_id
                ,ship_to_site_use_id = p_ship_to_site_use_id
                ,primary_salesrep_id = p_salesrep_id
        where trx_sequence = p_trx_sequence;

    xx_debug_pk.debug ('Update_Datos_Cabecera - ',1);
END;

PROCEDURE UPDATE_TRX_TYPE (
            p_trx_type        in    varchar2,
            p_cust_trx_type_id    in    number,
            p_type            in    varchar2)
IS
BEGIN
    if (p_trx_type != 'NC')
        then return;
    end if;

    xx_debug_pk.debug ('Cambio el tipo de trx por ser NC.');

    update ra_cust_trx_types
    set type = p_type
    where cust_Trx_type_id = p_cust_trx_type_id;

END;

PROCEDURE UPDATE_PAYSH (p_customer_trx_id    in    number)
IS
BEGIN

    xx_debug_pk.debug ('Update Paysh + ');
    Update ar_payment_schedules
    set class = 'CM'
    where customer_trx_id = p_customer_trx_id;

    xx_debug_pk.debug ('Update Paysh - ');

    Exception
        when others then
            null;
END;

PROCEDURE update_zxlines (p_trx_type in varchar2, p_customer_trx_id    in    number)
IS
BEGIN

xx_debug_pk.debug ('update_zxlines + ');

    update zx_lines
    set    event_class_code = decode(p_trx_type,'NC','CREDIT_MEMO','ND','DEBIT_MEMO', event_class_code),
         event_type_code = decode(p_trx_type,'NC','CM_UPDATE','ND','DM_UPDATE', event_type_code),
         doc_event_status = 'UPDATED',
         tax_event_type_code = 'UPDATE'
    where  trx_id = p_customer_trx_id;

xx_debug_pk.debug ('update_zxlines - ');

Exception
        when others then
            null;
END;

end XX_AR_GEN_TRX_PK;
/