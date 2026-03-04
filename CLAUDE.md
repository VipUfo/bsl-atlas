# CLAUDE.md — BSL Atlas

## Project overview

MCP-сервер для поиска и анализа кодовой базы 1С:Предприятие. Двухслойная архитектура:
- **Structural layer** (SQLite + FTS5) — мгновенный поиск, без эмбеддингов
- **Semantic layer** (ChromaDB) — векторный семантический поиск

Два режима: `fast` (SQLite only) и `full` (SQLite + ChromaDB).

## Tech stack

- Python 3.11+, `fastmcp`, `chromadb`, `langchain`, `uvicorn`
- tree-sitter для AST-парсинга BSL (компилируется в `bsl.so`)
- SQLite FTS5 для структурного поиска
- Docker multi-stage build

## Project structure

```
src/
  main.py              # FastMCP app, MCP tools, HTTP endpoints, lifespan
  config.py            # @dataclass Config, env-based, validate()
  indexer/
    embeddings.py      # EmbeddingProvider protocol + 7 реализаций
    vector_indexer.py   # ChromaDB indexing (3 коллекции: metadata, code, help)
    file_tracker.py     # SHA-256 change detection
  parsers/
    code.py            # BSL parser (regex fallback)
    tree_sitter_parser.py  # AST parser (primary)
    metadata_xml.py    # XML metadata parser
    metadata.py        # TXT metadata
    help.py            # HTML docs → markdown
  storage/
    models.py          # Dataclass models (BSLFunction, MetadataObject, etc.)
    sqlite_store.py    # SQLite structural index + FTS5
  search/
    hybrid.py          # Fulltext + vector hybrid search
    code_grep.py       # Pattern search with AST context
tests/                 # pytest + pytest-asyncio
```

## Commands

```bash
# Install
pip install -e ".[dev]"

# Run server
python -m src.main

# Tests
pytest tests/

# Lint
ruff check src/ tests/
black --check src/ tests/

# Format
black src/ tests/

# Docker
docker compose up -d
docker compose logs -f bsl-atlas
```

## Code conventions

- **Line length**: 100 chars (ruff + black)
- **Target**: Python 3.11 (`py311`)
- **Ruff rules**: E, F, I, N, W (ignore E501)
- **Type hints**: Use `X | None` syntax (not `Optional[X]`), `list[X]` (not `List[X]`)
- **Models**: `@dataclass` (stdlib), NOT pydantic
- **Imports**: relative within `src/` package (`from .config import config`)
- **Docstrings**: triple-quoted, Args/Returns sections for public API
- **Logging**: `logging.getLogger(__name__)`, INFO level by default
- **Config**: environment variables via `python-dotenv`, all in `config.py` dataclass
- **Error handling**: return `{"error": "..."}` dicts from MCP tools, don't raise
- **Tests**: `asyncio_mode = "auto"`, function-style tests (`def test_xxx()`)
- **Commit messages**: prefix with `feat:`, `fix:`, `docs:`, `test:`, `ci:`, `sync:`

## Architecture patterns

- Global instances in `main.py` (`indexer`, `search`, `sqlite_store`) initialized in `init_services()`
- MCP tools are sync functions decorated with `@mcp.tool()`
- HTTP endpoints via `@mcp.custom_route()`
- Background indexing via `threading.Thread(daemon=True)`
- Embedding providers are swappable (indexing/search/reindex can use different providers)
- Parser fallback chain: tree-sitter AST → regex
- Search fallback chain: SQLite FTS5 → ChromaDB vector

## 1C/BSL domain context

- BSL = Built-in Scripting Language (русскоязычный язык 1С)
- Типы объектов: Справочник, Документ, Перечисление, РегистрСведений, РегистрНакопления
- Типы модулей: ObjectModule, ManagerModule, FormModule, CommonModule, RecordSetModule
- Кодировки исходников: UTF-8, CP1251, UTF-16 (auto-detect via chardet)
- Файлы кода: `.bsl`, метаданные: `.xml`, документация: `.html`

## Key files for common tasks

- Adding a new MCP tool → `src/main.py`
- Adding a new embedding provider → `src/indexer/embeddings.py`
- Changing SQLite schema → `src/storage/sqlite_store.py`
- Adding a new parser → `src/parsers/`
- Modifying search logic → `src/search/hybrid.py`
- Adding a config option → `src/config.py` + `.env.example`

## CI/CD

- GitHub Actions: `.github/workflows/docker-publish.yml`
- Triggers: push to `master`, manual dispatch
- Builds: `linux/amd64` + `linux/arm64`
- Registry: Docker Hub (`armankudaibergenov/bsl-atlas`)
