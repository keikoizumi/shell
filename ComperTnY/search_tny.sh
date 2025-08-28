 #!/bin/zsh

#Target year
year="2024"

#Dir Setting
source "./config.sh"

#check result file
if [[ -e "$output_file" ]]; then
  mv "$last_output_file" "$last_output_bk"
  mv "$output_file" "$last_output"
  touch "$output_file"
else
  touch "$output_file"
fi

if cd "$main_path$sh_dir"; then
    dos2unix "list.txt" 2>/dev/null;
fi

echo "Search Date $search_date, Target Year $year" >> "$output_file"
#Header
#echo "Client Name:Company Name:1040 Latest Date:1040 File:Not 1040 Latest Date:Not 1040 File:Shared With Client Latest Date:Shared With Client File" >> "$output_file"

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

function search() {
  local search_type="$1"
  local year="$2"
  result="F"
  
  #1040
  if [[ "$search_type" == "1040" ]]; then
    path=$main_path$name$tax$personal$year
    pd=""
    pf=""
    if cd "$path" 2>/dev/null; then
        pf=$(find . -type f -maxdepth 1 -type f | wc -l)
        if [[ "$pf" -ne 0 ]]; then
            pdm=$(ls -lTt | grep -v "^total" | grep -v "^d" | grep -v "1040" | awk '{print $6}' | head -n1)
            pdm=$(format_month "$pdm")
            pdd=$(ls -lTt | grep -v "^total" | grep -v "^d" | grep -v "1040" | awk '{print $7}' | head -n1)
            pdy=$(ls -lTt | grep -v "^total" | grep -v "^d" | grep -v "1040" | awk '{print $9}' | head -n1)
            pd="$pdm/$pdd/$pdy"
            result="T"
        fi
    fi
    echo "$pd"　"$pf" "$result" 2>/dev/null;
    
  elif [[ "$search_type" == "SWC" ]]; then
    #Shared whith client
    path=$main_path$name$shared_with_client
    swcd=""
    swcf=""
    if cd "$path" 2>/dev/null; then
        swcf=$(find . -type f -maxdepth 1 -type f | wc -l)
        if [[ "$swcf" -ne 0 ]]; then
            swcdm=$(ls -lTt | grep -v "^total" | awk '{print $6}' | head -n1)
            swcdm=$(format_month "$swcdm")
            swcdd=$(ls -lTt | grep -v "^total" | awk '{print $7}' | head -n1)
            swcdy=$(ls -lTt | grep -v "^total" | awk '{print $9}' | head -n1)
            swcd="$pdm/$pdd/$pdy"
            result="T"
        fi
    fi
    #echo ""$name":"":$pd:"$pf":"":"":$swcd:"$swcf"" >> "$output_file"
    echo　"$swcd"　"$swcf" "$result" 2>/dev/null;
  
  elif [[ "$search_type" == "N1040" ]]; then
    #Not1040
    path=$main_path$name$tax
    cname=""
    npd=""
    npf=""
    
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
                    npf=$(find . -type f -maxdepth 1 | wc -l)
                    if [[ "$npf" -ne 0 ]]; then
                        #val="ls -lTt | grep -v "^total" | grep -v "^d" | grep -E -v '1120|1120S|1120s|1065'"
                        npdm=$(ls -lTt | grep -v "^total" | grep -v "^d" | grep -E -v '1120|1120S|1120s|1065' | awk '{print $6}' | head -n1)
                        npdm=$(format_month "$npdm")
                        npdd=$(ls -lTt | grep -v "^total" | grep -v "^d" | grep -E -v '1120|1120S|1120s|1065' | awk '{print $7}' | head -n1)
                        npdy=$(ls -lTt | grep -v "^total" | grep -v "^d" | grep -E -v '1120|1120S|1120s|1065' | awk '{print $9}' | head -n1)
                        npd="$npdm/$npdd/$npdy"
                        result="T"
                    fi
                fi
                #echo ""$name":"$cname":"":"":$npd:"$npf":"":""" >> "$output_file"
                echo "$cname" "$npd" "$npf" "$result" 2>/dev/null;
            done
        fi
    fi
  else
    echo "error"
 fi
}

function main() {
    while IFS= read -r name; do
        #$search_type
        search_type=""
  
        #Name
        echo "[ $name ]" >> "$output_file"
        #1040
        search_type="1040"
        search $search_type $year
        
        if [[ $result == "T" ]]; then
            echo "$name:"Personal":$pd:"$pf"" >> "$output_file"
        fi
        
        #Other than 1040
        search_type="N1040"
        search $search_type $year
        
        if [[ $result == "T" ]]; then
            echo "$name:"Companey":$cname:$npd:"$npf"" >> "$output_file"
        fi
        
        #Shared With Client
        search_type="SWC"
        search $search_type $year
        
        if [[ $result == "T" ]]; then
            echo "$name:$search_type:$swcd:"$swcf"" >> "$output_file"
        fi
        
        echo " " >> "$output_file"
    
    done < "$input_file"

    #open "$output_file"
}

main
diff "$output_file" "$last_output_file" >> "$diff_file"
open "$diff_file"
