/* =====================================================================
   *** VERSION PROD ***
   SIRCIP - Vicentin - PROD 28a: tabla de detalle del control Excel de la DDJJ
   *** Correr CONECTADO COMO BOLINF *** con F5 (el GRANT a APPS solo funciona como BOLINF).
   Re-ejecutable: el CREATE TABLE falla si ya existe (sin efecto).
   Salida: D:\soporte_ebs\VICENTIN\AR\SIRCIP\salidas\PROD\28a_objetos_control.txt
   Rollback: DROP TABLE bolinf.xx_sircip_ddjj_det;
   ===================================================================== */
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET LINESIZE 32767
SET PAGESIZE 50000
WHENEVER SQLERROR CONTINUE
SPOOL D:\soporte_ebs\VICENTIN\AR\SIRCIP\salidas\PROD\28a_objetos_control.txt

PROMPT >>> 1. Tabla BOLINF.XX_SIRCIP_DDJJ_DET (detalle por solicitud del concurrente de control)
CREATE TABLE bolinf.xx_sircip_ddjj_det (
    request_id              NUMBER        NOT NULL,
    linea_id                NUMBER        NOT NULL,
    periodo                 VARCHAR2(6),
    estado                  VARCHAR2(30),
    motivo                  VARCHAR2(2000),
    fecha                   DATE,
    tipo_trx                VARCHAR2(30),
    clase                   VARCHAR2(20),
    comprobante             VARCHAR2(30),
    letra                   VARCHAR2(10),
    pv                      VARCHAR2(30),
    numero                  VARCHAR2(30),
    cuit                    VARCHAR2(30),
    razon_social            VARCHAR2(360),
    nro_cliente             VARCHAR2(30),
    provincia_entrega       VARCHAR2(240),
    jurisdiccion            VARCHAR2(3),
    nombre_jurisdiccion     VARCHAR2(100),
    codigo_impuesto         VARCHAR2(50),
    tipo_registro           NUMBER,
    desc_tipo_registro      VARCHAR2(50),
    tipo_cbte_sircip        NUMBER,
    alicuota                NUMBER,
    moneda                  VARCHAR2(15),
    tipo_cambio             NUMBER,
    base_moneda_cbte        NUMBER,
    percibido_moneda_cbte   NUMBER,
    base_ars                NUMBER,
    percibido_ars           NUMBER,
    crc                     VARCHAR2(2),
    periodo_padron          VARCHAR2(6),
    factura_original        VARCHAR2(30),
    fecha_factura_original  DATE,
    busqueda_original       VARCHAR2(30),
    campo_15                VARCHAR2(30),
    cuenta_contable         VARCHAR2(500),
    linea_ddjj              VARCHAR2(2000),
    customer_trx_id         NUMBER,
    creation_date           DATE DEFAULT SYSDATE NOT NULL
);
CREATE INDEX bolinf.xx_sircip_ddjj_det_n1 ON bolinf.xx_sircip_ddjj_det (request_id);

PROMPT >>> 2. Grant a APPS (el paquete usa bolinf.xx_sircip_ddjj_det, sin sinonimo)
GRANT ALL ON bolinf.xx_sircip_ddjj_det TO apps;

PROMPT >>> 3. Validacion de objetos
SELECT owner, object_name, object_type, status
  FROM all_objects
 WHERE object_name IN ('XX_SIRCIP_DDJJ_DET', 'XX_SIRCIP_DDJJ_DET_N1')
 ORDER BY 1, 3;

PROMPT >>> 4. Paquete de salida XML que usa el reporte (XX_REPORTES_PKG.CursorToOutput)
SELECT owner, object_name, object_type, status
  FROM all_objects
 WHERE object_name = 'XX_REPORTES_PKG'
 ORDER BY 1, 3;
SELECT owner, package_name, object_name, argument_name, position, data_type, in_out
  FROM all_arguments
 WHERE package_name = 'XX_REPORTES_PKG'
   AND object_name = 'CURSORTOOUTPUT'
 ORDER BY owner, overload, position;

PROMPT ===== FIN =====
SPOOL OFF
