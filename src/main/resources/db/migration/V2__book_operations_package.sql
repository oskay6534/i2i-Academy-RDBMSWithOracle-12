CREATE OR REPLACE PACKAGE BOOK_OPERATIONS AS
    -- Raw string'i alır, XML döndürür
    FUNCTION GENERATE_XML(p_raw_string IN VARCHAR2) RETURN CLOB;

    -- Raw string'i alır, JSON döndürür
    FUNCTION GENERATE_JSON(p_raw_string IN VARCHAR2) RETURN CLOB;

    -- XML ve JSON'ı ayrıştırıp tablolara gömer
    PROCEDURE IMPORT_BOOKS(p_xml_data IN CLOB, p_json_data IN CLOB);

    -- Tüm kitapları explicit cursor ile dışarı verir
    PROCEDURE FETCH_ALL_BOOKS(p_cursor OUT SYS_REFCURSOR);
END BOOK_OPERATIONS;
/

-- ===================================================================
-- 2. PACKAGE BODY (İş Mantığı ve Algoritmalar)
-- ===================================================================
CREATE OR REPLACE PACKAGE BODY BOOK_OPERATIONS AS

    -- 1. XML Üreten Fonksiyon
    FUNCTION GENERATE_XML(p_raw_string IN VARCHAR2) RETURN CLOB IS
        v_xml CLOB;
BEGIN
        v_xml := '<books>';
FOR r IN (
            SELECT regexp_substr(p_raw_string, '[^;]+', 1, level) as book_row
            FROM dual
            CONNECT BY regexp_substr(p_raw_string, '[^;]+', 1, level) IS NOT NULL
        ) LOOP
            v_xml := v_xml || '<book>'
                   || '<author>' || htf.escape_sc(regexp_substr(r.book_row, '[^|]+', 1, 1)) || '</author>'
                   || '<publisher>' || htf.escape_sc(regexp_substr(r.book_row, '[^|]+', 1, 2)) || '</publisher>'
                   || '<title>' || htf.escape_sc(regexp_substr(r.book_row, '[^|]+', 1, 3)) || '</title>'
                   || '</book>';
END LOOP;
        v_xml := v_xml || '</books>';
RETURN v_xml;
END GENERATE_XML;

    -- 2. JSON Üreten Fonksiyon
    FUNCTION GENERATE_JSON(p_raw_string IN VARCHAR2) RETURN CLOB IS
        v_json CLOB;
        v_element VARCHAR2(4000);
BEGIN
        v_json := '[';
FOR r IN (
            SELECT regexp_substr(p_raw_string, '[^;]+', 1, level) as book_row
            FROM dual
            CONNECT BY regexp_substr(p_raw_string, '[^;]+', 1, level) IS NOT NULL
        ) LOOP
            v_element := '{"author":"' || regexp_substr(r.book_row, '[^|]+', 1, 1)
                      || '","publisher":"' || regexp_substr(r.book_row, '[^|]+', 1, 2)
                      || '","title":"' || regexp_substr(r.book_row, '[^|]+', 1, 3) || '"},';
            v_json := v_json || v_element;
END LOOP;
        v_json := rtrim(v_json, ',') || ']';
RETURN v_json;
END GENERATE_JSON;

    -- 3. XMLTABLE ile Pars Edip Veri Ekleyen ve Hata Yöneten Procedure
    PROCEDURE IMPORT_BOOKS(p_xml_data IN CLOB, p_json_data IN CLOB) IS
        v_author_id NUMBER;
        v_publisher_id NUMBER;
BEGIN
        IF p_xml_data IS NULL OR p_json_data IS NULL THEN
            RAISE_APPLICATION_ERROR(-20001, 'Input data cannot be null or empty!');
END IF;

FOR r_xml IN (
            SELECT xml_author, xml_publisher, xml_title
            FROM XMLTABLE('/books/book' PASSING XMLTYPE(p_xml_data)
                COLUMNS xml_author    VARCHAR2(255) PATH 'author',
                        xml_publisher VARCHAR2(255) PATH 'publisher',
                        xml_title     VARCHAR2(255) PATH 'title')
        ) LOOP

            -- Yazarı ekle veya mevcut id'yi al
BEGIN
SELECT id INTO v_author_id FROM AUTHORS WHERE name = r_xml.xml_author;
EXCEPTION WHEN NO_DATA_FOUND THEN
                INSERT INTO AUTHORS (name) VALUES (r_xml.xml_author) RETURNING id INTO v_author_id;
END;

            -- Yayınevini ekle veya mevcut id'yi al
BEGIN
SELECT id INTO v_publisher_id FROM PUBLISHERS WHERE name = r_xml.xml_publisher;
EXCEPTION WHEN NO_DATA_FOUND THEN
                INSERT INTO PUBLISHERS (name) VALUES (r_xml.xml_publisher) RETURNING id INTO v_publisher_id;
END;

            -- Kitabı ekle (Bütünlüğü koruyarak)
INSERT INTO BOOKS (title, author_id, publisher_id)
VALUES (r_xml.xml_title, v_author_id, v_publisher_id);

END LOOP;

        -- Her şey başarılıysa transaction'ı kapat
COMMIT;

EXCEPTION
        WHEN OTHERS THEN
            ROLLBACK; -- Herhangi bir patlamada tüm zinciri geri sar (Atomicity)
            RAISE_APPLICATION_ERROR(-20002, 'Import failed due to data integrity or format error: ' || SQLERRM);
END IMPORT_BOOKS;

    -- 4. Tüm Kitapları Dışarı Veren Explicit Cursor Metodu
    PROCEDURE FETCH_ALL_BOOKS(p_cursor OUT SYS_REFCURSOR) IS
BEGIN
OPEN p_cursor FOR
SELECT b.id, b.title, a.name AS author_name, p.name AS publisher_name
FROM BOOKS b
         JOIN AUTHORS a ON b.author_id = a.id
         JOIN PUBLISHERS p ON b.publisher_id = p.id;
END FETCH_ALL_BOOKS;

END BOOK_OPERATIONS;
/