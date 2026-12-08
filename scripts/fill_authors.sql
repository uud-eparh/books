WITH expanded AS (
    SELECT b.id AS book_id, TRIM(unnest(b.authors)) AS author_name
    FROM books b
    WHERE b.authors IS NOT NULL
),
unique_authors AS (
    SELECT DISTINCT author_name
    FROM expanded
    WHERE author_name <> ''
),
inserted AS (
    INSERT INTO authors (name, display_name, books_count)
    SELECT author_name, author_name, 0
    FROM unique_authors
    ON CONFLICT (name) DO NOTHING
    RETURNING id, name
)
INSERT INTO book_authors (book_id, author_id)
SELECT e.book_id, a.id
FROM expanded e
JOIN authors a ON a.name = e.author_name
ON CONFLICT DO NOTHING;