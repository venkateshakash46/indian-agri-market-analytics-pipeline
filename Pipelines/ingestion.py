import pandas as pd
import requests
from collections import defaultdict
from Configurations import dataconfi as dc
class Ingestion:

    def __init__(self):
        pass

    def get_commodities(self):
        url = f"{dc.BASE_URL}/agmarknet/commodities"
        response = requests.get(url, headers=dc.HEADERS)
        response.raise_for_status()
        return response.json()

    def get_geographies(self):
        url = f"{dc.BASE_URL}/agmarknet/geographies"
        response = requests.get(url, headers=dc.HEADERS)
        response.raise_for_status()
        return response.json()

    def get_markets(self,commodity_id, state_id, district_id):
        url = f"{dc.BASE_URL}/agmarknet/markets"

        payload = {
            "commodity_id": commodity_id,
            "state_id": state_id,
            "district_id": district_id,
            "indicator": "price"

        }

        response = requests.post(
            url,
            json=payload,
            headers=dc.HEADERS
        )

        print("Status:", response.status_code)
        print("Response:", response.text)

        return response.json()

    def get_prices(self,commodity_id, state_id,district_id,market_id,from_date,to_date):

        url = f"{dc.BASE_URL}/agmarknet/prices"

        payload = {
            "commodity_id": commodity_id,
            "state_id": state_id,
            "district_id": district_id,
            "market_id": market_id,
            "from_date": from_date,
            "to_date": to_date,
        }

        response = requests.post(
            url,
            json=payload,
            headers=dc.HEADERS,
            timeout=30
        )

        print("Status:", response.status_code)
        print("Response:", response.text)

        return response.json()

    def get_quantities(self,commodity_id, state_id,district_id,market_id,from_date,to_date):

        url = f"{dc.BASE_URL}/agmarknet/quantities"

        payload = {
            "commodity_id": commodity_id,
            "state_id": state_id,
            "district_id": district_id,
            "market_id": market_id,
            "from_date": from_date,
            "to_date": to_date,
        }

        response = requests.post(
            url,
            json=payload,
            headers=dc.HEADERS,
            timeout=30
        )

        print("Status:", response.status_code)
        print("Response:", response.text)

        return response.json()
    def bulk_quantities(self,commodity_id, state_id,from_date,to_date):

        url = f"{dc.BASE_URL}/agmarknet/prices"

        payload = {
            "commodity_id": commodity_id,
            "state_id": state_id,
            "from_date": from_date,
            "to_date": to_date,
        }

        response = requests.post(
            url,
            json=payload,
            headers=dc.HEADERS,
            timeout=30
        )

        print("Status:", response.status_code)
        print("Response:", response.text)

        return response.json()


ing = Ingestion()


# Fetch commodities
r1 = ing.get_commodities()

t1 = r1['output']['data']

df1 = pd.DataFrame(t1)

df1 = df1[
    ['commodity_id', 'commodity_name']
]

df1.to_excel('commodities.xlsx', index=False)


# Fetch geographies
r2 = ing.get_geographies()

t2 = r2['output']['data']

df2 = pd.DataFrame(t2)

df2 = df2[
    [
        'census_state_id',
        'census_state_name',
        'census_district_id',
        'census_district_name'
    ]
]

df2.to_excel('geographies.xlsx', index=False)


print("Excel files generated successfully!")