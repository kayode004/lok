<p align="center"><a href="https://laravel.com" target="_blank"><img src="https://raw.githubusercontent.com/laravel/art/master/logo-lockup/5%20SVG/2%20CMYK/1%20Full%20Color/laravel-logolockup-cmyk-red.svg" width="400" alt="Laravel Logo"></a></p>

<p align="center">
<a href="https://github.com/laravel/framework/actions"><img src="https://github.com/laravel/framework/workflows/tests/badge.svg" alt="Build Status"></a>
<a href="https://packagist.org/packages/laravel/framework"><img src="https://img.shields.io/packagist/dt/laravel/framework" alt="Total Downloads"></a>
<a href="https://packagist.org/packages/laravel/framework"><img src="https://img.shields.io/packagist/v/laravel/framework" alt="Latest Stable Version"></a>
<a href="https://packagist.org/packages/laravel/framework"><img src="https://img.shields.io/packagist/l/laravel/framework" alt="License"></a>
</p>

## LOKAEYTE local setup

LOKAEYTE is a Laravel application for discovering African businesses, creators, products, experiences, exhibitions, and opportunities.

### Requirements

- PHP 8.3 or newer with `bcmath`, `curl`, `fileinfo`, `intl`, `mbstring`, `openssl`, `pdo_mysql`, and `zip`
- Composer 2
- Node.js and npm
- MySQL or MariaDB

### Windows / XAMPP

1. Start Apache and MySQL from the XAMPP Control Panel.
2. Create a database named `lokaeyte` with `utf8mb4` character set and collation.
3. Install dependencies and initialize the application:

```powershell
cd C:\xampp\htdocs\LOKAEYTE
composer install
npm install
Copy-Item .env.example .env
php artisan key:generate
php artisan migrate --seed
php artisan storage:link
npm run build
php artisan serve
```

Set the MySQL credentials in `.env` if they differ from the XAMPP defaults. The seeder adds clearly marked sample content; it does not create an administrator with a shared default password.

### First administrator

Register a personal account through `/register`, complete email verification, and then promote that account from the project directory:

```powershell
php artisan tinker
```

In Tinker, replace the email with the verified account’s address:

```php
$user = App\Models\User::where('email', 'you@example.com')->firstOrFail();
$user->role = App\Models\User::ROLE_ADMIN;
$user->save();
```

Open `/admin` to manage businesses, products, people, work identifiers, experiences, exhibitions, booths, opportunities, and homepage collections. Only verified staff/admin accounts can access the panel.

### Verification

```powershell
php artisan test
npm run build
composer audit
```

### Production deployment

See [DEPLOYMENT.md](DEPLOYMENT.md) for hosting requirements, production configuration, migration, and rollback steps. To create a source archive with compiled frontend assets while excluding local secrets and data:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\prepare-deployment.ps1
```

The generated archive is written to `dist\lokaeyte-deployment-toolkit.zip`. It includes container profiles for Docker, Render, Railway, Fly.io, and Vercel, with platform compatibility notes. Do not upload `.env` or use development credentials on a production host.

## About Laravel

Laravel is a web application framework with expressive, elegant syntax. We believe development must be an enjoyable and creative experience to be truly fulfilling. Laravel takes the pain out of development by easing common tasks used in many web projects, such as:

- [Simple, fast routing engine](https://laravel.com/docs/routing).
- [Powerful dependency injection container](https://laravel.com/docs/container).
- Multiple back-ends for [session](https://laravel.com/docs/session) and [cache](https://laravel.com/docs/cache) storage.
- Expressive, intuitive [database ORM](https://laravel.com/docs/eloquent).
- Database agnostic [schema migrations](https://laravel.com/docs/migrations).
- [Robust background job processing](https://laravel.com/docs/queues).
- [Real-time event broadcasting](https://laravel.com/docs/broadcasting).

Laravel is accessible, powerful, and provides tools required for large, robust applications.

## Learning Laravel

Laravel has the most extensive and thorough [documentation](https://laravel.com/docs) and video tutorial library of all modern web application frameworks, making it a breeze to get started with the framework.

In addition, [Laracasts](https://laracasts.com) contains thousands of video tutorials on a range of topics including Laravel, modern PHP, unit testing, and JavaScript. Boost your skills by digging into our comprehensive video library.

You can also watch bite-sized lessons with real-world projects on [Laravel Learn](https://laravel.com/learn), where you will be guided through building a Laravel application from scratch while learning PHP fundamentals.

## Agentic Development

Laravel's predictable structure and conventions make it ideal for AI coding agents like Claude Code, Cursor, and GitHub Copilot. Install [Laravel Boost](https://laravel.com/docs/ai) to supercharge your AI workflow:

```bash
composer require laravel/boost --dev

php artisan boost:install
```

Boost provides your agent 15+ tools and skills that help agents build Laravel applications while following best practices.

## Contributing

Thank you for considering contributing to the Laravel framework! The contribution guide can be found in the [Laravel documentation](https://laravel.com/docs/contributions).

## Code of Conduct

In order to ensure that the Laravel community is welcoming to all, please review and abide by the [Code of Conduct](https://laravel.com/docs/contributions#code-of-conduct).

## Security Vulnerabilities

If you discover a security vulnerability within Laravel, please send an e-mail to Taylor Otwell via [taylor@laravel.com](mailto:taylor@laravel.com). All security vulnerabilities will be promptly addressed.

## License

The Laravel framework is open-sourced software licensed under the [MIT license](https://opensource.org/licenses/MIT).
