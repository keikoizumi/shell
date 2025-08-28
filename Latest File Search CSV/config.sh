#Environment
ENV="dev"
#Type
TYPE="csv"
#User
user=$(whoami)
#Search Date
search_date=$(date +%m-%d-%Y-%H%M%S)
#Dir Path
if [[ "$ENV" == "prd" ]]; then
  main_path="/Users/$user/Library/CloudStorage/OneDrive-Personal/Select Trust Services/Client Working/"
elif [[ "$ENV" == "dev" ]]; then
  main_path="/Users/$user/Desktop/Shell/"
  echo "dev"
fi
sh_dir="01_Shell/Latest File Search CSV"
input_file="$main_path$sh_dir/list.txt"
output_file="$main_path$sh_dir/result/result $search_date.txt"
tmp="$main_path$sh_dir/.tmp"
tax="/Tax"
personal="/Personal/"
shared_with_client="/Shared with client"

#echo $input_file


