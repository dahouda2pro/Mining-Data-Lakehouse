import pandas as pd
from io import BytesIO
from minio import Minio
from kedro.config import OmegaConfigLoader
from kedro.framework.project import settings


def read_excel_from_minio(minio_config: dict) -> pd.DataFrame:

    conf_loader = OmegaConfigLoader(
        conf_source="conf",
        base_env="base",
        default_run_env="local",
        config_patterns=settings.CONFIG_LOADER_ARGS,
    )

    credentials = conf_loader["credentials"]["minio"]

    client = Minio(
        endpoint=minio_config["endpoint"],
        access_key=credentials["access_key"],
        secret_key=credentials["secret_key"],
        secure=minio_config.get("secure", False),
    )

    response = client.get_object(
        minio_config["bucket"],
        minio_config["object_name"],
    )

    try:
        excel_bytes = response.read()
    finally:
        response.close()
        response.release_conn()

    df = pd.read_excel(
        BytesIO(excel_bytes),
        sheet_name=minio_config.get("sheet_name", 0),
    )

    print(f"Excel loaded: {df.shape}")

    return df


def display_dataframe_info(df: pd.DataFrame):

    print("\n========== DATAFRAME INFORMATION ==========")

    print(f"\nShape: {df.shape}")

    print("\nColumns:")
    print(df.columns.tolist())

    print("\nData types:")
    print(df.dtypes)

    print("\nMissing values:")
    print(df.isnull().sum())

    print("\nDataFrame information:")
    df.info()

    print("\nStatistical summary:")
    print(df.describe(include="all"))

    print("\n========== COMPLETED ==========")