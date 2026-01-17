kaggle datasets download -d sakshigoyal7/credit-card-customers -p ./data --unzip
# Delete last two columns (Naive_Bayes_Classifier_*)
csv_file="./data/BankChurners.csv"
tmp_file="./data/BankChurners.tmp.csv"
cut -d',' -f1-21 "$csv_file" > "$tmp_file" && mv "$tmp_file" "$csv_file"

# set env var random seed
export RANDOM_SEED=42