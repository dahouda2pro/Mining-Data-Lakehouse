1. python3.12 -m venv .venv
2. source .venv/bin/activate
3. Install packages 
  pip install --upgrade pip
  pip install kedro==1.0.0
  pip install pandas openpyxl minio python-dotenv

4. Check the installations:
    kedro --version
    python -c "import pandas, minio, openpyxl; print('All dependencies installed')"

5. First, verify that MinIO is running:
    curl -I http://localhost:9000

6. Verify the structure
    ls -la

7. sudo apt install tree -y
    tree -L 3
    tree src/mining_data_lakehouse

8. Create the pipeline using Kedro
    kedro pipeline create data_ingestion
![alt text](image.png)

9. nspect the generated structure
    tree src/mining_data_lakehouse/pipelines

10. Verify pipeline registration
    kedro registry list
# 
12. Implement Node 1: Read Excel from MinIO 

1. Configure MinIO parameters
- nano conf/local/credentials.yml
- nano conf/base/parameters.yml

# Connect both nodes
- nano src/mining_data_lakehouse/pipelines/data_ingestion/pipeline.py

1. Verify pipeline registration
    kedro registry list

kedro run --pipeline=data_ingestion

Pipeline Vizualisation
# pip install kedro-viz
- kedro viz run


