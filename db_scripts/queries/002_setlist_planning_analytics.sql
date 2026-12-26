-- ============================================================================
-- Analytical Queries for Live Show & Setlist Planning
-- ============================================================================

-- 1. Filter repertoire by instrument / harmonica tuning and energy level
-- Useful on stage to group songs using the same harmonica key (e.g., 'Gaita D')
SELECT
    s.id AS song_id,
    s.title,
    STRING_AGG(DISTINCT a.name_artist, ', ' ORDER BY a.name_artist) AS artists,
    s.energy_level,
    s.well_known,
    s.instruments_used
FROM tbl_songs s
LEFT JOIN tbl_song_artists sa ON s.id = sa.song_id
LEFT JOIN tbl_artists a ON sa.artist_id = a.id
WHERE s.instruments_used ILIKE '%gaita%'
   OR s.instruments_used ILIKE '%guitar%'
GROUP BY s.id, s.title, s.energy_level, s.well_known, s.instruments_used
ORDER BY s.energy_level ASC, s.title ASC;

-- 2. Repertoire distribution by Energy Level (1 = calm/intimate to 6 = peak)
-- Helps balance the dynamics of a show from opening to finale
SELECT
    s.energy_level,
    COUNT(*) AS total_songs,
    SUM(CASE WHEN s.well_known THEN 1 ELSE 0 END) AS crowd_favorites,
    ROUND(100.0 * COUNT(*) / NULLIF(SUM(COUNT(*)) OVER (), 0), 1) AS pct_of_repertoire
FROM tbl_songs s
WHERE s.energy_level IS NOT NULL
GROUP BY s.energy_level
ORDER BY s.energy_level ASC;

-- 3. Complete Live Event Setlist ordered by execution position (with guests)
SELECT
    e.name_event,
    e.venue_event,
    e.date_event,
    es.setlist_position,
    s.title,
    STRING_AGG(DISTINCT a.name_artist, ', ' ORDER BY a.name_artist) AS artists,
    s.energy_level,
    s.instruments_used,
    COALESCE(es.feat, '—') AS special_guest
FROM tbl_events e
INNER JOIN tbl_event_songs es ON e.id = es.event_id
INNER JOIN tbl_songs s ON es.song_id = s.id
LEFT JOIN tbl_song_artists sa ON s.id = sa.song_id
LEFT JOIN tbl_artists a ON sa.artist_id = a.id
GROUP BY
    e.name_event,
    e.venue_event,
    e.date_event,
    es.setlist_position,
    s.title,
    s.energy_level,
    s.instruments_used,
    es.feat
ORDER BY e.date_event DESC, es.setlist_position ASC;
