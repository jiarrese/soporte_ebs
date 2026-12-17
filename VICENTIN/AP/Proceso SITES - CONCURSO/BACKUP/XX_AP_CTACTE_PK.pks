CREATE OR REPLACE PACKAGE BOLINF.xx_ap_ctacte_pk AUTHID CURRENT_USER AS
/*XX_AP_CTACTES_PK.sql v 1.0 R12 */
PROCEDURE Esta_Revertido ( p_cash_receipt_id in number,
      p_fecha_hasta in date,
      p_rev   out varchar2)
;

Procedure  Get_Vendor_id (p_cuit             in      varchar2,
                          p_vendor_id             out     number,
                          p_errmsg                out     varchar2)
;


PROCEDURE Borrar_Tabla_Temp
;

PROCEDURE Grabar_Tabla_Temp (p_customer_id in number
, p_vendor_id in number
, p_corredor_id in number
, p_fecha_desde in date default null
, p_fecha_hasta in date default null
, p_solo_pendientes in varchar2 default 'N'
, p_moneda in varchar2 default null
, p_org_id in number default null
, p_documento_interno in varchar2 default null);


PROCEDURE Grabar_Tabla_Aplic (p_customer_id in number);



FUNCTION Es_Documento_Interno ( p_check_id in number)
      RETURN varchar2
;

FUNCTION amount_c_ap_ch ( p_check_id IN NUMBER) RETURN NUMBER;


Procedure Get_Saldo_AR_FromConc (
    errbuf             out varchar2 ,
                        retcode            out varchar2,
      p_customer_id          in      number,
                        p_currency_code         in      varchar2,
                        p_fecha_hasta           in      varchar2
)
;

Function  Get_Saldo_AR (p_customer_id           in      number,
                        p_address_id            in      number,
            p_tipo_saldo            in      varchar2,
      p_customer_trx_id in  number,
                        p_currency_code         in      varchar2,
                        p_fecha_hasta           in      date,
                        p_saldo_moneda          out     number,
                        p_saldo_funcional       out     number,
                        p_errmsg                out     varchar2)
                RETURN BOOLEAN
;

PROCEDURE Get_Saldo_Que_Le_Aplicaron (
                                p_payment_schedule_id in number,
                                p_fecha_hasta   in              date,
                                p_currency_code in              varchar2,
                                p_saldo_moneda    in out        number,
                                p_saldo_funcional in out        number
                        )
;

PROCEDURE Get_Saldo_Aplico (p_payment_schedule_id in number,
                                p_fecha_hasta   in              date,
                                p_currency_code in              varchar2,
                                p_saldo_moneda    in out        number,
                                p_saldo_funcional in out        number
                        )
;

PROCEDURE Get_Saldo_Ajustado (p_payment_schedule_id in number,
                        p_fecha_hasta           in      date,
                        p_saldo_moneda          in out     number,
                        p_saldo_funcional       in out     number)
;

Function  Get_Saldo_AP (p_vendor_id             in      number,
            p_vendor_site_id        in      number,
            p_tipo_saldo            in      varchar2,
                        p_invoice_id            in      number,
                        p_currency_code         in      varchar2,
                        p_fecha_hasta           in      date,
                        p_saldo_moneda          out     number,
                        p_saldo_funcional       out     number,
                        p_errmsg                out     varchar2)
                        RETURN BOOLEAN
;

Function  Get_Saldo_Inicial (p_vendor_id             in      number,
                             p_customer_id           in      number,
                             p_address_id            in      number,
           p_site_code              IN    VARCHAR2,
           p_tipo_saldo            IN      VARCHAR2,
                             p_currency_code         in      varchar2,
                             p_fecha_hasta           in      date,
                             p_saldo_moneda          out     number,
                             p_saldo_funcional       out     number,
                             p_errmsg                out     varchar2)
                             RETURN BOOLEAN
;

Function  Get_Vendor_Customer_id (p_cuit_number           in      varchar2,
                                  p_vendor_id             out     number,
                                  p_customer_id           out     number,
                                  p_errmsg                out     varchar2)
                                  RETURN BOOLEAN
