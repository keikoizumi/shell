#!/bin/zsh

#Target year
year="2024"

#Dir Setting
source "./config.sh"

#check result file
if [[ -e "$output_file" ]]; then
  > "$output_file"
else
  touch "$output_file"
fi

if cd "$main_path$sh_dir"; then
    dos2unix "list.txt" 2>/dev/null;
fi

echo "Search Date: $search_date, Target Year: $year" >> "$output_file"

while IFS= read -r name; do
  echo "--------------------------------------------------------------" >> "$output_file"
  echo "[$name]" >> "$output_file"
  
  #1040
  echo "#1040" >> "$output_file"
  path=$main_path$name$tax$personal$year
  

  if cd "$path" 2>/dev/null; then
    cfile=$(find . -type f -maxdepth 1 -type f | wc -l)
    if [[ "$cfile" -ne 0 ]]; then
        date=$(ls -lTt | grep -v "^total" | grep -v "^d" | grep -v "1040" | awk '{print $6, $7, $9}' | head -n1)
        echo "$date, "$cfile" Files" >> "$output_file"
    else
        echo "0" >> "$output_file"
    fi
  else
    echo "Not Found: $name$tax$personal$year" >> "$output_file"
  fi
  
  #Other than 1040
  echo "#Other than 1040" >> "$output_file"
  path=$main_path$name$tax

  if cd "$path" 2>/dev/null; then
    > "$tmp"
    ls -1 -d */ | grep -v Personal >> "$tmp"
    cnt_directories=$(ls -d * | grep -v Personal | wc -l)

    if [[ "$cnt_directories" -ne 0 ]]; then
        directory_array=()

        while IFS= read -r dir_name; do
            directory_array+=("/$dir_name$year")
        done < "$tmp"
        
        for item in "${directory_array[@]}"; do
            if cd "$path$item" 2>/dev/null; then
                echo $item >> "$output_file"
                cfile=$(find . -type f -maxdepth 1 | wc -l)
                if [[ "$cfile" -ne 0 ]]; then
                    date=$(ls -lTt | grep -v "^total" | grep -v "^d" | grep -E -v '1020|1020S|1020s|1065'| awk '{print $6, $7, $9}' | head -n1)
                    #cnt_date=$(echo "($cnt_file):$date" | tr -d ' ')
                    echo "$date, "$cfile" Files" >> "$output_file"
                    #tree >> "$output_file"
                else
                    echo "0" >> "$output_file"
                fi
            else
                echo "Not Found:$item" >> "$output_file"
            fi
        done
    else
      echo "0"  >> "$output_file"
    fi
  else
    echo "Not Found:$name$tax/$year" >> "$output_file"
  fi
  
  #Shared whith client
  echo "#Shared whith client" >> "$output_file"
  path=$main_path$name$shared_with_client
  
  if cd "$path" 2>/dev/null; then
    cfile=$(find . -type f -maxdepth 1 -type f | wc -l)
    if [[ "$cfile" -ne 0 ]]; then
        date=$(ls -lTt | grep -v "^total" | awk '{print $6, $7, $9}' | head -n1)
        echo "$date, "$cfile" Files" >> "$output_file"
    else
        echo "0" >> "$output_file"
    fi
  else
    echo "Not Found: $name$shared_with_client" >> "$output_file"
  fi
  
done < "$input_file"

open "$output_file"
