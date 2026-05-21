# folio-practice

A small Rails 8 sandbox modeling **hotel supplier invoicing** — built for Ruby/Rails interview prep. The stack: Rails 8.1 (Hotwire/Turbo + importmap), PostgreSQL 16, Redis 7, Sidekiq 8, all wired up with Docker Compose.

## Domain

- `Hotel` — properties that receive invoices
- `Supplier` — vendors (food/beverage, linens, maintenance, utilities, laundry, amenities)
- `Invoice belongs_to :hotel, :supplier`, `has_many :line_items, :payments`
- `LineItem` — money stored as `_cents`; tax stored as basis points (`1000 bps = 10%`)
- `Payment` — settles an invoice; an `after_save` callback flips the invoice to `paid` when fully covered

Sample background job: `MarkInvoicesOverdueJob` — flips unpaid invoices past `due_date` to status `overdue`. Trigger via the **Overdue** screen or `Invoice` `recent`/`paid`/`overdue`/`unpaid` scopes from the console.

## Run it

```sh
# 1. build the dev image (gems are baked in)
docker compose build

# 2. start backing services
docker compose up -d postgres redis

# 3. create db, run migrations, seed sample data
docker compose run --rm web bin/rails db:create db:migrate db:seed

# 4. start web + sidekiq
docker compose up -d web sidekiq

# 5. open the app
open http://localhost:3000
```

Ports (host-side):

| service  | host port | container port |
|----------|-----------|----------------|
| web      | 3000      | 3000           |
| postgres | 5432      | 5432           |
| redis    | 6379      | 6379           |

Useful URLs:

- `/` — hotels index (root)
- `/invoices` and `/invoices/overdue` — invoice browser
- `/sidekiq` — Sidekiq web UI

## Common commands

```sh
# Rails console
docker compose run --rm web bin/rails console

# Run tests
docker compose run --rm web bin/rails test

# Tail logs
docker compose logs -f web sidekiq

# Enqueue the overdue job from the console
docker compose run --rm web bin/rails runner 'MarkInvoicesOverdueJob.perform_later'

# Reset everything (DB + Redis + bundle cache)
docker compose down -v
```

## Layout

```
app/models/        Hotel, Supplier, Invoice, LineItem, Payment
app/controllers/   Hotels, Suppliers, Invoices, Payments
app/jobs/          MarkInvoicesOverdueJob (Sidekiq via ActiveJob)
config/initializers/sidekiq.rb   Redis URL wiring
config/routes.rb                 Sidekiq::Web mounted at /sidekiq
db/migrate/                      Schema for the 5 domain tables
db/seeds.rb                      4 hotels × 6 suppliers × ~30 invoices
docker-compose.yml               postgres + redis + web + sidekiq
Dockerfile.dev                   Dev image (separate from the production Dockerfile Rails generated)
```

## Things to play with for interview prep

- Add a `Refund` model nested under `Payment`, with the right `dependent:`/validation behavior
- Move `Invoice#recalculate_totals` into a service object and discuss tradeoffs
- Convert the `MarkInvoicesOverdueJob` to a scheduled cron via `sidekiq-cron`
- Add a `concerning :Money` block, swap to `money-rails`, or add a custom `MoneyAttribute` value object
- Add request/system tests for the invoice → payment → status-flip flow
- Build a `Supplier#balance_by_hotel` aggregation and watch the SQL
- Add a `monthly_summary` controller action that uses `group_by_month`
