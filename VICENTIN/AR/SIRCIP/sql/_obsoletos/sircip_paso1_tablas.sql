/* =====================================================================
   SIRCIP - Vicentin - PASO 1: Tablas de alicuotas y padron (BOLINF)
   Orden: paso0 (diagnostico) -> paso1 (este) -> paso2 (carga padron prueba)
   Correr con F5 en TOAD, en TAAA1I primero. Salida:
   D:\soporte_ebs\VICENTIN\AR\SIRCIP\salidas\sircip_paso1_tablas.txt
   Fuente: Disenos de Registros SIRCIP (COMARB) - nota (2) alicuotas A..X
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
SPOOL D:\soporte_ebs\VICENTIN\AR\SIRCIP\salidas\sircip_paso1_tablas.txt

PROMPT >>> 1. Tabla de alicuotas (letra -> %), con vigencia por si COMARB la cambia
CREATE TABLE bolinf.xx_sircip_alicuotas (
    letra          VARCHAR2(1)  NOT NULL,
    porcentaje     NUMBER(5,2)  NOT NULL,
    fecha_desde    DATE         NOT NULL,
    fecha_hasta    DATE,
    creation_date  DATE         DEFAULT SYSDATE NOT NULL,
    created_by     NUMBER       DEFAULT 6545 NOT NULL,
    CONSTRAINT xx_sircip_alicuotas_pk PRIMARY KEY (letra, fecha_desde)
);

PROMPT >>> 2. Carga de alicuotas vigentes desde 01/12/2026
INSERT INTO bolinf.xx_sircip_alicuotas (letra, porcentaje, fecha_desde)
SELECT letra, pct, TO_DATE('01/12/2026','DD/MM/YYYY') FROM (
          SELECT 'A' letra, 0.00 pct FROM dual
UNION ALL SELECT 'B', 0.01 FROM dual
UNION ALL SELECT 'C', 0.05 FROM dual
UNION ALL SELECT 'D', 0.10 FROM dual
UNION ALL SELECT 'E', 0.20 FROM dual
UNION ALL SELECT 'F', 0.30 FROM dual
UNION ALL SELECT 'G', 0.40 FROM dual
UNION ALL SELECT 'H', 0.50 FROM dual
UNION ALL SELECT 'I', 0.60 FROM dual
UNION ALL SELECT 'J', 0.70 FROM dual
UNION ALL SELECT 'K', 0.80 FROM dual
UNION ALL SELECT 'L', 1.00 FROM dual
UNION ALL SELECT 'M', 1.20 FROM dual
UNION ALL SELECT 'N', 1.40 FROM dual
UNION ALL SELECT 'O', 1.50 FROM dual
UNION ALL SELECT 'P', 1.60 FROM dual
UNION ALL SELECT 'Q', 1.80 FROM dual
UNION ALL SELECT 'R', 2.00 FROM dual
UNION ALL SELECT 'S', 2.50 FROM dual
UNION ALL SELECT 'T', 3.00 FROM dual
UNION ALL SELECT 'U', 3.50 FROM dual
UNION ALL SELECT 'V', 4.00 FROM dual
UNION ALL SELECT 'W', 4.50 FROM dual
UNION ALL SELECT 'X', 5.00 FROM dual)
WHERE NOT EXISTS (SELECT 1 FROM bolinf.xx_sircip_alicuotas);
COMMIT;

PROMPT >>> 3. Tabla padron mensual (diseno COMARB, 7 campos)
CREATE TABLE bolinf.xx_sircip_padron (
    periodo            VARCHAR2(6)   NOT NULL,   -- campo 1 aaaamm
    cuit               VARCHAR2(11)  NOT NULL,   -- campo 2
    razon_social       VARCHAR2(70),             -- campo 3
    jurisdiccion_sede  VARCHAR2(3),              -- campo 4
    crc                NUMBER(2)     NOT NULL,   -- campo 5 (va en DDJJ campo 2)
    letra              VARCHAR2(1)   NOT NULL,   -- campo 6
    campo7             VARCHAR2(25)  NOT NULL,   -- campo 7 (estado x jurisdiccion)
    archivo            VARCHAR2(200),
    creation_date      DATE          DEFAULT SYSDATE NOT NULL,
    created_by         NUMBER        DEFAULT 6545 NOT NULL,
    CONSTRAINT xx_sircip_padron_pk PRIMARY KEY (periodo, cuit)
);

PROMPT >>> 4. Funcion: estado del contribuyente en una jurisdiccion segun campo 7
PROMPT     Campo 7 tiene 25 posiciones: la 25 es el 0 fijo; 901 = pos 24, ..., 924 = pos 1
PROMPT     => posicion = 25 - (jurisdiccion - 900)
CREATE OR REPLACE FUNCTION bolinf.xx_sircip_estado_jur (
    p_campo7       IN VARCHAR2,
    p_jurisdiccion IN VARCHAR2
) RETURN VARCHAR2 DETERMINISTIC IS
    v_n NUMBER;
BEGIN
    v_n := TO_NUMBER(p_jurisdiccion) - 900;
    IF v_n NOT BETWEEN 1 AND 24 OR LENGTH(p_campo7) <> 25 THEN
        RETURN NULL;
    END IF;
    RETURN SUBSTR(p_campo7, 25 - v_n, 1);
EXCEPTION
    WHEN OTHERS THEN
        RETURN NULL;
END xx_sircip_estado_jur;
/
SHOW ERRORS

PROMPT >>> 5. Vista padron con % resuelto
CREATE OR REPLACE VIEW bolinf.xx_sircip_padron_v AS
SELECT p.periodo, p.cuit, p.razon_social, p.jurisdiccion_sede, p.crc, p.letra,
       a.porcentaje, p.campo7, p.archivo, p.creation_date
  FROM bolinf.xx_sircip_padron p, bolinf.xx_sircip_alicuotas a
 WHERE a.letra (+) = p.letra
   AND TO_DATE(p.periodo || '01', 'YYYYMMDD') >= a.fecha_desde (+)
   AND TO_DATE(p.periodo || '01', 'YYYYMMDD') <= NVL(a.fecha_hasta (+), TO_DATE('31/12/4712','DD/MM/YYYY'));

PROMPT >>> 6. Grants y sinonimos en APPS
GRANT ALL ON bolinf.xx_sircip_alicuotas TO apps;
GRANT ALL ON bolinf.xx_sircip_padron TO apps;
GRANT SELECT ON bolinf.xx_sircip_padron_v TO apps;
GRANT EXECUTE ON bolinf.xx_sircip_estado_jur TO apps;
CREATE OR REPLACE SYNONYM apps.xx_sircip_alicuotas FOR bolinf.xx_sircip_alicuotas;
CREATE OR REPLACE SYNONYM apps.xx_sircip_padron FOR bolinf.xx_sircip_padron;
CREATE OR REPLACE SYNONYM apps.xx_sircip_padron_v FOR bolinf.xx_sircip_padron_v;
CREATE OR REPLACE SYNONYM apps.xx_sircip_estado_jur FOR bolinf.xx_sircip_estado_jur;

PROMPT >>> 7. Validacion: objetos creados
SELECT owner, object_name, object_type, status
  FROM dba_objects
 WHERE object_name LIKE 'XX_SIRCIP%'
 ORDER BY owner, object_name;

PROMPT >>> 8. Validacion: alicuotas (deben ser 24, A=0.00 ... X=5.00)
SELECT letra, porcentaje, fecha_desde, fecha_hasta FROM bolinf.xx_sircip_alicuotas ORDER BY letra;

PROMPT >>> 9. Validacion funcion con el ejemplo de la guia (5214252222222225522522550)
PROMPT     Esperado: 901=5, 902=5, 903=2, 904=2, 905=5, 921=4, 922=1, 923=2, 924=5
SELECT 900 + LEVEL jur,
       bolinf.xx_sircip_estado_jur('5214252222222225522522550', TO_CHAR(900 + LEVEL)) estado
  FROM dual CONNECT BY LEVEL <= 24;

PROMPT ===== FIN =====
SPOOL OFF
