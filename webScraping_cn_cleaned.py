#jiaqian code - CLEANED VERSION WITH MODEL NAME TRIMMING
# --- Scrape manufacturing year from Wikipedia and update CSV ---
import time
from bs4 import BeautifulSoup
import requests
import csv
import re

def clean_model_name(brand_name, model_name):
    """
    Clean the model name by removing the brand prefix if it exists
    """
    # Convert to lowercase for comparison
    brand_lower = brand_name.lower().strip()
    model_lower = model_name.lower().strip()
    
    # If model starts with brand name, remove it
    if model_lower.startswith(brand_lower):
        # Remove brand name and any following space/dash
        cleaned = model_name[len(brand_name):].strip()
        # Remove leading spaces, dashes, or other separators
        cleaned = re.sub(r'^[\s\-_]+', '', cleaned)
        return cleaned if cleaned else model_name  # Return original if cleaning results in empty string
    
    return model_name

def get_year_from_wikipedia(brand, model):
    search_query = f"{brand} {model}"
    url = f"https://en.wikipedia.org/w/index.php?search={search_query.replace(' ', '+')}"
    headers = {'User-Agent': 'Mozilla/5.0'}
    try:
        response = requests.get(url, headers=headers, timeout=10)
        soup = BeautifulSoup(response.text, 'html.parser')
        # Try to find the infobox year
        infobox = soup.find('table', class_='infobox')
        year_text = None
        if infobox:
            for row in infobox.find_all('tr'):
                th = row.find('th')
                td = row.find('td')
                if th and td and ('production' in th.text.lower() or 'manufactured' in th.text.lower()):
                    year_text = td.text.strip().replace('\n', ' ')
                    break
        if not year_text:
            # Fallback: try to find year range in page text
            text = soup.get_text()
            import re
            year_text = text
        # Extract year range
        import re
        # Match patterns like '2012–2018', '2012-2018', '2012 to 2018', '2012, 2018'
        match = re.search(r'(19|20)\d{2}\s*[–\-to,]+\s*(19|20)\d{2}', year_text)
        if match:
            return match.group(1), match.group(2)
        # If only one year, use it for both start and end
        years = re.findall(r'(19|20)\d{2}', year_text)
        if years:
            return years[0], years[-1]
    except Exception as e:
        return None, None
    return None, None

# === MAIN SCRAPING SECTION ===
BASE = "https://www.carbase.my"

print("🔍 Starting car model scraping from carbase.my...")
page_to_scrape = requests.get("https://www.carbase.my/car-brands-malaysia")
soup = BeautifulSoup(page_to_scrape.text, "html.parser")
car_brand = soup.findAll("div", attrs={"class": "all-make-desc"})

# Open CSV file for writing scraped models
with open('scraped_models.csv', 'w', newline='', encoding='utf-8') as csv_file:
    csv_writer = csv.writer(csv_file)
    csv_writer.writerow(['brand', 'model'])
    
    total_brands = len(car_brand)
    for i, brands in enumerate(car_brand, 1):
        brand_name = brands.get_text(strip=True)
        print(f"\n📋 Processing brand {i}/{total_brands}: {brand_name}")
        
        brand_url = f"{BASE}/{re.sub(r'\s+', '-', brand_name.lower())}"
        
        try:
            page_to_scrape = requests.get(brand_url, timeout=10)
            soup_model = BeautifulSoup(page_to_scrape.text, "html.parser")
            car_model = soup_model.findAll("h4", attrs={"class": "title"})
            
            model_count = 0
            for model in car_model:
                model_name = model.get_text(strip=True)
                if model_name != "List of HelpfulTools":
                    # Clean the model name by removing brand prefix
                    cleaned_model_name = clean_model_name(brand_name, model_name)
                    
                    # Only print if there was a change (for debugging)
                    if cleaned_model_name != model_name:
                        print(f"  ✂️  Trimmed: '{model_name}' -> '{cleaned_model_name}'")
                    else:
                        print(f"  ✅ Kept: '{model_name}'")
                    
                    csv_writer.writerow([brand_name, cleaned_model_name])
                    model_count += 1
            
            print(f"   Found {model_count} models for {brand_name}")
            
        except Exception as e:
            print(f"   ❌ Error processing {brand_name}: {e}")
            continue
        
        # Small delay to be respectful to the server
        time.sleep(1)

print(f"\n✅ Scraping complete! Check 'scraped_models.csv' for cleaned results.")

# === OPTIONAL: Add Wikipedia year scraping ===
def scrape_years_from_wikipedia():
    """
    Optional function to add production years using Wikipedia
    """
    input_file = 'scraped_models.csv'
    output_file = 'scraped_models_with_year.csv'

    print("\n🔍 Starting Wikipedia year scraping...")
    
    with open(input_file, newline='', encoding='utf-8') as infile, open(output_file, 'w', newline='', encoding='utf-8') as outfile:
        reader = csv.DictReader(infile)
        fieldnames = ['brand', 'model', 'year_start', 'year_end']
        writer = csv.DictWriter(outfile, fieldnames=fieldnames)
        writer.writeheader()
        
        for i, row in enumerate(reader, 1):
            brand = row['brand']
            model = row['model']
            print(f"Processing {i}: {brand} {model}")
            
            year_start, year_end = get_year_from_wikipedia(brand, model)
            writer.writerow({
                'brand': brand, 
                'model': model, 
                'year_start': year_start if year_start else 'N/A', 
                'year_end': year_end if year_end else 'N/A'
            })
            
            # Small delay to avoid overwhelming Wikipedia
            time.sleep(2)
    
    print(f"✅ Year scraping complete! Check '{output_file}' for results.")

# Uncomment the line below if you want to also scrape production years from Wikipedia
# scrape_years_from_wikipedia()
