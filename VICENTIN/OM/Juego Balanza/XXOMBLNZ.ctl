LOAD DATA 
INFILE *
APPEND INTO TABLE XX_OM_BALANZA_CAMIONES
WHEN (tipo_formulario = '1') AND (codigo_producto = '699')
(                                                     
 TIPO_FORMULARIO                 POSITION(1:1),
 CODIGO_PLANTA                   POSITION(2:3),
 CODIGO_PRODUCTO                 POSITION(4:6),
 NRO_REMITO_BALANZA              POSITION(19:30) "rtrim(substr(:NRO_REMITO_BALANZA,1,4))||'-'||rtrim(substr(:NRO_REMITO_BALANZA,5,8))",
 PESO_BRUTO                      POSITION(83:90),
 TARA                            POSITION(91:98),
 PESO_NETO                       POSITION(99:106),
 NRO_VIAJE                       POSITION(662:673) "ltrim(:NRO_VIAJE,'0')",
 LAST_UPDATED_BY                 CONSTANT "-1",
 CREATED_BY                      CONSTANT "-1",
 CREATION_DATE                   "SYSDATE",
 LAST_UPDATE_DATE                "SYSDATE",
 REQUEST_ID                      CONSTANT "-1",
 LAST_UPDATE_LOGIN               CONSTANT "-1",
 STATUS                          CONSTANT 'NEW',
 PATENTE_ACOPLADO                POSITION(53:61),
 PATENTE_CHASIS                  POSITION(62:69),
 TRANSPORTISTA                   POSITION(280:313),
 FECHA_BALANZA                   POSITION(237:244) "to_date(:FECHA_BALANZA,'YYYY/MM/DD')"
)
