# Brewmaster

SaaS de venta de cerveza artesanal personalizada con un **maestro cervecero IA** que explica en tiempo real cómo cada ingrediente afecta el sabor, cuerpo y carácter de tu cerveza.

## Características

- **Multi-rol** (admin / cliente) con autenticación Devise
- **Builder de pedidos** con 4 modos: receta fija, desde cero, receta base personalizable, o propuesta por IA
- **Validación min/max en tiempo real** vía Turbo Streams (sin polling)
- **Chat con maestro cervecero IA** (Claude Sonnet 4.6) en streaming, con contexto del pedido actual
- **Panel admin**: CRUD de ingredientes y recetas, gestión de estados de pedido, dashboard de métricas
- **Historial del cliente**: mis pedidos, mis recetas, mis conversaciones con la IA

## Stack

- Ruby 4.0 / Rails 8.1
- PostgreSQL 17 (vía Docker)
- Hotwire (Turbo Streams + Stimulus) + ViewComponent + Tailwind CSS v4
- Devise · Solid Queue / Cache / Cable (sin Redis)
- gem `anthropic` — Claude `claude-sonnet-4-6`

## Requisitos

- Docker y Docker Compose
- Ruby 4.0 + Bundler
- Node 22

## Arranque rápido

```bash
# 1. Levantar la base de datos
docker compose up -d

# 2. Crear y migrar todas las bases (primary / cache / queue / cable)
bin/rails db:prepare

# 3. Cargar datos de prueba (admin + 20 ingredientes reales)
bin/rails db:seed

# 4. Iniciar servidor (Puma + Tailwind watch + Solid Queue)
bin/dev
```

Abre `http://localhost:3000`.  
Credenciales del admin semilla: `root@root.com` / `root`

## Configurar la API key de Claude (opcional)

Sin key el chat muestra un aviso pero el resto de la app funciona con normalidad.

**Desarrollo** — agrega tu key en `.env` (ya en `.gitignore`) y reinicia `bin/dev`:

```
ANTHROPIC_API_KEY=sk-ant-...
```

**Alternativa offline gratis** — Ollama corre automáticamente si no hay API key:

```bash
docker compose up -d ollama
docker exec brewmaster_ollama ollama pull llama3.2   # ~2 GB, una sola vez
```

**Producción** — usa Rails credentials:

```bash
bin/rails credentials:edit
# anthropic:
#   api_key: sk-ant-...
```

## Tests

```bash
bundle exec rspec
```

## Seguridad

```bash
bundle exec brakeman
bundle exec bundler-audit
```

## Flujo de la aplicación

1. El **admin** carga ingredientes (maltas, lúpulos, levaduras, adjuntos) y recetas públicas.
2. El **cliente** se registra, arma su pedido eligiendo ingredientes y cantidades dentro de los rangos permitidos — el costo estimado se actualiza en vivo.
3. Al enviar el pedido se crea una **conversación con el maestro cervecero IA**: Claude explica en streaming cómo cada ingrediente impacta el resultado final.
4. El **admin** confirma, pone en producción y marca la entrega desde su panel.

## Arquitectura destacada

- PKs en **UUID** en todos los modelos (`pgcrypto`)
- Chat IA sin polling: job en Solid Queue → streaming de Claude → `broadcast_append_to` por Solid Cable
- `unit_cost_snapshot` en `OrderIngredient` congela el precio al momento de pedir
- Controladores delgados; lógica de negocio en modelos y service objects (`app/services/`)
