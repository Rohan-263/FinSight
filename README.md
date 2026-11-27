# FinSight — Personal Finance Tracker (MySQL / XAMPP)

A personal finance tracker with a vanilla HTML/CSS/JS frontend, PHP (PDO) backend, MySQL database, PHP sessions, and JSON API.

## Run with XAMPP

1. Install/start XAMPP. In the XAMPP Control Panel, start **Apache** and **MySQL**.
2. Open `http://localhost/phpmyadmin`.
3. Create a database named **finsight** using `utf8mb4_unicode_ci`.
4. Select `finsight` → **Import** → choose `database/schema.sql` → click **Import**. This creates the tables and inserts preset subcategories.
5. Copy the project folder into `C:\xampp\htdocs\FinSight` (or your XAMPP `htdocs` folder).
6. Ensure PHP's `pdo_mysql` extension is enabled in `php.ini` (usually enabled in XAMPP by default). Restart Apache after changing it.
7. Open a terminal in the project folder and run `start.bat`, or run `php -S localhost:8000` from the `public` folder.
8. Open `http://localhost:8000` and register a test account.

## Database configuration

Default XAMPP settings are in `includes/db.php`:

```text
DB_HOST=127.0.0.1
DB_PORT=3306
DB_NAME=finsight
DB_USER=root
DB_PASSWORD=
```

If you set a MySQL root password, update `DB_PASSWORD` in `includes/db.php` (or the environment variable). `start.bat` uses the default XAMPP root account with a blank password.

## Verify saved data

In phpMyAdmin, select `finsight`, open **users** or **transactions**, then choose **Browse**. Registering an account should add a row to `users` and a corresponding row to `streaks`. Adding a transaction should add a row to `transactions`.

You can also run:

```sql
SELECT * FROM users;
SELECT * FROM budgets;
SELECT * FROM transactions;
SELECT * FROM streaks;
SELECT * FROM subcategories;
```

## Project structure

- `database/schema.sql` — MySQL tables and preset subcategories
- `includes/db.php` — PDO MySQL connection
- `includes/` — session, helper, and streak logic
- `public/` — frontend and PHP JSON API

The app uses MySQL-compatible `AUTO_INCREMENT`, `ENUM`, `ON DUPLICATE KEY UPDATE`, and PDO `lastInsertId()`.
