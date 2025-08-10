#!/bin/bash
DEBUG=0
#Base_dir="part3"
csv_file="$1"
APACHE_ROOT="/var/www/html"

if [[ "$2" == "-d" ]]; then
  DEBUG=1
  set -x
fi


if [[ -z "$csv_file" ]]; then
  echo " Error: No CSV file provided."
  exit 1
elif [[ "$csv_file" != *.csv ]]; then
  echo " Error: File must have .csv extension."
  exit 1
elif [[ ! -f "$csv_file" ]]; then
  echo " Error: File '$csv_file' does not exist."
  exit 1
fi


rm -rf server*


tail -n +2 "$csv_file" | while IFS=',' read -r directory_name filename number; do
  mkdir -p "$directory_name"
  filepath="$directory_name/$filename"

  if [[ ! -f "$filepath" ]]; then
    cat <<EOF > "$filepath"
<!DOCTYPE html>
<html>
<head><title>$filename</title></head>
<body>
<p>$number</p>
</body>
</html>
EOF
  else
    sed -i "/<\/body>/i <p>$number</p>" "$filepath"
  fi
done

echo "  HTML files generated in $Base_dir"


if ! service apache2 status > /dev/null 2>&1; then
  echo " Apache not running. Starting now..."
  sudo service apache2 start
else
  echo " Apache is already running."
fi



sudo rm -rf "$APACHE_ROOT"/server*

if compgen -G server* > /dev/null; then
  echo " Copying  folders to Apache root..."
  sudo cp -r server* "$APACHE_ROOT"
fi

echo " Access your pages at:"
for dir in "$APACHE_ROOT"/server*; do
  if [[ -d "$dir" ]]; then
    for htmlfile in "$dir"/*.html; do
      dirname=$(basename "$dir")
      filename=$(basename "$htmlfile")
      echo "http://localhost/$dirname/$filename"
    done
  fi
done
