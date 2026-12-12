# JUGOZ — full-stack Indian commerce marketplace

A custom-branded, responsive React/TypeScript storefront with a PostgreSQL commerce backend, server-rendered product pages, password and provider-backed OTP authentication, order/inventory lifecycle, back-office administration and an optional seller workspace. This is application source, not a hosted marketplace service. You own deployment, data, regulatory decisions and third-party service agreements.

## Implemented scope

- Searchable, typo-tolerant product catalogue; 22 seeded department trees in preview; product detail, variants, category/brand/price/rating/stock facets, sorting, comparisons, reviews/Q&A, wishlist, recommendations, collections, promotions, mobile/desktop navigation, SSR metadata/sitemap and configurable content.
- Customer accounts, hashed password authentication, one-time provider-delivered email or SMS verification/recovery, address book, consent, sessions, device logout, support tickets, notifications and privacy requests.
- Server-priced cart, taxes/shipping/coupons and transactional reservation; concurrent last-unit test; COD and Razorpay payment-intent/webhook/reconciliation/refund paths; order event history, shipment/return flows, tax invoices, labels and credit documents.
- Staff RBAC, audit log, dashboard/reports, customer/order/product/category/content/configuration, XLSX/CSV imports and exports, stock ledger/warehouse, seller onboarding/listing approval, encrypted PostgreSQL backups.
- PostgreSQL relational schema/migrations, local embedded PostgreSQL development option, email outbox, validated image uploads and optional S3-compatible media storage.

## Deliberate integration / launch gates

This source does **not** make an account, payment or shipment provider appear configured. No real provider credentials were supplied, and no live provider account, domain, compliance review, deployment, load test or disaster recovery restore was performed here. **Do not advertise the application as production-ready until the checklist in `docs/OPERATIONS.md` is signed off.** Email OTP was exercised against a private isolated SMTP test sink, not an external mail provider. SMS, Razorpay transaction/webhook and real refunds, Shiprocket booking/tracking, WhatsApp templates and a public HTTPS deployment have not been validated. Missing providers fail closed; there is no OTP or payment-success test bypass in production.

The included catalogue is an editable, preview-only merchandise fixture, not an authorized vendor catalogue or verified live inventory. The included lifestyle/product imagery needs seller-authorized replacements and image-rights review before commercial launch. Starter orders, customers and reviews are intentionally absent. Actual applicable GST, invoicing, consumer-protection, privacy, payments, SMS/DLT, WhatsApp template and returns requirements require review by the operator's qualified Indian compliance/tax advisers.

## Quick start (Node 20.19+, npm, network to npm registry)

From the repository root:

```sh
npm ci
npm run local
```

`npm run local` starts a developer-only PostgreSQL 17 instance bound to `127.0.0.1:5457`, creates random credentials in mode-0600 `.local/local.env`, applies the migration, seeds the opt-in catalogue, builds assets, and starts Express at port 3000. Open `http://localhost:3000`. Preview mode is explicitly **not** production-safe. It does not create a customer OTP, gateway, shipping label or provider credential. Keep `.local/`, `.env`, database files and backup keys private.

The first local developer setup key is written to `.local/preview-key.txt` with 24-hour expiry if no administrator exists. Open `/admin/setup` in the preview and use that key to create your personal administrator account, then remove the key file. This bootstrap exists **only** when `PREVIEW=true` outside production and has no effect after an admin has been created. Do not share or publish the key. Use a unique 14+ character staff password, separate from email/provider/database credentials.

Subsequent commands:

```sh
npm run db:local        # start local PostgreSQL in its own terminal if needed
npm run setup           # apply idempotent base schema; no sample commerce records
npm run admin -- staff@example.in    # create/reset a Super Admin; interactive password prompt
npm run build
npm start
```

`npm run setup -- --catalogue --preview-key` is permitted only with the local `PREVIEW=true` environment. It seeds 43 editable listings and merchandising records, and produces a bootstrap key only when no administrator exists. Never run catalogue seeding against a real store. Dev and database credentials are randomly created; they are not supplied in this repository.

To stop the local database, terminate its `npm run db:local` process. Local PostgreSQL data and developer credentials persist under `.local/`. To reset a **development-only** install, stop the server/database, back up anything you want to keep, then delete `.local/postgres` and `.local/local.env`, and run local setup again. Never apply this reset procedure to production.

## Validation

```sh
npm run check
npm test
npm run build
npm run test:flows
```

`test:flows` creates a fresh throwaway database under `.local`, binds its server to loopback and deletes the database on exit. For Chromium acceptance, supply an installed compatible Chromium binary:

```sh
CHROMIUM_BIN=/path/to/chromium BROWSER_TESTS=1 npm run test:flows
```

To test SMS/email delivery in a non-production setup with explicit isolated provider configuration, use the automated email sink included in this test suite; read `tests/email.ts` and `scripts/test-db.sh` first. Do not redirect real customer traffic to a test sink. `VOLUME_TESTS=1 npm run test:flows` also checks a 3,000-listing disposable catalogue. Benchmarks are local smoke measurements, not a capacity SLA. Never point these test commands at production.

