# Spring Boot Lookup

This practice project is based on a tutorial by the famous Chad the Tutor. It shows a Spring Boot CRUD application with PostgreSQL, Hibernate and a Spring Security login. It is not meant to run in production.


## Quick start on Windows

You need WSL 2 and a JDK (17 or newer). Open PowerShell in the repository folder and run:

```powershell
powershell -ExecutionPolicy Bypass -File .\run.ps1
```

**Think first:** `-ExecutionPolicy Bypass` allows a script from the internet to run on your computer, without the check that Windows normally does. It applies only to this one call, but the script can do everything your user can do. Read `run.ps1` and `run.sh` before you run them. This is what they do:

1. `run.ps1` creates a `.env` file with random passwords, if you have none.
2. It installs a WSL distro called `postgres-host` (Debian), if you have none.
3. `run.sh` runs as root inside that distro, installs PostgreSQL and creates the database `tutorial_db`.
4. `run.ps1` starts the application on http://localhost:8837/black/ with the Maven wrapper, which downloads Maven and the dependencies.

You can add these options to the end of the command:

- `-Test` runs the tests instead of the application. They write incomplete sample data into the same database, so use `-Reset` afterwards.
- `-Reset` deletes the database and creates it again before the start.
- `-DbOnly` only runs the database, until you press Enter.

You can log in as `john` (USER), `mary` (POWER) or `susan` (ADMIN) with the `DEMO_PASSWORD` from your `.env` file.


## About the passwords

Passwords live in a `.env` file that Git ignores. There are no defaults, so nobody runs this with a password that is public. The start script creates random ones, or you copy `.env.example` to `.env` and choose your own.

You will still find plaintext passwords in the Git history. They were demo values for a local database, put there for convenience because this project was never supposed to run in production. Treat them as compromised and do not use them anywhere.


## POSTGRES setup for JDBC/hibernate

First Install [postgresql](https://www.postgresql.org/download/) and check installation from your console with the command `psql --version` (keep your password in mind).


### For Customization (optional)
1. Log in as `postgres` user with `psql -U postgres` and create a database with `CREATE DATABASE <db-name>;`
2. Create a new role with limited permissions for spring boot with `CREATE ROLE <role-name> WITH PASSWORD '<password>';`
3. Give log in permissions to the new role with `ALTER ROLE <role-name> WITH LOGIN;`
4. Grant privileges to new role with `GRANT CREATE, DROP ON DATABASE <db-name> TO <role-name>;`
5. Update the SQL scripts to match your requirements


### SQL setup scripts
To set up all the tables for this application it is recommended to use the scripts in numeric order.
The scripts need `psql` 15 or newer and read `DB_PASSWORD` and `DEMO_PASSWORD` from the environment. In PowerShell you set them with `$env:DB_PASSWORD = '<password>'`, using the same values as in your `.env` file.

1. You can open a CLI and navigate to the repo folder to execute `psql -U postgres -f .\01_setup-data.sql`
2. If the data script was successful you can execute `psql -U postgres -f .\02_setup-security.sql`


### Run the application

Either you can use the embedded version of maven running `.\gravel\mvnw.cmd spring-boot:run` or you can install maven, go to the `gravel` directory and run `mvn spring-boot:run`.
