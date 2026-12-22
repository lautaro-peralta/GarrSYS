# GarrSYS · The Garrison System

A full-stack sales management system set in the Birmingham of *Peaky Blinders*.
It runs the Shelby family's business: products (some of them illegal), stock,
sales, distributors, territories, and the bribes that keep the authorities quiet.

**[Live demo](https://garrsys.vercel.app)** · [API docs](https://tgs-backend-u5xz.onrender.com/api-docs) ·
[Backend](https://github.com/lautaro-peralta/tgs-backend) ·
[Frontend](https://github.com/lautaro-peralta/tgs-frontend)

> The API runs on Render's free plan, and a cron job pings it so it doesn't go to sleep.

![Sales screen with revenue, monthly chart and the list of sales](docs/screenshots/sales.webp)

| Bribes | Sales forecast |
|---|---|
| ![Bribes by authority, paid and pending](docs/screenshots/bribes.webp) | ![Linear regression over past sales, with a six-month projection](docs/screenshots/forecast.webp) |

## What it does

- **Sales as a single transaction.** Stock is locked while a sale is being made,
  so two buyers can't take the last unit. If one product runs out, nothing is sold.
- **Business rules with consequences.** Selling an illegal product creates a
  bribe for an authority of that zone, with a commission that depends on rank.
- **Five roles** (admin, partner, distributor, client and authority), each with
  its own screens and data. Users request a role and an admin approves it.
- **Monthly reviews** with a sales forecast: linear regression, with a 95%
  prediction interval.
- **English and Spanish** interface.

## How it is built

```mermaid
flowchart LR
  U([Browser]) --> V["Angular 20<br/>Vercel"]
  V -- "/api" --> R["Express 5 · TypeScript<br/>Render"]
  R --> N[("PostgreSQL 16<br/>Neon")]
  R -.-> K[("Redis<br/>optional")]
```

| Part | Technologies |
|---|---|
| [Backend](https://github.com/lautaro-peralta/tgs-backend) | Node 22, TypeScript, Express 5, MikroORM, PostgreSQL, Zod, Swagger |
| [Frontend](https://github.com/lautaro-peralta/tgs-frontend) | Angular 20 with signals, RxJS, ECharts, ngx-translate, SCSS |
| This repository | Git submodules for both, Docker Compose for local databases, project documents |

Sessions use short-lived JWTs in HttpOnly cookies, with refresh tokens. Both
repositories run their tests in CI on every pull request.

## Run it locally

Use Node 24, Corepack and Docker. Run `corepack enable` to select the pinned pnpm version in each service.

```bash
git clone --recurse-submodules https://github.com/lautaro-peralta/garrsys.git
cd garrsys
make start                               # PostgreSQL and Redis

cd apps/backend
pnpm install --frozen-lockfile
cp .env.example .env.development         # then set JWT_SECRET
pnpm build && pnpm schema:create         # first run on an empty local database only
pnpm seed                                # sample data, once
pnpm start:dev                           # API on http://localhost:3000

# in another terminal
cd apps/frontend
pnpm install --frozen-lockfile --ignore-scripts
pnpm start                               # app on http://localhost:4200
```

For local development, log in as `thomas.shelby` with the sample password
`password123`. The evaluation seed generates credentials for a separate database.
There is a longer [guide in Spanish](docs/guia.md), with every sample user and
common problems.

## Known limits

- Screens load whole lists and filter them in the browser. That is fine for this
  amount of data, but not for tens of thousands of sales.
- The ORM synchronises the schema in development. Apply the SQL scripts listed
  in the [evaluation guide](docs/evaluacion.md) when updating a deployed database.

## Evaluation

See the [evaluation review](docs/evaluacion.md) for verification steps, outstanding
risks and privacy requirements. Use the [security policy](SECURITY.md) to report
findings or coordinate testing.

## Team

University project for *Software Development* at
[UTN Rosario](https://www.frro.utn.edu.ar/), Argentina, 2025.

| | Role |
|---|---|
| [Lautaro Peralta](https://github.com/lautaro-peralta) | Project lead · backend, database, infrastructure and deployment |
| [Tomás Splivalo](https://github.com/Tsplivalo) | Frontend and full-stack integration · [original frontend repository](https://github.com/Tsplivalo/TGS-Frontend) |
| [Luca Delprato](https://github.com/LucaDelpra) | Testing, QA and CI |

Project documents, in Spanish: [proposal and scope](docs/proposal.md) ·
[entity-relationship diagram](docs/The_Garrison_SYS-DER.png) ·
[meeting minutes](docs/minutas_reuniones).
