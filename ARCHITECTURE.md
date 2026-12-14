# LOKAEYTE Architecture

## Baseline

LOKAEYTE uses a Laravel 13 application with Blade templates, Tailwind CSS 4, Alpine.js, Vite, and MySQL/MariaDB.

## Current Environment

- Framework: Laravel 13.46.0
- Language: PHP 8.5.12
- Database: MySQL/MariaDB via PDO MySQL
- Frontend: Tailwind CSS 4, Alpine.js, Vite
- Administration: Filament 5.12.6 panel at `/admin`
- Testing: PHPUnit

## Planned Application Areas

- Authentication and email verification
- Role-based access control
- Public website and database-driven editorial content
- Business, product, people, creator, event, and exhibition management
- Discovery search and filtering
- Work identities and contributor invitations
- Storefronts and user dashboards
- Notifications and automated workflows
- QR code and digital exhibition interactions

## Storage

Application media should use Laravel's configured storage abstractions with public disk assets and private disk documents where appropriate.

## Security

The application should enforce server-side authorization, validation, CSRF protection, secure password hashing, email verification, and least-privilege administrative access.

## Authentication and Permissions

- Laravel Breeze provides registration, login, password reset, and profile flows.
- Users must verify their email address.
- Supported roles are `member`, `contributor`, `staff`, and `admin`.
- Administrative middleware is implemented in `EnsureUserHasRole`.
- Authorization gates cover administrative and staff-level access.
- Theme preference is stored on the user record and resolved by the application layout.
- Shared-password administrator accounts are not seeded; staff access is assigned explicitly.

## Core Domain

- Businesses own products and can participate in experiences.
- People link user accounts with public creative profiles and work identifiers.
- Experiences may have a related digital exhibition.
- Exhibitions contain vendor booths, each linked to a business.
- Opportunities are published by users.
- Homepage collections define curated discovery filters and ordering.

## Administration

Filament resources provide staff/admin management screens for businesses, products, people, work identifiers, experiences, exhibitions, exhibition booths, opportunities, and homepage collections. Access requires a verified staff or administrator account.

## Public Discovery

The homepage queries published database collections and featured content. Business discovery validates its search, category, location, and sorting parameters, and paginates results. Published storefront pages display active products.

## Experiences and Member Workflows

- Published experiences and exhibitions have public detail pages, booth/vendor listings, and booth-code lookup.
- Exhibition itineraries are session-backed for guests and persisted for authenticated users.
- Members can submit work identities for review, discover opportunities, apply, and save opportunities.
- Verified contributors, staff, and administrators can publish opportunities. Business owners and authorized staff can invite contributors.
- Invitation tokens are stored as SHA-256 hashes, expire, and are accepted only by the invited email account.
- Dashboard notifications use Laravel's configured notification and mail channels.

## Production Deployment

The application is packaged as source plus compiled Vite assets. Composer dependencies are installed on a conventional PHP host or baked into the Docker image. The web server document root must point to `public/`. Production secrets belong in the host environment or an untracked `.env`, never the deployment archive. Container deployments require durable external storage for user uploads. See [DEPLOYMENT.md](./DEPLOYMENT.md) and [platform compatibility](./deploy/PLATFORM-COMPATIBILITY.md) for provider-specific requirements.
