#!/bin/bash

DEBUG=0
#Base_dir=part2

if [[ "$2" == "-d" ]]; then
  DEBUG=1
  set -x
fi
csv_file="$1"

is_csv_exists() {
  if [ -z "$1" ]; then
    echo "OPPS Error: No CSV file provided."
    exit 1
  fi

  
  if [[ "$1" != *.csv ]]; then
    echo " OPPS Error: File must have a .csv extension."
    exit 1
  fi

  if [ ! -f "$1" ]; then
    echo " OPPS Error: File '$1' does not exist."
    exit 1
  fi
}


clean_directories() {
  rm -rf server*
}


read_csv() {
  csv_file="$1"

  clean_directories

  tail -n +2 "$csv_file" | while IFS=',' read -r directory_name filename number
  do
    mkdir -p "$directory_name"
    filepath="$directory_name/$filename"

    if [ ! -f "$filepath" ]; then
 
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
}


is_csv_exists "$csv_file"
read_csv "$csv_file"
