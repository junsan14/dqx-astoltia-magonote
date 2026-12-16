#!/usr/bin/env bash
set -euo pipefail
umask 077
base="$HOME/dqx-preview"
shared="$base/app-preview"
web="$HOME/junsan14x.xsrv.jp/public_html/dqx-preview"
php=/usr/bin/php8.4
[[ $1 =~ ^[a-f0-9]{40}$ ]]
test -s "$shared/.env"
test -d "$shared/storage"
test -f "$web/index.php"
mkdir -p "$base/releases"
release=$(mktemp -d "$base/releases/$1.XXXXXXXX")
cd "$release"
tar -xf -
ln -s "$shared/.env" .env
ln -s "$shared/storage" storage
mkdir -p bootstrap/cache
"$php" /usr/bin/composer install --no-dev --prefer-dist --no-interaction --no-progress --optimize-autoloader
"$php" artisan config:cache
"$php" artisan route:list --path=api/weekly-map-tasks
"$php" -r 'require "vendor/autoload.php"; $app=require "bootstrap/app.php"; $app->make(Illuminate\Contracts\Console\Kernel::class)->bootstrap(); if (!$app->environment("production") || !DB::table("monsters")->exists() || !DB::table("users")->where("is_admin",true)->exists()) exit(1);'
cp "$web/index.php" previous-index.php
"$php" -r '
$s=file_get_contents("previous-index.php");
$lines=explode("\n",$s);
$count=0;
foreach($lines as &$line) {
    if (str_starts_with($line,"\$root = ")) {
        $line="\$root = ".var_export(getcwd(),true).";";
        $count++;
    }
}
if ($count!==1) exit(1);
file_put_contents("next-index.php",implode("\n",$lines));'
"$php" -l next-index.php
"$php" artisan migrate --force --no-interaction
chmod 644 next-index.php
mv -f next-index.php "$web/index.php"
if ! curl -fsS --max-time 20 --retry 2 "https://junsan14x.xsrv.jp/dqx-preview/api/crystal-rules?release=$1" | "$php" -r '$r=json_decode(stream_get_contents(STDIN),true); exit(empty($r["data"]) ? 1 : 0);'; then
  cp previous-index.php rollback.php
  chmod 644 rollback.php
  mv -f rollback.php "$web/index.php"
  echo "Restored previous code. Database migrations remain applied." >&2
  exit 1
fi
echo "Deployed $release"
