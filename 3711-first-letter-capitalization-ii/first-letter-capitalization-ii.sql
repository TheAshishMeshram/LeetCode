WITH RECURSIVE words AS (
    SELECT 
        content_id, 
        content_text, 
        1 AS start_pos, 
        CASE 
            WHEN LOCATE(' ', content_text) = 0 THEN CHAR_LENGTH(content_text) + 1 
            ELSE LOCATE(' ', content_text) 
        END AS end_pos 
    FROM user_content 
    UNION ALL 
    SELECT 
        content_id, 
        content_text, 
        end_pos + 1, 
        CASE 
            WHEN LOCATE(' ', content_text, end_pos + 1) = 0 THEN CHAR_LENGTH(content_text) + 1 
            ELSE LOCATE(' ', content_text, end_pos + 1) 
        END 
    FROM words 
    WHERE end_pos <= CHAR_LENGTH(content_text) 
), 
word_parts AS (
    SELECT 
        content_id, 
        content_text, 
        start_pos, 
        SUBSTRING(content_text, start_pos, end_pos - start_pos) AS word 
    FROM words 
),
hyphen_split AS (
    SELECT 
        content_id,
        content_text,
        start_pos,
        word,
        1 AS h_start,
        CASE 
            WHEN LOCATE('-', word) = 0 THEN CHAR_LENGTH(word) + 1
            ELSE LOCATE('-', word)
        END AS h_end
    FROM word_parts
    WHERE word REGEXP '^[A-Za-z]+(-[A-Za-z]+)+$'
    UNION ALL
    SELECT 
        content_id,
        content_text,
        start_pos,
        word,
        h_end + 1,
        CASE 
            WHEN LOCATE('-', word, h_end + 1) = 0 THEN CHAR_LENGTH(word) + 1
            ELSE LOCATE('-', word, h_end + 1)
        END
    FROM hyphen_split
    WHERE h_end <= CHAR_LENGTH(word)
),
hyphen_converted AS (
    SELECT 
        content_id,
        content_text,
        start_pos,
        GROUP_CONCAT(
            CONCAT(
                UPPER(LEFT(SUBSTRING(word, h_start, h_end - h_start), 1)),
                LOWER(SUBSTRING(SUBSTRING(word, h_start, h_end - h_start), 2))
            )
            ORDER BY h_start SEPARATOR '-'
        ) AS converted_word
    FROM hyphen_split
    GROUP BY content_id, content_text, start_pos
),
converted AS (
    SELECT 
        wp.content_id,
        wp.content_text,
        wp.start_pos,
        CASE 
            WHEN hc.converted_word IS NOT NULL THEN hc.converted_word
            WHEN wp.word REGEXP '^[A-Za-z]' THEN CONCAT(
                UPPER(LEFT(wp.word, 1)),
                LOWER(SUBSTRING(wp.word, 2))
            )
            ELSE wp.word
        END AS converted_word
    FROM word_parts wp
    LEFT JOIN hyphen_converted hc
        ON wp.content_id = hc.content_id 
        AND wp.start_pos = hc.start_pos
)
SELECT 
    content_id, 
    content_text AS original_text, 
    GROUP_CONCAT(converted_word ORDER BY start_pos SEPARATOR ' ') AS converted_text 
FROM converted 
GROUP BY content_id, content_text 
ORDER BY content_id;
