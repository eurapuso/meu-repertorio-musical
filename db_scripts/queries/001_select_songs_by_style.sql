-- Option A: Direct JOIN to fetch all songs tagged with 'MPB'
SELECT 
    s.id AS song_id,
    s.title,
    s.energy_level,
    s.well_known,
    s.instruments_used,
    st.name_style AS matched_style
FROM tbl_songs s
INNER JOIN tbl_song_styles ss ON s.id = ss.song_id
INNER JOIN tbl_styles st ON ss.style_id = st.id
WHERE st.name_style = 'MPB'
ORDER BY s.title ASC;

-- Option B: Enriched query returning 'MPB' songs with all associated artists aggregated
SELECT 
    s.id AS song_id,
    s.title,
    STRING_AGG(DISTINCT a.name_artist, ', ' ORDER BY a.name_artist) AS artists,
    s.energy_level,
    s.well_known,
    s.instruments_used
FROM tbl_songs s
INNER JOIN tbl_song_styles ss ON s.id = ss.song_id
INNER JOIN tbl_styles st ON ss.style_id = st.id
LEFT JOIN tbl_song_artists sa ON s.id = sa.song_id
LEFT JOIN tbl_artists a ON sa.artist_id = a.id
WHERE st.name_style = 'MPB'
GROUP BY s.id, s.title, s.energy_level, s.well_known, s.instruments_used
ORDER BY s.title ASC;