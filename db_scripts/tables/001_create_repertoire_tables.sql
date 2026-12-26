-- ============================================================================
-- 1. PARENT ENTITIES (1NF, 2NF, 3NF Compliant)
-- ============================================================================

-- Artists Table
CREATE TABLE tbl_artists (
    id SERIAL PRIMARY KEY,
    name_artist VARCHAR(150) NOT NULL UNIQUE,
    decade_work VARCHAR(20),
    country_origin VARCHAR(100)
);

-- Music Styles/Genres Table
CREATE TABLE tbl_styles (
    id SERIAL PRIMARY KEY,
    name_style VARCHAR(100) NOT NULL UNIQUE
);

-- Songs Table
CREATE TABLE tbl_songs (
    id SERIAL PRIMARY KEY,
    title VARCHAR(200) NOT NULL,
    energy_level INT CHECK (energy_level BETWEEN 1 AND 6),
    well_known BOOLEAN NOT NULL DEFAULT FALSE,
    instruments_used VARCHAR(150),
    lyrics_chords TEXT,
    file_path VARCHAR(255),
    notes TEXT
);

-- Live Performances Table
CREATE TABLE tbl_events (
    id SERIAL PRIMARY KEY,
    name_event VARCHAR(150) NOT NULL,
    venue_event VARCHAR(150),
    date_event DATE NOT NULL,
    notes TEXT
);

-- ============================================================================
-- 2. ASSOCIATIVE (JUNCTION) TABLES FOR MANY-TO-MANY (N:M) RELATIONSHIPS
-- ============================================================================

-- Songs <-> Artists (N:M)
CREATE TABLE tbl_song_artists (
    id SERIAL PRIMARY KEY,
    song_id INT NOT NULL REFERENCES tbl_songs(id) ON DELETE CASCADE,
    artist_id INT NOT NULL REFERENCES tbl_artists(id) ON DELETE CASCADE,
    CONSTRAINT uq_song_artist UNIQUE (song_id, artist_id)
);

-- Songs <-> Styles (N:M)
CREATE TABLE tbl_song_styles (
    id SERIAL PRIMARY KEY,
    song_id INT NOT NULL REFERENCES tbl_songs(id) ON DELETE CASCADE,
    style_id INT NOT NULL REFERENCES tbl_styles(id) ON DELETE CASCADE,
    CONSTRAINT uq_song_style UNIQUE (song_id, style_id)
);

-- Events <-> Songs Setlist (N:M with payload attributes)
CREATE TABLE tbl_event_songs (
    id SERIAL PRIMARY KEY,
    event_id INT NOT NULL REFERENCES tbl_events(id) ON DELETE CASCADE,
    song_id INT NOT NULL REFERENCES tbl_songs(id) ON DELETE CASCADE,
    setlist_position INT NOT NULL CHECK (setlist_position >= 1),
    feat VARCHAR(150),
    CONSTRAINT uq_event_song UNIQUE (event_id, song_id),
    CONSTRAINT uq_event_position UNIQUE (event_id, setlist_position)
);

-- ============================================================================
-- 3. PERFORMANCE INDEXES ON FOREIGN KEYS
-- ============================================================================
-- PostgreSQL automatically indexes PRIMARY KEY and UNIQUE constraints,
-- so we index the second column of each composite pair for reverse lookups.

CREATE INDEX idx_song_artists_artist_id ON tbl_song_artists(artist_id);
CREATE INDEX idx_song_styles_style_id ON tbl_song_styles(style_id);
CREATE INDEX idx_event_songs_song_id ON tbl_event_songs(song_id);