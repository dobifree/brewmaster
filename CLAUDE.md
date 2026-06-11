# brewmaster — guía para Claude Code

SaaS de venta de cerveza artesanal personalizada (multi-rol admin/cliente) con un
**maestro cervecero IA** que explica en tiempo real cómo cada ingrediente afecta el
sabor, cuerpo y carácter de la cerveza del cliente.

## Stack
- Ruby 4.0 / Rails 8.1
- PostgreSQL **vía Docker** (`docker-compose.yml`) — no hay Postgres local.
- Hotwire (Turbo Streams + Stimulus), ViewComponent, Tailwind CSS v4.
- Devise (auth + roles), Solid Queue/Cache/Cable (sin Redis).
- gem `anthropic` (SDK oficial de Claude) — modelo del chat: `claude-sonnet-4-6`.

## Arranque
```bash
docker compose up -d        # Postgres (esperar healthcheck)
bin/rails db:prepare        # crea/migra todas las DBs (primary/cache/queue/cable)
bin/rails db:seed           # admin root@root.com / root + 20 ingredientes
bin/dev                     # web + tailwind watch + jobs (Solid Queue)
```
La API key de Anthropic se lee de `Rails.application.credentials.dig(:anthropic, :api_key)`
con fallback a `ENV["ANTHROPIC_API_KEY"]`. Sin key, el chat degrada con un aviso (no rompe).

**Configurar la key en desarrollo:** pega tu key en el archivo `.env` (ya en `.gitignore`):
`ANTHROPIC_API_KEY=sk-ant-...`. `bin/dev` la carga vía foreman en todos los procesos
(incluido `bin/jobs`, donde corre el streaming del chat). Reinicia `bin/dev` tras editarla.
Alternativa para producción: `bin/rails credentials:edit` con `anthropic: { api_key: ... }`.

**Motor de IA (selección automática)** en `StreamAssistantReplyJob`:
1. Si hay `ANTHROPIC_API_KEY` → Claude (`claude-sonnet-4-6`).
2. Si no → **Ollama local gratis** (`OllamaChatStreamer`, default `llama3.2`).
3. Si tampoco → muestra aviso.

Levantar Ollama (gratis, offline, vía Docker):
```bash
docker compose up -d ollama
docker exec brewmaster_ollama ollama pull llama3.2   # ~2 GB, una sola vez
```
Override opcional: `OLLAMA_URL` / `OLLAMA_MODEL` en `.env`.

## Comandos
- Tests: `bundle exec rspec`
- Seguridad: `bundle exec brakeman` · `bundle exec bundler-audit`
- Consola: `bin/rails console`

## Convenciones
- **PK/FK en UUID** en todos los modelos (`config/initializers/generators.rb`).
- Validaciones de **negocio en el modelo**, no en el controlador. Controladores delgados;
  lógica compleja en service objects (`app/services`).
- **Turbo Streams** para tiempo real (validación min/max de pedidos y chat IA). Sin polling.
- El chat IA corre en un **job de Solid Queue** (`bin/jobs`) que difunde Turbo Streams vía
  **solid_cable** (pub/sub por Postgres) — por eso el cable NO es `async` (no cruzaría procesos).
- RSpec en cada módulo: model specs siempre; request specs en flujos.

## Modelos (dominio)
User · Ingredient · Recipe · RecipeIngredient · Order · OrderIngredient ·
Conversation · Message. `OrderIngredient.unit_cost_snapshot` congela el precio al pedir.
`estimated_cost` = Σ(`added_value` × `quantity`).

## Estado
Plan completo y milestones en `../PLAN_BREWMASTER.md`. M0 (scaffolding) hecho.
