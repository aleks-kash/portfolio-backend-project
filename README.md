# Laravel Docker project

Requires Docker with the Compose plugin. On Linux, macOS, or WSL, also install
GNU Make. From the project root, run:

```sh
make init
```

On Windows, run `make.bat init` instead. This builds and starts the containers,
installs PHP dependencies, creates `.env` if needed, generates an application
key if missing, and runs migrations. Visit <http://localhost:8080>.

Run `make help` or `make.bat help` for all commands. For example:

```sh
make artisan migrate
make composer install
make test
```

On Windows use `make.bat` in place of `make`. To pass options through GNU Make,
use `make artisan migrate ARGS="--force"`. `make fresh` deletes all database
tables before migrating and seeding.

MariaDB data persists in the `db_data` Docker volume across `make down`. The
included credentials and writable application directories are for local
development only. Changing MariaDB initialization credentials requires a new
volume or an explicit database user/password update.