## Deployment overview

1. Provision supported Node 20.19+ application hosting, managed PostgreSQL with TLS, persistent/managed media storage and encrypted offsite backups. Decide a job/worker strategy and CDN. Ensure only the app and required provider ingress can reach the database. Build/test from a clean checkout with `npm ci`, `npm run check`, `npm test`, `npm run build`.
2. Configure a real DNS name and end-to-end TLS. Configure reverse-proxy trusted-hop count correctly; run `node` behind a trusted TLS-terminating proxy. Use `docs/OPERATIONS.md` for production gates. Set `NODE_ENV=production`, `PUBLIC_URL=https://…`, secrets in a secret manager, a managed PostgreSQL `DATABASE_URL` with TLS, random `APP_SECRET`, separate random 32-byte hex `DATA_KEY` and `BACKUP_KEY`. Keep `PREVIEW` unset/false. Do not reuse example values.
3. Configure provider credentials in the hosting secret store—not git, a build argument, frontend, chat, issue, URL or logs. Complete provider sender approval, regional compliance and webhook setup, and verify callback origin/signatures. Exercise provider sandbox accounts on a separate environment before live mode. Configure authorized email sender, India SMS routing/DLT and OTP templates, Razorpay account and signing secret, Shiprocket pickup/webhook token; set Meta credentials and approved template names only if enabled. See `docs/ENVIRONMENT.md`.
4. Install FFmpeg `ffprobe` for production video validation; configure S3-compatible object storage and public CDN URL for durable production media. Verify object ACLs, CORS, TLS, lifecycle and backups. Local media on ephemeral containers is **not durable**.
5. Run `npm run setup` once using the deployment migration job. Create the first Super Admin in a restricted operator session with `npm run admin -- admin@example.in`; do not enable preview bootstrap. Enforce MFA at the identity/reverse-proxy layer until native staff MFA has been added; allowlist admin access and confirm each role's minimum permissions. Add actual tax/entity/address/policy, warehouses, catalog and suppliers.
6. Start the web server with `npm start` on a private process port and expose it only behind the configured HTTPS proxy/load balancer. `/health` checks DB. Set `WORKER=off` for web processes and run exactly one/suitably coordinated trusted outbox/expiry worker if scaling horizontally, or use the documented in-process mode on a single instance and monitor it. Confirm persistent sessions are compatible with chosen replicas, database pooling, safe rolling deployment and shutdown behavior before adding replicas.
7. Run a supervised, low-value real/sandbox end-to-end order, cancellation, return and refund drill. Reconcile gateway settlement, COD receipts, invoice numbering, tax, failed/refunded payments, carrier webhooks, staff permissions, backups and restore. Do not launch until the production checklist has documented owners and evidence.

## Documentation

- `docs/FEATURES.md` — functionality and validation status/limits.
- `docs/API.md` — route map, auth and request conventions.
- `docs/ENVIRONMENT.md` — secrets/providers and capability gates.
- `docs/OPERATIONS.md` — deployment, staff setup, backup/restore, security and release gates.
- `docs/DATA-MODEL.md` — relational model and principal invariants.
- `docs/ASSETS.md` — included image sources and license review.

## Commands

| Command | Use |
|---|---|
| `npm run local` | Local-only database + preview bootstrap + build + HTTP app |
| `npm run db:local` | Local embedded PostgreSQL for development |
| `npm run setup` | Idempotent baseline schema migration; no sample listings |
| `npm run setup -- --catalogue --preview-key` | Opt-in local preview fixtures/key, **never production** |
| `npm run admin -- address@example.in` | Create/reset the staff Super Admin; secure prompt |
| `npm run build` / `npm start` | Compile and run server |
| `npm run check` / `npm test` | TypeScript and pricing/security-independent unit tests |
| `npm run test:flows` | Isolated PostgreSQL API + SMTP integration; no live providers |
| `npm run backup` | Encrypted `pg_dump` using server-configured backup key |
| `npm run decrypt -- backupFile newFile` | Authenticate/decrypt a backup; restore with `pg_restore` to clean DB |
| `npm run format` | Prettier formatting |

See `docs/OPERATIONS.md` before any real deployment or restore. A successful build or test is not proof of compliance, production capacity or third-party connectivity.

## One-click desktop launch

On Windows, double-click `OPEN-KIVORA-WINDOWS.bat`. On macOS, double-click `OPEN-KIVORA-MAC.command` (the first time macOS may ask you to confirm opening it). Both launchers check for Node.js 20+, install dependencies the first time, start a private local PostgreSQL database, set up the preview and open the browser at `http://localhost:3000`. First-time setup needs internet access and can take a few minutes; keep the terminal window open while using the website. Install Node.js 20.19+ from [nodejs.org](https://nodejs.org/) if prompted. These launchers are for a personal desktop, not an internet-hosted site or a phone by itself. To stop the local site, close its terminal window.
