# Train two independent fastText classifiers:
#   1) BrandPredictor: expected_brand <- user_input_brand
#   2) CarModelPredictor: expected_model <- user_input_model

# Evaluate each separately and save models to ./fasttext_models_separate

import os, re, tempfile
import numpy as np
import pandas as pd
from sklearn.model_selection import StratifiedShuffleSplit
from sklearn.metrics import accuracy_score, f1_score, classification_report

# INSTALL: pip install fasttext==0.9.2  (or `pip install fasttext-wheel`)
import fasttext

RANDOM_SEED = 42
np.random.seed(RANDOM_SEED)

OUTDIR = "./fasttext_models_separate"
os.makedirs(OUTDIR, exist_ok=True)

# Try common paths
CSV_PATHS= [                   
    "/Users/limjiaqian/Library/Mobile Documents/com~apple~CloudDocs/code_nection/car_error_detection/car_dataset_extended.csv",    # local
]

# FastText base params (good defaults)
FT_BASE = dict(
    lr=0.5,
    epoch=50,
    wordNgrams=2,
    dim=200,
    loss="softmax",
    minn=2,     # subword min n-gram
    maxn=5,     # subword max n-gram
    thread=os.cpu_count() or 4,
)

# ------------- Helpers -------------

def read_csv_any(paths):
    for p in paths:
        if os.path.exists(p):
            return pd.read_csv(p)
    raise FileNotFoundError(f"CSV not found. Tried: {paths}")

def clean_label(s: str) -> str:
    s = str(s).strip()
    s = re.sub(r"\s+", "_", s)
    s = s.replace("/", "_").replace("\\", "_")
    return s

def restore_label(s: str) -> str:
    return str(s).replace("_", " ").strip()

def to_fasttext_supervised(df, text_col, label_col, out_path):
    with open(out_path, "w", encoding="utf-8") as f:
        for _, row in df.iterrows():
            txt = str(row[text_col] or "").strip()
            lbl = clean_label(row[label_col])
            f.write(f"__label__{lbl} {txt}\n")

def ft_predict_labels(model, texts):
    out = []
    for t in texts:
        lbl, _ = model.predict(str(t), k=1)
        out.append(lbl[0].replace("__label__", ""))
    return out

def ft_topk_acc(model, texts, y_true_cleaned, k=3):
    correct = 0
    for t, y in zip(texts, y_true_cleaned):
        labels, _ = model.predict(str(t), k=k)
        labels = [l.replace("__label__", "") for l in labels]
        if y in labels:
            correct += 1
    return correct / len(texts) if len(texts) else 0.0

# ------------- Load -------------

df = read_csv_any(CSV_PATHS)

needed_cols = ["user_input_brand", "user_input_model", "expected_brand", "expected_model"]
missing = [c for c in needed_cols if c not in df.columns]
if missing:
    raise ValueError(f"Missing columns: {missing}")

# Keep only rows with both labels (we train both tasks; you can split if you like)
df = df.dropna(subset=["expected_brand", "expected_model"]).copy()

# Prepare task-specific frames
brand_df = df[["user_input_brand", "expected_brand"]].dropna().copy()
brand_df["user_input_brand"] = brand_df["user_input_brand"].fillna("")

model_df = df[["user_input_model", "expected_model"]].dropna().copy()
model_df["user_input_model"] = model_df["user_input_model"].fillna("")

# ------------- BRAND: train/eval/save -------------

# Split stratified by expected_brand
sss_b = StratifiedShuffleSplit(n_splits=1, test_size=0.2, random_state=RANDOM_SEED)
(train_b_idx, test_b_idx), = sss_b.split(brand_df, brand_df["expected_brand"])

brand_train = brand_df.iloc[train_b_idx].reset_index(drop=True)
brand_test  = brand_df.iloc[test_b_idx].reset_index(drop=True)

tmpdir_b = tempfile.mkdtemp(prefix="ft_brand_")
brand_train_txt = os.path.join(tmpdir_b, "brand_train.txt")
brand_valid_txt = os.path.join(tmpdir_b, "brand_valid.txt")

to_fasttext_supervised(brand_train, "user_input_brand", "expected_brand", brand_train_txt)
to_fasttext_supervised(brand_test,  "user_input_brand", "expected_brand", brand_valid_txt)

brand_model_path = os.path.join(OUTDIR, "brand_model.ftz")

brand_model = fasttext.train_supervised(input=brand_train_txt, **FT_BASE)
brand_model.save_model(brand_model_path)

# Evaluate brand
Xb = brand_test["user_input_brand"].astype(str).tolist()
yb_true_clean = brand_test["expected_brand"].astype(str).apply(clean_label).tolist()
yb_pred_clean = ft_predict_labels(brand_model, Xb)

