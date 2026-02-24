-- +=====================================================================+   
-- |    Copyright (c) 2005 Oracle Argentina, Buenos Aires                | 
-- |                         All rights reserved.                        |   
-- +=====================================================================+   
-- |FILENAME                                                             |
-- |    XXJLLDRIBSF.ctl                                                  |
-- |                                                                     |
-- |DESCRIPTION                                                          |
-- |   Control File para cargar la tabla XX_JL_AR_IBSF_INV_TEMP          |
-- |                                                                     |
-- | SOURCE CONTROL                                                      |
-- |    Version: $Revision: 1.4 $                                        |
-- |    Fecha  : $Date: 2026/02/24 13:00:00 $                            |
-- |                                                                     |
-- |HISTORY                                                              |
-- |      Date           Name                                 Description|
-- |----------  -------------  ------------------------------------------|
-- |24/01/2026  JARRESE        Se modifica para cargar el formato nuevo  |
-- |24/02/2026  NACHO          Fix compat SQL*Loader 10.1, WHEN clause   |
-- +=====================================================================+ 
OPTIONS (SKIP=1)
LOAD DATA
INFILE *
TRUNCATE

-- ==========================================================
-- PERCEPCIONES (P)  -> toma col 8 y col 10
-- ==========================================================
INTO TABLE XX_JL_AR_IBSF_CONT
TRAILING NULLCOLS
(
  REGIME            CONSTANT 'P',

  PUBLICATION_DATE  POSITION(1:8)     DATE "DDMMYYYY",
  START_DATE        POSITION(10:17)   DATE "DDMMYYYY",
  END_DATE          POSITION(19:26)   DATE "DDMMYYYY",
  CUIT              POSITION(28:38)   CHAR,
  CONTRIBUTOR_TYPE  POSITION(40:40)   CHAR,
  ADD_FLAG          POSITION(42:42)   CHAR,
  UPDATE_RATE_FLAG  POSITION(44:44)   CHAR,

  RATE              POSITION(46:50)
                    "to_number(replace(trim(:RATE),',','.'),'999999D999','NLS_NUMERIC_CHARACTERS=.,')",

  GROUP_NUMBER      POSITION(58:59)   CHAR,

  CREATION_DATE     SYSDATE
)
-- ==========================================================
-- RETENCIONES (R)  -> toma col 9 y col 11
-- ==========================================================
INTO TABLE XX_JL_AR_IBSF_CONT APPEND
TRAILING NULLCOLS
(
  REGIME            CONSTANT 'R',

  PUBLICATION_DATE  POSITION(1:8)     DATE "DDMMYYYY",
  START_DATE        POSITION(10:17)   DATE "DDMMYYYY",
  END_DATE          POSITION(19:26)   DATE "DDMMYYYY",
  CUIT              POSITION(28:38)   CHAR,
  CONTRIBUTOR_TYPE  POSITION(40:40)   CHAR,
  ADD_FLAG          POSITION(42:42)   CHAR,
  UPDATE_RATE_FLAG  POSITION(44:44)   CHAR,

  RATE              POSITION(52:56)
                    "to_number(replace(trim(:RATE),',','.'),'999999D999','NLS_NUMERIC_CHARACTERS=.,')",

  GROUP_NUMBER      POSITION(61:62)   CHAR,

  CREATION_DATE     SYSDATE
)