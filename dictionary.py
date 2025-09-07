import csv

def load_dicts(csv_file):
    brand_dict = {}
    model_dict = {}
    year_start_dict = {}
    year_end_dict = {}
    still_produced_dict = {}

    with open(csv_file, newline='', encoding="utf-8") as f:
        reader = csv.DictReader(f)
        for i, row in enumerate(reader):
            brand_dict[i] = row["brand"].strip()

            # --- remove the first word from model ---
            model_name = row["model"].strip().split(" ", 1) 
            if len(model_name) > 1:
                model_dict[i] = model_name[1] 
            else:
                model_dict[i] = model_name[0] 

            year_start_dict[i] = row["year_start"].strip()
            year_end_dict[i] = row["year_end"].strip()
            still_produced_dict[i] = row["still_produced"].strip()

    return brand_dict, model_dict, year_start_dict, year_end_dict, still_produced_dict
