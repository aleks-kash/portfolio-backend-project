@echo off
setlocal
if "%~1"=="" goto help
if /i "%~1"=="help" goto help
if /i "%~1"=="init" goto init
if /i "%~1"=="install" goto init
if /i "%~1"=="up" goto up
if /i "%~1"=="down" goto down
if /i "%~1"=="build" goto build
if /i "%~1"=="restart" goto restart
if /i "%~1"=="logs" goto logs
if /i "%~1"=="ps" goto ps
if /i "%~1"=="shell" goto shell
if /i "%~1"=="bash" goto shell
if /i "%~1"=="artisan" goto artisan
if /i "%~1"=="composer" goto composer
if /i "%~1"=="migrate" goto migrate
if /i "%~1"=="fresh" goto fresh
if /i "%~1"=="test" goto test
if /i "%~1"=="clear" goto clear
if /i "%~1"=="db" goto db
echo Unknown command: %~1
exit /b 1

:help
echo help            Show available commands
echo init / install  Build and initialize the application
echo up / down       Start or stop containers
echo build           Rebuild and start containers
echo restart         Restart containers
echo logs / ps       Follow logs or show container status
echo shell / bash    Open a shell in the app container
echo artisan / composer  Run commands in the app container
echo migrate / fresh Run migrations / reset and seed the database
echo test / clear    Run tests / clear Laravel caches
echo db              Open the MariaDB client
exit /b 0

:init
if exist .env goto env_ready
copy .env.example .env >nul
if errorlevel 1 exit /b %errorlevel%
:env_ready
call docker compose up -d --build
if errorlevel 1 exit /b %errorlevel%
call docker compose exec -T app chmod -R a+rwX storage bootstrap/cache
if errorlevel 1 exit /b %errorlevel%
call docker compose exec -T app composer install --no-interaction
if errorlevel 1 exit /b %errorlevel%
findstr /r "^APP_KEY=." .env >nul
if not errorlevel 1 goto migrate_init
call docker compose exec -T app php artisan key:generate
if errorlevel 1 exit /b %errorlevel%
:migrate_init
call docker compose exec -T app php artisan migrate --force
exit /b %errorlevel%

:up
call docker compose up -d
exit /b %errorlevel%
:down
call docker compose down
exit /b %errorlevel%
:build
call docker compose up -d --build
exit /b %errorlevel%
:restart
call docker compose restart
exit /b %errorlevel%
:logs
call docker compose logs -f
exit /b %errorlevel%
:ps
call docker compose ps
exit /b %errorlevel%
:shell
call docker compose exec app bash
exit /b %errorlevel%
:artisan
set "args=%*"
if "%~2"=="" set "args="
if not "%~2"=="" set "args=%args:* =%"
call docker compose exec app php artisan %args%
exit /b %errorlevel%
:composer
set "args=%*"
if "%~2"=="" set "args="
if not "%~2"=="" set "args=%args:* =%"
call docker compose exec app composer %args%
exit /b %errorlevel%
:migrate
call docker compose exec app php artisan migrate
exit /b %errorlevel%
:fresh
call docker compose exec app php artisan migrate:fresh --seed
exit /b %errorlevel%
:test
call docker compose exec app php artisan test
exit /b %errorlevel%
:clear
call docker compose exec app php artisan optimize:clear
exit /b %errorlevel%
:db
call docker compose exec db mariadb -u laravel -psecret laravel
exit /b %errorlevel%
