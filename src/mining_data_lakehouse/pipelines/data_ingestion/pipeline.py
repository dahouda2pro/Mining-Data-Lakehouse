"""
This is a boilerplate pipeline 'data_ingestion'
generated using Kedro 1.0.0
"""

from kedro.pipeline import node, Pipeline, pipeline  # noqa
from .nodes import (read_excel_from_minio, display_dataframe_info,)


def create_pipeline(**kwargs):
    return Pipeline([
        node(
            func=read_excel_from_minio,
            inputs="params:minio",
            outputs="raw_excel_df",
            name="read_excel_from_minio_node",
            ),
        node(
            func=display_dataframe_info,
            inputs="raw_excel_df",
            outputs=None,
            name="display_dataframe_info_node"
        ),
    ])
