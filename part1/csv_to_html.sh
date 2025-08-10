#!/bin/bash
DEBUG=0

csv_file="$1"
Base_dir="part1"

if [[ "$2" == "-d" ]]; then
    DEBUG=1
    set -x
fi

if [[ -z "$csv_file" ]]; then
  echo "Error: No CSV file provided."
  exit 1
elif [[ ! -f "$csv_file" ]]; then
  echo "Error: File '$csv_file' does not exist."
  exit 1
fi

rm -rf "$Base_dir"/server*

tail -n +2 "$csv_file" | while IFS=',' read -r directory_name filename number
do
  mkdir -p "$Base_dir/$directory_name"

  filepath="$Base_dir/$directory_name/$filename"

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

echo "✅ CSV processing completed successfully"