;
--
-- Agregado por VRizzo para ser utilizado desde el form de Consulta
-- de Cuenta Corriente Unificada.
--

  FUNCTION get_saldo_inicial_conv ( p_cuit           IN     VARCHAR2
                                  , p_fecha_hasta    IN     DATE
                                  , p_currency_code  IN     VARCHAR2
                                  , p_org_id         IN     NUMBER
                                  , p_customer_id    IN     NUMBER
                                  , p_vendor_id      IN     NUMBER
                                  , p_corredor_id    IN     NUMBER
                                  , p_pendiente_flag IN     VARCHAR2
                                  , p_documento_interno IN VARCHAR2
                                  --, p_concurso_flag     IN VARCHAR2
                                  , p_site              IN VARCHAR2
                                  , x_saldo_final       OUT NUMBER
                                  , x_errmsg            OUT VARCHAR2
                                  ) RETURN BOOLEAN ;

  FUNCTION get_saldo_final_conv ( p_cuit          IN     VARCHAR2
                                , p_fecha_desde   IN     DATE
                                , p_fecha_hasta   IN     DATE
                                , p_currency_code IN     VARCHAR2
                                , p_org_id        IN     NUMBER
                                , p_customer_id    IN     NUMBER
                                , p_vendor_id      IN     NUMBER
                                , p_corredor_id    IN     NUMBER
                                , p_pendiente_flag IN     VARCHAR2
                                , p_documento_interno IN VARCHAR2
                                --, p_concurso_flag     IN VARCHAR2
                                , p_site              IN VARCHAR2
                                , x_saldo_final      OUT NUMBER
                                , x_errmsg           OUT VARCHAR2
                                ) RETURN BOOLEAN ;

 FUNCTION get_saldo_final_usd ( p_cuit             IN     VARCHAR2
                             , p_fecha_desde      IN     DATE
                             , p_fecha_hasta      IN     DATE
                             , p_currency_code    IN     VARCHAR2
                             , p_org_id           IN     NUMBER
                             , p_customer_id      IN     NUMBER
                             , p_vendor_id        IN     NUMBER
                             , p_corredor_id      IN     NUMBER
                             , p_pendiente_flag   IN     VARCHAR2
                             , p_documento_interno IN VARCHAR2
                             --, p_concurso_flag     IN VARCHAR2
                             , p_moneda_funcional  IN    VARCHAR2
                             , p_conversion_type   IN    VARCHAR2
                             , p_site              IN VARCHAR2
                             , x_saldo_final_usd     OUT NUMBER
                             , x_errmsg              OUT VARCHAR2
                             ) RETURN BOOLEAN ;

 FUNCTION get_saldo_inicial_usd ( p_cuit               IN     VARCHAR2
                                , p_fecha_hasta        IN     DATE
                                , p_currency_code      IN     VARCHAR2
                                , p_org_id             IN     NUMBER
                                , p_customer_id        IN     NUMBER
                                , p_vendor_id          IN     NUMBER
                                , p_corredor_id        IN     NUMBER
                                , p_pendiente_flag     IN     VARCHAR2
                                , p_documento_interno  IN     VARCHAR2
                                --, p_concurso_flag     IN VARCHAR2
                                , p_moneda_funcional  IN    VARCHAR2
                                , p_conversion_type   IN    VARCHAR2
                                , p_site              IN VARCHAR2
                                , x_saldo_inicial_usd     OUT NUMBER
                                , x_errmsg                OUT VARCHAR2
                                ) RETURN BOOLEAN ;

FUNCTION get_ap_amount_remaining ( p_invoice_id     IN     NUMBER
                                 ) RETURN NUMBER ;

FUNCTION get_moneda_funcional ( x_moneda_funcional OUT VARCHAR2
                              , x_errmsg           OUT VARCHAR2
                              ) RETURN BOOLEAN;

FUNCTION get_moneda_funcional RETURN VARCHAR2;

FUNCTION get_conversion_type ( x_conversion_type  OUT VARCHAR2
                             , x_errmsg           OUT VARCHAR2
                             ) RETURN BOOLEAN;

FUNCTION convert_amount (
                          p_from_currency_code  IN     VARCHAR2
                        , p_to_currency_code    IN     VARCHAR2
                        , p_conversion_date     IN     DATE
                        , p_conversion_type     IN     VARCHAR2
                        , p_amount              IN     NUMBER
                        , x_convert_amount         OUT NUMBER
                        , x_errmsg                 OUT VARCHAR2
                        ) RETURN BOOLEAN;

FUNCTION convert_amount_NUMBER (
                          p_from_currency_code  IN     VARCHAR2
                        , p_to_currency_code    IN     VARCHAR2
                        , p_conversion_date     IN     DATE
                        , p_conversion_type     IN     VARCHAR2
                        , p_amount              IN     NUMBER
                        ) RETURN NUMBER;


Function  Get_CUIT_TYPE ( p_vendor_id             IN     number
                        , p_customer_id           IN     number
                        , p_vendor_type              OUT varchar2
                        , p_customer_type            OUT varchar2
                       ,  p_errmsg                   OUT varchar2
                        ) RETURN BOOLEAN;

FUNCTION get_deposit_date_estrella ( p_date IN DATE
                                     ,p_batch_id IN NUMBER
                                   ) RETURN DATE;


--------------------------------------------------------------------------------
-- PROCEDIMIENTOS PARA ACUERDOS 29/07/2010
--------------------------------------------------------------------------------
PROCEDURE Borrar_Tabla_Acuerdos_Temp;

PROCEDURE Grabar_Tabla_Acuerdos_Temp (p_customer_id in number
, p_vendor_id in number
, p_corredor_id in number
, p_fecha_desde in date default null
, p_fecha_hasta in date default null
, p_solo_pendientes in varchar2 default 'N'
, p_moneda in varchar2 default null
, p_org_id in number default null
, p_documento_interno in varchar2 default null);

 FUNCTION get_saldo_acuerdos ( p_cuit              IN     VARCHAR2
                             , p_fecha_desde       IN     DATE
                             , p_fecha_hasta       IN     DATE
                             , p_currency_code     IN     VARCHAR2
                             , p_org_id            IN     NUMBER
                             , p_customer_id       IN     NUMBER
                             , p_vendor_id         IN     NUMBER
                             , p_corredor_id       IN     NUMBER
                             , p_pendiente_flag    IN     VARCHAR2
                             , p_documento_interno IN     VARCHAR2
                             , p_moneda_funcional  IN     VARCHAR2
                             , p_conversion_type   IN     VARCHAR2
                             , p_site              IN     VARCHAR2
                             , x_saldo_acuerdos    OUT    NUMBER
                             , x_errmsg            OUT    VARCHAR2
                             ) RETURN BOOLEAN ;


END;
/
