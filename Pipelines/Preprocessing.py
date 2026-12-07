import numpy as np
import pandas as pd


class Preprocessing:

    def __init__(self):
        self.df = pd.read_csv(
            r'D:\Arise\python\Mlops\SQL Project\Pipelines\final_Data.csv'
        )

    def checker(self):

        print("## Null Values ##")

        null_count = self.df.isnull().sum()
        null_percentage = self.df.isnull().mean() * 100

        print(pd.DataFrame({
            'Null Count': null_count,
            'Null Percentage': null_percentage
        }))


        print("\n## Negative Values ##")

        numeric_df = self.df.select_dtypes(include='number')

        negative_count = (numeric_df < 0).sum()

        print(negative_count)


        print("\n## Data Type Checkers ##")

        columns = {
            'commodity_id': 'integer',
            'census_state_id': 'integer'
        }

        for col, expected_type in columns.items():

            if expected_type == 'integer':

                invalid_count = (
                    self.df[col].dropna()
                    .apply(lambda x: not isinstance(x, (int, float)) or x % 1 != 0)
                    .sum()
                )

                print(f"{col} - Expected INT")
                print(f"Invalid values: {invalid_count}")


        print("\n## Actual Data Types ##")
        print(self.df.dtypes)

        print("\n## DataFrame Shape ##")
        print(self.df.shape)

    def zero_handler(self):

        self.df[["min_price", "max_price", "modal_price"]] = self.df[
            ["min_price", "max_price", "modal_price"]
        ].replace(0, np.nan)

        # 2. Only drop rows where modal_price is missing; keep rows where only min/max is NaN
        self.df = self.df.dropna(subset=["modal_price"])
        self.df["date"] = pd.to_datetime(self.df["date"]).dt.date



if __name__ == "__main__":

    preprocess = Preprocessing()


    print("BEFORE CLEANING")
    preprocess.checker()
    print('\n')


    preprocess.zero_handler()

    print("\nAFTER ZERO HANDLER and CLEANING")
    preprocess.checker()