brand_acc  = accuracy_score(yb_true_clean, yb_pred_clean)
brand_f1m  = f1_score(yb_true_clean, yb_pred_clean, average="macro")
brand_top3 = ft_topk_acc(brand_model, Xb, yb_true_clean, k=3)

print("\n=== BRAND (separate) ===")
print(f"Accuracy: {brand_acc:.3f} | Macro-F1: {brand_f1m:.3f} | Top-3 Acc: {brand_top3:.3f}")
# print(classification_report(yb_true_clean, yb_pred_clean, digits=3))

# ------------- MODEL: train/eval/save -------------

# Split stratified by expected_model (if many classes are tiny, you can switch to random split)
y_model_strat = model_df["expected_model"].astype(str)
if y_model_strat.value_counts().min() < 2:
    # fallback: random split if stratification is impossible
    model_df = model_df.sample(frac=1.0, random_state=RANDOM_SEED).reset_index(drop=True)
    cut = int(0.8 * len(model_df))
    model_train, model_test = model_df.iloc[:cut].copy(), model_df.iloc[cut:].copy()
else:
    sss_m = StratifiedShuffleSplit(n_splits=1, test_size=0.2, random_state=RANDOM_SEED)
    (train_m_idx, test_m_idx), = sss_m.split(model_df, y_model_strat)
    model_train = model_df.iloc[train_m_idx].reset_index(drop=True)
    model_test  = model_df.iloc[test_m_idx].reset_index(drop=True)

tmpdir_m = tempfile.mkdtemp(prefix="ft_model_")
model_train_txt = os.path.join(tmpdir_m, "model_train.txt")
model_valid_txt = os.path.join(tmpdir_m, "model_valid.txt")

to_fasttext_supervised(model_train, "user_input_model", "expected_model", model_train_txt)
to_fasttext_supervised(model_test,  "user_input_model", "expected_model", model_valid_txt)

car_model_path = os.path.join(OUTDIR, "car_model.ftz")

car_model = fasttext.train_supervised(input=model_train_txt, **FT_BASE)
car_model.save_model(car_model_path)

# Evaluate model
Xm = model_test["user_input_model"].astype(str).tolist()
ym_true_clean = model_test["expected_model"].astype(str).apply(clean_label).tolist()
ym_pred_clean = ft_predict_labels(car_model, Xm)

model_acc  = accuracy_score(ym_true_clean, ym_pred_clean)
model_f1m  = f1_score(ym_true_clean, ym_pred_clean, average="macro")
model_top3 = ft_topk_acc(car_model, Xm, ym_true_clean, k=3)

print("\n=== CAR MODEL (separate) ===")
print(f"Accuracy: {model_acc:.3f} | Macro-F1: {model_f1m:.3f} | Top-3 Acc: {model_top3:.3f}")
# print(classification_report(ym_true_clean, ym_pred_clean, digits=3))

# ------------- Inference classes -------------

class BrandPredictor:
    """Predict expected_brand from user_input_brand (separate model)."""
    def __init__(self, model_path: str):
        if not os.path.exists(model_path):
            raise FileNotFoundError(model_path)
        self.model = fasttext.load_model(model_path)

    def predict(self, user_input_brand: str) -> str:
        lbl, _ = self.model.predict(str(user_input_brand or ""), k=1)
        return restore_label(lbl[0].replace("__label__", ""))

    def predict_topk(self, user_input_brand: str, k=3):
        labels, probs = self.model.predict(str(user_input_brand or ""), k=k)
        labels = [restore_label(l.replace("__label__", "")) for l in labels]
        return list(zip(labels, map(float, probs)))

class CarModelPredictor:
    """Predict expected_model from user_input_model (separate model)."""
    def __init__(self, model_path: str):
        if not os.path.exists(model_path):
            raise FileNotFoundError(model_path)
        self.model = fasttext.load_model(model_path)

    def predict(self, user_input_model: str) -> str:
        lbl, _ = self.model.predict(str(user_input_model or ""), k=1)
        return restore_label(lbl[0].replace("__label__", ""))

    def predict_topk(self, user_input_model: str, k=3):
        labels, probs = self.model.predict(str(user_input_model or ""), k=k)
        labels = [restore_label(l.replace("__label__", "")) for l in labels]
        return list(zip(labels, map(float, probs)))

# ------------- Example usage -------------
if __name__ == "__main__":
    # Load saved models and do a quick test:
    brand_pred = BrandPredictor(brand_model_path)
    model_pred = CarModelPredictor(car_model_path)

    print("Brand model saved at:", os.path.abspath(brand_model_path))
    print("Car model saved at:", os.path.abspath(car_model_path))
