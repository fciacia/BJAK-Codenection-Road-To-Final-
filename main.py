import car_error_detection.LLM_openai as LLM_openai
from car_error_detection.LLM_openai import (
    ask_brand,
    ask_model,
    ask_year
)

import car_error_detection.SSA_NLP as SSA_NLP
from car_error_detection.SSA_NLP import (
    sim,
    sim_3
)

import car_error_detection.error_detection_ml as error_detection_ml
from car_error_detection.error_detection_ml import (
    BrandPredictor, 
    CarModelPredictor
)

from car_error_detection.dictionary import load_dicts

import os
from dotenv import load_dotenv
from openai import OpenAI

# Load OpenAI API key from .env or environment variable
load_dotenv()
api_key = os.environ.get("OPENAI_API_KEY")
if not api_key:
    print("ERROR: OPENAI_API_KEY not set. Add it to .env or export before running.")
    exit()
client = OpenAI(api_key=api_key)

# ------------- Load saved models -------------
brand_model_path = "/Users/limjiaqian/Library/Mobile Documents/com~apple~CloudDocs/code_nection/fasttext_models_separate/brand_model.ftz"
car_model_path   = "/Users/limjiaqian/Library/Mobile Documents/com~apple~CloudDocs/code_nection/fasttext_models_separate/car_model.ftz"
brand_pred = BrandPredictor(brand_model_path)
model_pred = CarModelPredictor(car_model_path)

brand_dict, model_dict, year_start_dict, year_end_dict, still_produced_dict = load_dicts(
    "/Users/limjiaqian/Library/Mobile Documents/com~apple~CloudDocs/code_nection/car_error_detection/car_model_production_years.csv"
)

print("\nCar Identifier Assistant (3 layers: brand → model → year)")

while True:
    user_brand = input("\nUser (car brand): ").strip()
    brand, brand_reason = ask_brand(client, user_brand)
    ml_brand = brand_pred.predict(user_brand)
    brand_sim, brand_ML_use = sim_3(user_brand.lower(), brand.lower(), ml_brand.lower())
    brand_matches = []
    if(brand_sim>=60):
        if(brand_ML_use=="openai"):
            brand_matches = [i for i, b in brand_dict.items() if b.lower() == brand.lower()]
            if brand_matches:
                print("-- OpenAI LLM --")
                print("Assistant (brand):", brand)
                print("Reason:", brand_reason, "\n")
            else:
                print("Brand not found")
        elif(brand_ML_use=="mlmodel"):
            brand_matches = [i for i, b in brand_dict.items() if b.lower() == ml_brand.lower()]
            if brand_matches:
                print("-- Error Detection ML --")
                print("Brand →", ml_brand)
                if(sim(brand.lower(), ml_brand.lower())>=99):
                    print("Reason:", brand_reason, "")
                print("Brand Top-3 →", brand_pred.predict_topk(user_brand, k=3))
            else :
                print("Brand not found")
    else:
        print("Brand not found")

    user_model = input("\nUser (car model): ").strip()
    model, model_reason = ask_model(client, brand, user_model)
    ml_model = model_pred.predict(user_model)
    model_sim, model_ML_use = sim_3(user_model.lower(), model.lower(), ml_model.lower())
    model_matches = []
    if(model_sim>=60):
        if(model_ML_use=="openai"):
            model_matches = [i for i in brand_matches if model_dict[i].lower() == model.lower()]
            if model_matches:
                print("-- OpenAI LLM --")
                print("Assistant (model):", model)
                print("Reason:", model_reason, "")
            else:
                print("Model not found")
        elif(brand_ML_use=="mlmodel"):
            model_matches = [i for i in brand_matches if model_dict[i].lower() == ml_model.lower()]
            if model_matches:
                print("-- Error Detection ML --")
                print("Model →", model_pred.predict(user_model))
                if(sim(model.lower(), ml_model.lower())>=90):
                    print("Reason:", model_reason, "\n")
                print("Model Top-3 →", model_pred.predict_topk(user_model, k=3))
            else:
                print("Model not found")
    else:
        print("Model not found")
    
    user_year = input("\nUser (car year): ").strip()
    if model_matches:
        idx = model_matches[0] # Determine when the car start and end production
        try:
            user_year = int(user_year)
            start_year = int(year_start_dict[idx])
            end_year = int(year_end_dict[idx])
            if start_year <= user_year <= end_year:
                continue 
            else:
                print(f"Year → {start_year}–{end_year}")
                if(still_produced_dict[idx]=="Yes"):
                    print(f"This model has been produced since {start_year} and is still ongoing.")
                else:
                    print(f"This model was produced from {start_year} to {end_year}.")
        except ValueError:
            print("Please enter a valid year (numbers only).")
    else:
        year, year_reason = ask_year(client, brand, model, user_year)
        print("--OpenAI LLM --")
        print("Assistant (year):", year)
        print("Reason:", year_reason, "\n")
