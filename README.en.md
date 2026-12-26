🇧🇷 [Ler esta documentação em Português](README.md)

# Musical Repertoire Relational Database (PostgreSQL · 3NF)

Original **Relational Data Modeling, 3NF Normalization, and Linux Migration Automation** project built to solve a real workflow need from my practice as a musician, music educator, and music therapist.

---

## 🎯 The Real-World Problem
I previously managed a personal repertoire of **414 songs** inside a single **Notion** table containing artists, musical genres/styles, energy levels (`1` to `6`), instruments/harmonica tunings (e.g., *Harmonica in D + acoustic guitar*, *Piano*), stage notes, and chord sheets.

In a flat spreadsheet structure, several columns violated **First Normal Form (1NF atomicity)**:
- A single song often had **multiple artists/composers** in one cell (`"Paulinho Moska, Zélia Duncan"`).
- A single song belonged to **multiple styles** (`"MPB, Pop, Rock"`).
- Querying live show setlists filtered by **energy curve**, **genre**, or **harmonica key** (to minimize instrument swaps on stage) was slow and error-prone.

---

## 🏗️ Architecture & Relational Data Model (1NF, 2NF, and 3NF)

To properly model **Many-to-Many ($N:M$)** relationships with strict referential integrity, I designed **`db_musical_repertoire`** in **PostgreSQL 16** with **7 tables** (4 core entities and 3 associative junction tables), composite `UNIQUE` constraints, and reverse-lookup foreign key indexes:

```mermaid
erDiagram
    tbl_artists ||--o{ tbl_song_artists : "composes / performs"
    tbl_songs ||--o{ tbl_song_artists : "credits"
    tbl_styles ||--o{ tbl_song_styles : "classifies"
    tbl_songs ||--o{ tbl_song_styles : "tagged with"
    tbl_events ||--o{ tbl_event_songs : "includes in setlist"
    tbl_songs ||--o{ tbl_event_songs : "played at"

    tbl_artists {
        int id PK
        varchar name_artist UK
        varchar decade_work
        varchar country_origin
    }
    tbl_styles {
        int id PK
        varchar name_style UK
    }
    tbl_songs {
        int id PK
        varchar title
        int energy_level "1 to 6"
        boolean well_known
        varchar instruments_used
        text lyrics_chords
        varchar file_path
        text notes
    }
    tbl_events {
        int id PK
        varchar name_event
        varchar venue_event
        date date_event
        text notes
    }
    tbl_song_artists {
        int id PK
        int song_id FK
        int artist_id FK
    }
    tbl_song_styles {
        int id PK
        int song_id FK
        int style_id FK
    }
    tbl_event_songs {
        int id PK
        int event_id FK
        int song_id FK
        int setlist_position
        varchar feat
    }
```

### Key Schema Highlights
- **Domain integrity (`CHECK`):** `energy_level BETWEEN 1 AND 6` and `setlist_position >= 1`.
- **Duplicate prevention on $N:M$ junction tables:** composite constraints `uq_song_artist (song_id, artist_id)`, `uq_song_style (song_id, style_id)`, `uq_event_song (event_id, song_id)`, and `uq_event_position (event_id, setlist_position)`.
- **Reverse-join performance:** explicit indexes `idx_song_artists_artist_id`, `idx_song_styles_style_id`, and `idx_event_songs_song_id`.
- **Clean multi-artist reporting:** `STRING_AGG(DISTINCT ...)` consolidates multiple artists into a single row per song without row duplication.

---

## 📂 Repository Structure

```text
meu-repertorio-musical/
├── db_scripts/
│   ├── tables/
│   │   └── 001_create_repertoire_tables.sql      # Complete DDL (3NF, FKs, constraints, indexes)
│   ├── seeds/
│   │   ├── 001_seed_artists.sql                  # Extracted catalog (199 unique artists)
│   │   ├── 002_seed_styles.sql                   # Extracted catalog (33 unique styles)
│   │   └── 001_seed_initial_songs.sql            # Public demo seed (copyright-safe sample)
│   ├── queries/
│   │   ├── 001_select_songs_by_style.sql         # Genre filtering with JOIN & STRING_AGG
│   │   └── 002_setlist_planning_analytics.sql    # Analytical queries for energy, instruments & setlists
│   └── run_migrations.sh                         # Automated Bash migration runner (Linux)
├── prompts/                                      # Prompt engineering specifications used (PT/EN)
├── .env.example                                  # Local environment variable template
└── .gitignore                                    # Protects credentials and copyrighted lyrics
```

> **Copyright & Data Governance Note:** local files `003_seed_songs.sql` (containing full lyrics and chord sheets for the 414 Notion-exported songs) and `004_seed_song_relationships.sql` are kept **strictly local** via `.gitignore`. `run_migrations.sh` automatically adapts: locally it loads the full 414-song dataset; on public clones it loads the artist/style catalogs alongside the copyright-safe demo seed `001_seed_initial_songs.sql`.

---

## 📸 Execution Evidence (414 songs in PostgreSQL)

![Relational query returning 414 songs in pgAdmin 4](screenshots/01-pgadmin-414-songs-query.png)

---

## 🚀 Running Locally (Linux + PostgreSQL)

### 1. Prerequisites
- **PostgreSQL 14+** running locally (`psql` CLI available)
- Bash (Linux / macOS)

### 2. Create the empty database
```bash
sudo -u postgres psql -c "CREATE DATABASE db_musical_repertoire;"
```

### 3. Configure environment (optional) & run automated migrations
```bash
cp .env.example .env
# Edit .env with your local PostgreSQL user/password (or let the script prompt interactively)

chmod +x db_scripts/run_migrations.sh
./db_scripts/run_migrations.sh
```

### 4. Run analytical queries
```bash
psql -h 127.0.0.1 -U postgres -d db_musical_repertoire -f db_scripts/queries/001_select_songs_by_style.sql
psql -h 127.0.0.1 -U postgres -d db_musical_repertoire -f db_scripts/queries/002_setlist_planning_analytics.sql
```

---

## 🛠️ Tech Stack
- **PostgreSQL 16** & **pgAdmin 4** (Linux Mint)
- **SQL (DDL, DML, DQL):** `JOIN`, `STRING_AGG`, `Window Functions`, `ON CONFLICT`, `CHECK`, indexes
- **Bash Scripting** (`run_migrations.sh` with `ON_ERROR_STOP=1` and safe credential handling)
- **Python** (initial ETL parsing from Notion's exported CSV + Markdown files)
- **Prompt Engineering** applied to database architecture (documented in `prompts/`)
