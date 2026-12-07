
import pandas as pd
import time
from Pipelines.ingestion import Ingestion

ingest = Ingestion()

f1 = pd.read_excel(
    r'D:\Arise\python\Mlops\SQL Project\filtered_commodities.xlsx'
)

f1 = f1[['commodities_id', 'census_state_id']]

df_list = []

for i in range(len(f1)):

    commodities_id = int(f1.iloc[i]['commodities_id'])
    census_state_id = int(f1.iloc[i]['census_state_id'])

    try:
        print(
            f"Processing {i+1}/{len(f1)}: "
            f"Commodity ID={commodities_id}, "
            f"State ID={census_state_id}"
        )

        new_df = ingest.bulk_quantities(
            commodities_id,
            census_state_id,
            '2020-01-01',
            '2025-12-31'
        )

        t1 = new_df['output']['data']

        df1 = pd.DataFrame(t1)

        if not df1.empty:
            df_list.append(df1)

        print(f"Successfully completed {i+1}")

    except Exception as e:
        print(f"Error at row {i+1}: {e}")

    time.sleep(3)


if df_list:

    final_df = pd.concat(df_list, ignore_index=True)

    final_df.to_csv("final_Data.csv", index=False)

    print(f"Final CSV saved successfully! Total rows: {len(final_df)}")

else:
    print("No data retrieved.")
