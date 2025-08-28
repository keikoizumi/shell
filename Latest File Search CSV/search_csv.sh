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

echo "Search Date $search_date, Target Year $year" >> "$output_file"
#Header
echo "Client Name:Company Name:1040 Latest Date:1040 File:Not 1040 Latest Date:Not 1040 File:Shared With Client Latest Date:Shared With Client File" >> "$output_file"

function format_month() {
    local month="$1"
    if [[ "$month" == "Jan" ]]; then
        month=1
    elif [[ "$month" == "Feb" ]]; then
        month=2
    elif [[ "$month" == "Mar" ]]; then
        month=3
    elif [[ "$month" == "Apr" ]]; then
        month=4
    elif [[ "$month" == "May" ]]; then
        month=5
    elif [[ "$month" == "Jun" ]]; then
        month=6
    elif [[ "$month" == "Jul" ]]; then
        month=7
    elif [[ "$month" == "Aug" ]]; then
        month=8
    elif [[ "$month" == "Sep" ]]; then
        month=9
    elif [[ "$month" == "Oct" ]]; then
        month=10
    elif [[ "$month" == "Nov" ]]; then
        month=11
    elif [[ "$month" == "Dec" ]]; then
        month=12
    else month="False"
    fi
    echo $month
}

while IFS= read -r name; do

  #Company Name
  cname=""
  #Personal 1040 Date
  pd=""
  #Personal 1040 Files
  pf=""
  #Not 1040 Date
  npd=""
  #Not 1040 Files
  npf=""
  #Shared With Client Date
  swcd=""
  #Shared With Client Files
  swcf=""
  
  #1040
  #echo "#1040" >> "$output_file"
  path=$main_path$name$tax$personal$year
  #echo $path >> "$output_file"

  if cd "$path" 2>/dev/null; then
      pf=$(find . -type f -maxdepth 1 -type f | wc -l)
    if [[ "$pf" -ne 0 ]]; then
        pdm=$(ls -lTt | grep -v "^total" | grep -v "^d" | grep -v "1040" | awk '{print $6}' | head -n1)
        pdm=$(format_month "$pdm")
        pdd=$(ls -lTt | grep -v "^total" | grep -v "^d" | grep -v "1040" | awk '{print $7}' | head -n1)
        pdy=$(ls -lTt | grep -v "^total" | grep -v "^d" | grep -v "1040" | awk '{print $9}' | head -n1)
        pd="$pdm/$pdd/$pdy"
        #echo "$pd, "$pf" Files" >> "$output_file"
    else
        pd="N/A"
    fi
  else
    pf="Not Found"
    pd="Not Found"
  fi
  
  #Shared whith client
  #echo "#Shared with client" >> "$output_file"
  path=$main_path$name$shared_with_client
  
  if cd "$path" 2>/dev/null; then
    swcf=$(find . -type f -maxdepth 1 -type f | wc -l)
    if [[ "$swcf" -ne 0 ]]; then
        swcdm=$(ls -lTt | grep -v "^total" | awk '{print $6}' | head -n1)
        swcdm=$(format_month "$swcdm")
        swcdd=$(ls -lTt | grep -v "^total" | awk '{print $7}' | head -n1)
        swcdy=$(ls -lTt | grep -v "^total" | awk '{print $9}' | head -n1)
        swcd="$pdm/$pdd/$pdy"
        #echo "$date, "$cfile" Files" >> "$output_file"
    else
        swcd="N/A"
    fi
  else
      swcd="Not Found"
      swcf="Not Found"
  fi
  
  echo ""$name":"N/A":$pd:"$pf":"N/A":"N/A":$swcd:"$swcf"" >> "$output_file"
  
  #Other than 1040
  #echo "#Other than 1040" >> "$output_file"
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
        
        for cname in "${directory_array[@]}"; do
            if cd "$path$cname" 2>/dev/null; then
                #echo $item >> "$output_file"
                npf=$(find . -type f -maxdepth 1 | wc -l)
                if [[ "$npf" -ne 0 ]]; then
                    npdm=$(ls -lTt | grep -v "^total" | grep -v "^d" | grep -E -v '1120|1120S|1120s|1065'| awk '{print $6}' | head -n1)
                    npdm=$(format_month "$npdm")
                    npdd=$(ls -lTt | grep -v "^total" | grep -v "^d" | grep -E -v '1120|1120S|1120s|1065'| awk '{print $7}' | head -n1)
                    npdy=$(ls -lTt | grep -v "^total" | grep -v "^d" | grep -E -v '1120|1120S|1120s|1065'| awk '{print $9}' | head -n1)
                    npd="$npdm/$npdd/$npdy"
                else
                    npd="N/A"
                fi
            else
                npd="Not Found"
                npf="Not Found"
            fi
            echo ""$name":"$cname":"N/A":"N/A":$npd:"$npf":"N/A":"N/A"" >> "$output_file"
        done
    else
      npd="N/A"
      npf="N/A"
    fi
  else
    npd="Not Found"
    npf="Not Found"
  fi
  
done < "$input_file"


open "$output_file"
