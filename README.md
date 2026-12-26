🌎 [Read this documentation in English](README.en.md)

# Banco de Dados Relacional de Repertório Musical (PostgreSQL · 3NF)

Projeto autoral de **Modelagem de Dados Relacional, Normalização (3NF) e Automação de Migração em Linux**, desenvolvido a partir de uma necessidade real do meu trabalho como músico, educador musical e musicoterapeuta.

---

## 🎯 O Problema Real
Eu mantinha um acervo pessoal de **414 músicas** em uma tabela única no **Notion**, contendo artistas, estilos musicais, nível de energia (`1` a `6`), instrumentos/afinações de gaita (ex.: *Gaita D + violão*, *Piano*), anotações de palco e cifras.

Na planilha única, vários atributos violavam a **1ª Forma Normal (atomicidade)**:
- Uma mesma música podia ter **múltiplos artistas/compositores** na mesma célula (`"Paulinho Moska, Zélia Duncan"`).
- Uma mesma música podia pertencer a **múltiplos estilos** (`"MPB, Pop, Rock"`).
- Consultar rapidamente repertórios de show filtrando por **curva de energia**, **estilo** ou **afinação de gaita** (para evitar trocas desnecessárias de instrumento no palco) era lento e sujeito a inconsistências.

---

## 🏗️ Arquitetura e Modelagem Relacional (1NF, 2NF e 3NF)

Para resolver as dependências e relações **Muitos-para-Muitos ($N:N$)** com integridade referencial, modelei o banco **`db_musical_repertoire`** em **PostgreSQL 16** com **7 tabelas** (4 entidades principais e 3 tabelas associativas), `UNIQUE` constraints compostas e índices de busca reversa nas chaves estrangeiras:

```mermaid
erDiagram
    tbl_artists ||--o{ tbl_song_artists : "compoe / interpreta"
    tbl_songs ||--o{ tbl_song_artists : "possui"
    tbl_styles ||--o{ tbl_song_styles : "classifica"
    tbl_songs ||--o{ tbl_song_styles : "pertence a"
    tbl_events ||--o{ tbl_event_songs : "inclui no setlist"
    tbl_songs ||--o{ tbl_event_songs : "executada em"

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
        int energy_level "1 a 6"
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

### Diferenciais Técnicos do Schema
- **Integridade de domínio (`CHECK`):** `energy_level BETWEEN 1 AND 6` e `setlist_position >= 1`.
- **Prevenção de duplicidade em tabelas $N:N$:** constraints compostas `uq_song_artist (song_id, artist_id)`, `uq_song_style (song_id, style_id)`, `uq_event_song (event_id, song_id)` e `uq_event_position (event_id, setlist_position)`.
- **Performance em JOINs reversos:** índices explícitos `idx_song_artists_artist_id`, `idx_song_styles_style_id` e `idx_event_songs_song_id`.
- **Agregação limpa em consultas:** uso de `STRING_AGG(DISTINCT ...)` para consolidar múltiplos artistas em uma única linha por música nos relatórios.

---

## 📂 Estrutura do Repositório

```text
meu-repertorio-musical/
├── db_scripts/
│   ├── tables/
│   │   └── 001_create_repertoire_tables.sql      # DDL completo (3NF, FKs, constraints e índices)
│   ├── seeds/
│   │   ├── 001_seed_artists.sql                  # Catálogo real extraído (199 artistas únicos)
│   │   ├── 002_seed_styles.sql                   # Catálogo real extraído (33 estilos únicos)
│   │   └── 001_seed_initial_songs.sql            # Seed pública de demonstração (sem letras protegidas)
│   ├── queries/
│   │   ├── 001_select_songs_by_style.sql         # Consultas por estilo com JOIN e STRING_AGG
│   │   └── 002_setlist_planning_analytics.sql    # Queries analíticas de energia, instrumentos e setlist
│   └── run_migrations.sh                         # Automação de migração em Bash (Linux)
├── prompts/                                      # Engenharia de prompt usada no desenho do schema (PT/EN)
├── .env.example                                  # Modelo de variáveis de ambiente locais
└── .gitignore                                    # Proteção de credenciais e de letras com direitos autorais
```

> **Nota sobre Direitos Autorais e Governança de Dados:** os arquivos locais `003_seed_songs.sql` (contendo as letras e cifras completas das 414 músicas exportadas do Notion) e `004_seed_song_relationships.sql` são mantidos **apenas localmente** via `.gitignore`. O script `run_migrations.sh` detecta automaticamente o ambiente: localmente carrega o acervo completo; em clones públicos carrega os catálogos e a amostra de demonstração `001_seed_initial_songs.sql`.

---

## 📸 Evidência de Execução (414 músicas no PostgreSQL)

![Consulta relacional com 414 músicas no pgAdmin 4](screenshots/01-pgadmin-414-songs-query.png)

---

## 🚀 Como Executar Localmente (Linux + PostgreSQL)

### 1. Pré-requisitos
- **PostgreSQL 14+** ativo localmente (`psql` disponível no terminal)
- Bash (Linux / macOS)

### 2. Criar o banco vazio
```bash
sudo -u postgres psql -c "CREATE DATABASE db_musical_repertoire;"
```

### 3. Configurar variáveis (opcional) e rodar a migração automatizada
```bash
cp .env.example .env
# Edite o arquivo .env com seu usuário/senha local do PostgreSQL (ou deixe o script solicitar no terminal)

chmod +x db_scripts/run_migrations.sh
./db_scripts/run_migrations.sh
```

### 4. Testar as consultas analíticas
```bash
psql -h 127.0.0.1 -U postgres -d db_musical_repertoire -f db_scripts/queries/001_select_songs_by_style.sql
psql -h 127.0.0.1 -U postgres -d db_musical_repertoire -f db_scripts/queries/002_setlist_planning_analytics.sql
```

---

## 🛠️ Stack e Ferramentas Utilizadas
- **PostgreSQL 16** & **pgAdmin 4** (Linux Mint)
- **SQL (DDL, DML, DQL):** `JOIN`, `STRING_AGG`, `Window Functions`, `ON CONFLICT`, `CHECK` e índices
- **Bash Scripting** (`run_migrations.sh` com `ON_ERROR_STOP=1` e leitura segura de ambiente)
- **Python** (ingestão e normalização inicial do CSV + arquivos Markdown exportados do Notion)
- **Engenharia de Prompt** aplicada à arquitetura de dados (documentada em `prompts/`)
