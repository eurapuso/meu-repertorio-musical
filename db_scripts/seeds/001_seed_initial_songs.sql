BEGIN;

-- 1. Insert Artists
INSERT INTO tbl_artists (name_artist, decade_work, country_origin)
VALUES 
    ('Paulinho Moska', '1990s', 'Brazil'),
    ('Zélia Duncan', '1990s', 'Brazil')
ON CONFLICT (name_artist) DO UPDATE
    SET decade_work = EXCLUDED.decade_work,
        country_origin = EXCLUDED.country_origin;

-- 2. Insert Styles
INSERT INTO tbl_styles (name_style)
VALUES 
    ('MPB'),
    ('Pop'),
    ('Rock')
ON CONFLICT (name_style) DO NOTHING;

-- 3. Insert Song
INSERT INTO tbl_songs (
    title, 
    energy_level, 
    well_known, 
    instruments_used, 
    lyrics_chords, 
    file_path, 
    notes
)
VALUES (
    'Carne e Osso',
    4,
    TRUE,
    'Acoustic guitar, Cajón',
    E'[Intro] G  D/F#  Em7  C9\n[Verso] (Letra completa omitida na amostra pública por direitos autorais)',
    '/repertoire/sheets/carne_e_osso.pdf',
    'Capo on 2nd fret for acoustic arrangement. Watch dynamics on the bridge.'
);

-- 4. Link Song to TWO Artists (Paulinho Moska & Zélia Duncan)
INSERT INTO tbl_song_artists (song_id, artist_id)
SELECT 
    s.id, 
    a.id
FROM tbl_songs s
CROSS JOIN tbl_artists a
WHERE s.title = 'Carne e Osso'
  AND a.name_artist IN ('Paulinho Moska', 'Zélia Duncan');

-- 5. Link Song to THREE Styles (MPB, Pop, Rock)
INSERT INTO tbl_song_styles (song_id, style_id)
SELECT 
    s.id, 
    st.id
FROM tbl_songs s
CROSS JOIN tbl_styles st
WHERE s.title = 'Carne e Osso'
  AND st.name_style IN ('MPB', 'Pop', 'Rock');

-- 6. Insert a Live Performance Event
INSERT INTO tbl_events (name_event, venue_event, date_event, notes)
VALUES (
    'Noite Acústica Brasileira',
    'Teatro Paiol',
    '2026-11-20',
    'Full house acoustic session, 90-minute set.'
);

-- 7. Add Song to the Event Setlist with a Special Guest ('feat')
INSERT INTO tbl_event_songs (event_id, song_id, setlist_position, feat)
VALUES (
    (SELECT id FROM tbl_events WHERE name_event = 'Noite Acústica Brasileira' AND date_event = '2026-11-20'),
    (SELECT id FROM tbl_songs WHERE title = 'Carne e Osso'),
    3,
    'Pedro Luís (Percussion & Vocals)'
);

COMMIT;