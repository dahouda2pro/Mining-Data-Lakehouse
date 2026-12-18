"""Project pipelines."""

from mining_data_lakehouse.pipelines.data_ingestion.pipeline import create_pipeline


def register_pipelines():
    data_ingestion_pipeline = create_pipeline()

    return {
        "__default__": data_ingestion_pipeline,
        "data_ingestion": data_ingestion_pipeline,
    }