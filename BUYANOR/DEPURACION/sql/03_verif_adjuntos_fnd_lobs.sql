-- =============================================================================
-- 03_verif_adjuntos_fnd_lobs.sql
-- Verificacion de integridad de adjuntos despues de la purga de FND_LOBS (solo lectura)
-- Motivo: el UPDATE de expiracion uso FND_DOCUMENTS_TL.MEDIA_ID. En R12 el vinculo
--         documento -> archivo esta en FND_DOCUMENTS.MEDIA_ID. Hay que confirmar que no
--         se hayan purgado adjuntos vigentes antes de compactar FND_LOBS.
-- Conectado como: APPS (o SYSTEM)
-- Salida: D:\soporte_ebs\BUYANOR\DEPURACION\salidas\03_verif_adjuntos_fnd_lobs.txt
-- =============================================================================
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET LINESIZE 250
SET PAGESIZE 5000
WHENEVER SQLERROR CONTINUE
SPOOL D:\soporte_ebs\BUYANOR\DEPURACION\salidas\03_verif_adjuntos_fnd_lobs.txt

PROMPT >>> 1. Donde esta MEDIA_ID: columnas en FND_DOCUMENTS y FND_DOCUMENTS_TL
SELECT table_name, column_name
FROM dba_tab_columns
WHERE owner = 'APPLSYS' AND table_name IN ('FND_DOCUMENTS','FND_DOCUMENTS_TL')
  AND column_name IN ('MEDIA_ID','FILE_NAME','DATATYPE_ID')
ORDER BY table_name, column_name;

PROMPT >>> 2. Cuantos documentos tienen MEDIA_ID informado en cada tabla (datatype 6 = archivo)
SELECT 'FND_DOCUMENTS'    tabla, COUNT(*) total_doc_archivo, COUNT(d.media_id) con_media_id
FROM applsys.fnd_documents d WHERE d.datatype_id = 6
UNION ALL
SELECT 'FND_DOCUMENTS_TL' tabla, COUNT(*), COUNT(t.media_id)
FROM applsys.fnd_documents d JOIN applsys.fnd_documents_tl t ON t.document_id = d.document_id
WHERE d.datatype_id = 6;

PROMPT >>> 3. Documentos tipo archivo cuyo archivo YA NO EXISTE en FND_LOBS (adjuntos rotos), por anio
SELECT EXTRACT(YEAR FROM d.creation_date) anio, COUNT(*) docs_sin_archivo
FROM applsys.fnd_documents d
WHERE d.datatype_id = 6
  AND d.media_id IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM applsys.fnd_lobs l WHERE l.file_id = d.media_id)
GROUP BY EXTRACT(YEAR FROM d.creation_date)
ORDER BY anio;

PROMPT >>> 4. Adjuntos rotos por entidad (a que transacciones estaban pegados)
SELECT fad.entity_name, COUNT(*) adjuntos_rotos,
       TO_CHAR(MIN(d.creation_date),'DD/MM/YYYY') desde, TO_CHAR(MAX(d.creation_date),'DD/MM/YYYY') hasta
FROM applsys.fnd_attached_documents fad
JOIN applsys.fnd_documents d ON d.document_id = fad.document_id
WHERE d.datatype_id = 6
  AND d.media_id IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM applsys.fnd_lobs l WHERE l.file_id = d.media_id)
GROUP BY fad.entity_name
ORDER BY adjuntos_rotos DESC;

PROMPT >>> 5. Archivos FNDATTCH marcados como expirados que todavia no se purgaron (aun recuperables)
SELECT CASE WHEN EXISTS (SELECT 1 FROM applsys.fnd_documents d WHERE d.media_id = l.file_id)
            THEN 'VINCULADO A DOCUMENTO (NO DEBERIA PURGARSE)' ELSE 'HUERFANO REAL' END estado,
       COUNT(*) cant, ROUND(SUM(DBMS_LOB.GETLENGTH(l.file_data))/1024/1024/1024,2) gb
FROM applsys.fnd_lobs l
WHERE l.program_name = 'FNDATTCH' AND l.expiration_date IS NOT NULL
GROUP BY CASE WHEN EXISTS (SELECT 1 FROM applsys.fnd_documents d WHERE d.media_id = l.file_id)
              THEN 'VINCULADO A DOCUMENTO (NO DEBERIA PURGARSE)' ELSE 'HUERFANO REAL' END;

PROMPT >>> 6. Huerfanos reales que quedan en FND_LOBS (sin documento en FND_DOCUMENTS)
SELECT NVL(l.program_name,'(sin programa)') programa, COUNT(*) cant,
       ROUND(SUM(DBMS_LOB.GETLENGTH(l.file_data))/1024/1024/1024,2) gb
FROM applsys.fnd_lobs l
WHERE NOT EXISTS (SELECT 1 FROM applsys.fnd_documents d WHERE d.media_id = l.file_id)
GROUP BY NVL(l.program_name,'(sin programa)')
ORDER BY gb DESC;

PROMPT ===== FIN =====
SPOOL OFF
