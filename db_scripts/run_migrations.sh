#!/bin/bash
set -e
# ==============================================================================
# Script de Migração Automatizada do Banco de Repertório Musical (Linux)
# Executa DDL (3NF) e carga das seeds no PostgreSQL sem expor credenciais
# ==============================================================================

BASE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$BASE_DIR/.." && pwd)"

# Carrega variáveis locais de .env, se existir (ignorado pelo Git)
if [ -f "$PROJECT_ROOT/.env" ]; then
    set -a
    # shellcheck disable=SC1091
    source "$PROJECT_ROOT/.env"
    set +a
fi

DB_NAME="${DB_NAME:-db_musical_repertoire}"
DB_USER="${DB_USER:-postgres}"
DB_HOST="${DB_HOST:-127.0.0.1}"
DB_PORT="${DB_PORT:-5432}"

if [ -z "${PGPASSWORD:-}" ]; then
    read -r -s -p "🔑 Digite a senha do PostgreSQL para o usuário '$DB_USER': " PGPASSWORD
    echo ""
    export PGPASSWORD
fi

echo "🚀 Iniciando a migração do banco de dados: $DB_NAME ($DB_HOST:$DB_PORT)..."

echo "1/3 Criando estrutura de tabelas (3NF) e índices..."
psql -v ON_ERROR_STOP=1 -h "$DB_HOST" -p "$DB_PORT" -U "$DB_USER" -d "$DB_NAME" \
    -f "$BASE_DIR/tables/001_create_repertoire_tables.sql"

if [ -f "$BASE_DIR/seeds/003_seed_songs.sql" ] && [ -f "$BASE_DIR/seeds/004_seed_song_relationships.sql" ]; then
    echo "2/3 Inserindo catálogos completos (199 artistas e 33 estilos)..."
    psql -v ON_ERROR_STOP=1 -h "$DB_HOST" -p "$DB_PORT" -U "$DB_USER" -d "$DB_NAME" \
        -f "$BASE_DIR/seeds/001_seed_artists.sql"
    psql -v ON_ERROR_STOP=1 -h "$DB_HOST" -p "$DB_PORT" -U "$DB_USER" -d "$DB_NAME" \
        -f "$BASE_DIR/seeds/002_seed_styles.sql"

    echo "3/3 Inserindo acervo local completo (414 músicas e relacionamentos N:N)..."
    psql -v ON_ERROR_STOP=1 -h "$DB_HOST" -p "$DB_PORT" -U "$DB_USER" -d "$DB_NAME" \
        -f "$BASE_DIR/seeds/003_seed_songs.sql"
    psql -v ON_ERROR_STOP=1 -h "$DB_HOST" -p "$DB_PORT" -U "$DB_USER" -d "$DB_NAME" \
        -f "$BASE_DIR/seeds/004_seed_song_relationships.sql"
else
    echo "2/3 Seeds completas privadas não encontradas (proteção de direitos autorais)."
    echo "3/3 Carregando catálogos e amostra pública de demonstração..."
    psql -v ON_ERROR_STOP=1 -h "$DB_HOST" -p "$DB_PORT" -U "$DB_USER" -d "$DB_NAME" \
        -f "$BASE_DIR/seeds/001_seed_artists.sql"
    psql -v ON_ERROR_STOP=1 -h "$DB_HOST" -p "$DB_PORT" -U "$DB_USER" -d "$DB_NAME" \
        -f "$BASE_DIR/seeds/002_seed_styles.sql"
    psql -v ON_ERROR_STOP=1 -h "$DB_HOST" -p "$DB_PORT" -U "$DB_USER" -d "$DB_NAME" \
        -f "$BASE_DIR/seeds/001_seed_initial_songs.sql"
fi

echo "✅ Migração concluída com sucesso!"
