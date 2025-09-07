# --- Scrape brands/models from CarBase, then fetch production years from Wikipedia ---
import csv
import re
import time
from typing import List, Tuple, Optional, Dict

import requests
from bs4 import BeautifulSoup
from requests.adapters import HTTPAdapter
from urllib3.util.retry import Retry

# ========== HTTP session with retries ==========
def make_session() -> requests.Session:
    s = requests.Session()
    s.headers.update({
        "User-Agent": "Mozilla/5.0 (Windows NT 10.0; Win64; x64) "
                      "AppleWebKit/537.36 (KHTML, like Gecko) "
                      "Chrome/123.0.0.0 Safari/537.36"
    })
    retry = Retry(
        total=5,
        backoff_factor=0.4,
        status_forcelist=[429, 500, 502, 503, 504],
        allowed_methods=["GET", "HEAD", "OPTIONS"]
    )
    adapter = HTTPAdapter(max_retries=retry)
    s.mount("http://", adapter)
    s.mount("https://", adapter)
    return s

SESSION = make_session()

# ========== CarBase scraping ==========
BASE = "https://www.carbase.my"
CAR_BRANDS_URL = f"{BASE}/car-brands-malaysia"

def slugify_brand(name: str) -> str:
    return re.sub(r"\s+", "-", name.strip().lower())

def get_brand_links() -> List[Tuple[str, str]]:
    resp = SESSION.get(CAR_BRANDS_URL, timeout=15)
    resp.raise_for_status()
    soup = BeautifulSoup(resp.text, "html.parser")

    results = []
    for a in soup.find_all("a", href=True):
        href = a["href"].strip()
        if re.fullmatch(r"/[a-z0-9\-]+", href):
            brand_name = a.get_text(strip=True)
            if brand_name and len(brand_name) >= 2:
                results.append((brand_name, BASE + href))

    if not results:
        divs = soup.find_all("div", class_="all-make-desc")
        for d in divs:
            brand_name = d.get_text(strip=True)
            if brand_name:
                results.append((brand_name, f"{BASE}/{slugify_brand(brand_name)}"))

    seen = set()
    deduped = []
    for name, url in results:
        if url not in seen:
            deduped.append((name, url))
            seen.add(url)
    return deduped

def get_models_for_brand(brand_name: str, brand_url: str) -> List[str]:
    models = []
    try:
        resp = SESSION.get(brand_url, timeout=15)
        if resp.status_code == 404:
            resp = SESSION.get(f"{BASE}/{slugify_brand(brand_name)}", timeout=15)
        resp.raise_for_status()
        soup = BeautifulSoup(resp.text, "html.parser")
        for h4 in soup.find_all("h4", class_="title"):
            name = h4.get_text(strip=True)
            if name and name.lower() != "list of helpfultools":
                models.append(name)
    except Exception:
        pass
    return models

def scrape_brands_and_models() -> List[Tuple[str, str]]:
    pairs = []
    brand_links = get_brand_links()
    for brand_name, brand_url in brand_links:
        models = get_models_for_brand(brand_name, brand_url)
        for m in models:
            pairs.append((brand_name, m))
        time.sleep(0.3)
    return sorted(set(pairs))

# ========== Wikipedia year extraction ==========
CURRENT_YEAR = "2025"

YEAR_RANGE_RE = re.compile(r"(\d{4})\s*[–-]\s*(\d{4}|present)", re.IGNORECASE)
SINGLE_YEAR_RE = re.compile(r"(\d{4})")
PRODUCTION_FALLBACK_RE = re.compile(
    r"(?:produced|production|manufactured).*?(\d{4}).*?(?:to|until|-).*?(\d{4}|present)",
    re.IGNORECASE | re.DOTALL
)

def normalize_years(start: Optional[str], end: Optional[str]) -> Tuple[Optional[str], Optional[str]]:
    if not start and not end:
        return None, None
    if end and end.lower() == "present":
        end = CURRENT_YEAR
    return start, end

def get_years_from_infobox(soup: BeautifulSoup) -> Tuple[Optional[str], Optional[str]]:
    infobox = soup.find("table", class_="infobox")
    if not infobox:
        return None, None
    for row in infobox.find_all("tr"):
        th, td = row.find("th"), row.find("td")
        if not th or not td:
            continue
        th_text = th.get_text(" ", strip=True).lower()
        if any(k in th_text for k in ["production", "manufactured", "years", "model years"]):
            td_text = td.get_text(" ", strip=True)
            m = YEAR_RANGE_RE.search(td_text)
            if m:
                return normalize_years(m.group(1), m.group(2))
            m2 = SINGLE_YEAR_RE.search(td_text)
            if m2:
                return normalize_years(m2.group(1), CURRENT_YEAR)
    return None, None

def get_years_from_page_text(text: str) -> Tuple[Optional[str], Optional[str]]:
    m = PRODUCTION_FALLBACK_RE.search(text)
    if m:
        return normalize_years(m.group(1), m.group(2))
    m2 = YEAR_RANGE_RE.search(text)
    if m2:
        return normalize_years(m2.group(1), m2.group(2))
    years = SINGLE_YEAR_RE.findall(text)
    if years:
        return years[0], years[-1]
    return None, None

def get_wikipedia_years(brand: str, model: str) -> Tuple[Optional[str], Optional[str]]:
    query = f"{brand} {model} car"
    url = f"https://en.wikipedia.org/w/index.php?search={requests.utils.quote(query)}"
    try:
        resp = SESSION.get(url, timeout=15)
        resp.raise_for_status()
        soup = BeautifulSoup(resp.text, "html.parser")

        # If search results page, follow first result
        first_result = soup.select_one("ul.mw-search-results li a[href]")
        if first_result and "/wiki/" in first_result["href"]:
            page_url = "https://en.wikipedia.org" + first_result["href"]
            resp = SESSION.get(page_url, timeout=15)
            resp.raise_for_status()
            soup = BeautifulSoup(resp.text, "html.parser")

        ys, ye = get_years_from_infobox(soup)
        if ys or ye:
            return ys, ye
        text = soup.get_text(" ", strip=True)
        return get_years_from_page_text(text)
    except Exception:
        return None, None

# ========== Main ==========
def main():
    print("Scraping brand & model pairs from CarBase...")
    pairs = scrape_brands_and_models()
    print(f"Found {len(pairs)} brand-model pairs.")

    out_rows: List[Dict[str, str]] = []
    for i, (brand, model) in enumerate(pairs, 1):
        print(f"[{i}/{len(pairs)}] Looking up: {brand} {model}")
        ys, ye = get_wikipedia_years(brand, model)
        ys = ys if ys else "N/A"
        ye = ye if ye else "N/A"
        still = "Yes" if ye == CURRENT_YEAR else ("No" if ye not in ("N/A", "") else "Unknown")
        out_rows.append({
            "brand": brand,
            "model": model,
            "year_start": ys,
            "year_end": ye,
            "still_produced": still
        })
        time.sleep(0.5)

    output_file = "car_model_production_years.csv"
    with open(output_file, "w", newline="", encoding="utf-8") as f:
        fieldnames = ["brand", "model", "year_start", "year_end", "still_produced"]
        w = csv.DictWriter(f, fieldnames=fieldnames)
        w.writeheader()
        for row in out_rows:
            w.writerow(row)

    print(f"Done. Results saved to {output_file}")

if __name__ == "__main__":
    main()
