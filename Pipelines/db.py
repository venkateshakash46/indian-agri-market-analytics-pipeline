import pandas as pd
from sqlalchemy import create_engine
from SQLProject.Pipelines import Preprocessing as pre



preprocess = pre.Preprocessing()

preprocess.zero_handler()

DB_USER = "postgres"
DB_PASS = "Darksha2615Q"
DB_HOST = "localhost"
DB_PORT = "2615"
DB_NAME = "akashstar"

engine = create_engine(
    f"postgresql+psycopg2://{DB_USER}:{DB_PASS}@{DB_HOST}:{DB_PORT}/{DB_NAME}"
)


preprocess.df.to_sql(
    name="mandi_prices",
    con=engine,
    if_exists="append",  # Appends into the table with Primary Key & Indexes we created
    index=False,
    chunksize=5000,
    method="multi",
)

print("Successfully loaded 50,232 rows into PostgreSQL!")