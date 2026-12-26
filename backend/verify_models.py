from sqlalchemy import inspect

from app.core.database import engine, Base
from app.models import *


def verify_models():
    inspector = inspect(engine)

    database_tables = set(inspector.get_table_names())
    model_tables = set(Base.metadata.tables.keys())

    print("\n========== TABLE VERIFICATION ==========")

    missing_tables = model_tables - database_tables

    if missing_tables:
        print("Missing tables:", missing_tables)
    else:
        print("All model tables exist in MySQL.")

    print("\n========== COLUMN VERIFICATION ==========")

    for table_name, table in Base.metadata.tables.items():

        if table_name not in database_tables:
            continue

        database_columns = {
            column["name"]
            for column in inspector.get_columns(table_name)
        }

        model_columns = {
            column.name
            for column in table.columns
        }

        missing_columns = model_columns - database_columns

        if missing_columns:
            print(f"{table_name}: Missing columns {missing_columns}")
        else:
            print(f"{table_name}: Columns verified")

    print("\n========== VERIFICATION COMPLETE ==========")


if __name__ == "__main__":
    verify_models()