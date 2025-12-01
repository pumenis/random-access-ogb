#!/usr/bin/env bash

DB="$HOME/.local/share/mybible/OGB.SQLite3"                   # path to your SQLite file

sqlite3 -json "$DB" <<'SQL' > counts.json
SELECT
  verses.book_number,
  long_name,
  chapter,
  COUNT(*) AS verse_count
FROM verses
  INNER JOIN books
    ON verses.book_number =books.book_number
GROUP BY verses.book_number, chapter
ORDER BY verses.book_number, chapter;
SQL


jq -r '
  "books:",
  ( group_by(.book_number)
    | .[] 
    |   "- id: \(. [0].book_number)"
      , "  name: \"\(. [0].long_name)\""
      , "  chapters:"
      , ( map(.verse_count) | .[] | "    - \(. )" )
  )
' counts.json > counts.yaml
