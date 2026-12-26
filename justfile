# parts-inventory task runner — `just` lists recipes

# List available recipes
default:
    @just --list

# Run the capture app with reload (http://localhost:8000)
[group('run')]
dev:
    uv run uvicorn app.server:app --reload

# Regenerate exports/ in the data dir from inventory.db
[group('run')]
export:
    uv run parts-inventory export

# Run the test suite
[group('check')]
test *args:
    uv run pytest {{args}}

# Run the tests with a coverage report; fails below the threshold in pyproject.toml
[group('check')]
coverage:
    uv run pytest --cov --cov-report=term-missing

# Check lint and formatting with ruff; changes nothing
[group('check')]
lint:
    uv run ruff check .
    uv run ruff format --check .

# Apply ruff fixes and formatting
[group('check')]
format:
    uv run ruff check --fix .
    uv run ruff format .

# Type-check with ty
[group('check')]
typecheck:
    uv run ty check

# All gates CI runs: lint, format, types, tests
[group('check')]
check: lint typecheck coverage

# Install dependencies and git hooks
[group('project')]
setup:
    uv sync
    uv run pre-commit install --hook-type pre-commit --hook-type commit-msg

# Build the sdist and wheel
[group('project')]
build:
    uv build

# Remove caches and build output; keeps .venv
[group('project')]
clean:
    rm -rf dist .pytest_cache .ruff_cache .coverage
