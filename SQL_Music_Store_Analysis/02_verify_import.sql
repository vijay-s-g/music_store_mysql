-- ============================================
-- Step 2: Verify data imported correctly
-- Run this after importing all 11 CSVs
-- ============================================

USE music_store;

SELECT 'artist' AS table_name, COUNT(*) AS row_count FROM artist
UNION ALL
SELECT 'genre', COUNT(*) FROM genre
UNION ALL
SELECT 'media_type', COUNT(*) FROM media_type
UNION ALL
SELECT 'playlist', COUNT(*) FROM playlist
UNION ALL
SELECT 'album', COUNT(*) FROM album
UNION ALL
SELECT 'employee', COUNT(*) FROM employee
UNION ALL
SELECT 'track', COUNT(*) FROM track
UNION ALL
SELECT 'customer', COUNT(*) FROM customer
UNION ALL
SELECT 'playlist_track', COUNT(*) FROM playlist_track
UNION ALL
SELECT 'invoice', COUNT(*) FROM invoice
UNION ALL
SELECT 'invoice_line', COUNT(*) FROM invoice_line;

-- Expected (standard Chinook-style dataset) row counts are roughly:
-- artist ~275, album ~347, track ~3503, genre ~25, media_type ~5,
-- playlist ~18, playlist_track ~8715, customer ~59, employee ~8,
-- invoice ~412, invoice_line ~2240
-- (Your exact numbers may differ slightly depending on the CSV version you have.)

-- Quick sanity check: peek at a few rows from key tables
SELECT * FROM track LIMIT 5;
SELECT * FROM invoice LIMIT 5;
SELECT * FROM customer LIMIT 5;
