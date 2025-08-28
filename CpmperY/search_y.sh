 #!/bin/zsh

#Target year
year=2024
p_year=$(($year-1))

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
echo "TYPE:TY:Client Name:Company Name:Date:File" >> "$output_file"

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
    else month=""
    fi
    echo $month
}

function search() {
  local search_type="$1"
  local year="$2"
  
  #1040
  if [[ "$search_type" == "1040" ]]; then
    path=$main_path$name$tax$personal$year

    if cd "$path" 2>/dev/null; then
        pf=$(find . -type f -maxdepth 1 -type f | wc -l)
        if [[ "$pf" -ne 0 ]]; then
            pdm=$(ls -lTt | grep -v "^total" | grep -v "^d" | grep -v "1040" | awk '{print $6}' | head -n1)
            if [[ $pdm != "" ]]; then
                pdm=$(format_month "$pdm")
                pdd=$(ls -lTt | grep -v "^total" | grep -v "^d" | grep -v "1040" | awk '{print $7}' | head -n1)
                pdy=$(ls -lTt | grep -v "^total" | grep -v "^d" | grep -v "1040" | awk '{print $9}' | head -n1)
                pd="$pdm/$pdd/$pdy"
            else
                npd=""
            fi
        else
            pd=""
        fi
    else
        pf=""
        pd=""
    fi
    echo ""P":"$year":"$name":"":$pd:"$pf"" >> "$output_file"
  
  elif [[ "$search_type" == "N1040" ]]; then
    #Not1040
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
                    npf=$(find . -type f -maxdepth 1 | wc -l)
                    if [[ "$npf" -ne 0 ]]; then
                        b_list="1120|1120S|1120s|1065|7004|1041"
                        npdm=$(ls -lTt | grep -v "^total" | grep -v "^d" | grep -E -v "$b_list" | awk '{print $6}' | head -n1)
                        if [[ $npdm != "" ]]; then
                            npdm=$(format_month "$npdm")
                            npdd=$(ls -lTt | grep -v "^total" | grep -v "^d" | grep -E -v "$b_list" | awk '{print $7}' | head -n1)
                            npdy=$(ls -lTt | grep -v "^total" | grep -v "^d" | grep -E -v "$b_list" | awk '{print $9}' | head -n1)
                            npd="$npdm/$npdd/$npdy"
                        else
                            npd=""
                        fi
                    else
                        npd=""
                    fi
                else
                    npd=""
                    npf=""
                fi
                echo ""C":"$year":"$name":"$cname":$npd:"$npf"" >> "$output_file"
            done
        else
        npd=""
        npf=""
        fi
    else
        npd=""
        npf=""
    fi
    else echo "error"
 fi
}

function main() {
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
  
        #1040
        search "1040" $year
        search "1040" $p_year
  
        #Other than 1040
        search "N1040" $year
        search "N1040" $p_year
    done < "$input_file"

    open "$output_file"
}

main
