# Multimodal RAG Knowledge Graph & Analytical Lake (Batch ELT)

A serverless, end-to-end batch data engineering pipeline designed to ingest, process, and enrich unstructured documents (PDFs, images) into a vector-searchable analytical data warehouse. Built 100% within the GCP Always Free Tier constraints.

## 🏗️ System Architecture
- **Ingestion (Bronze):** Cloud Storage Event notifications + Serverless Cloud Functions (2nd Gen).
- **Processing (Silver):** Document AI (Layout Parser) + Vertex AI (`text-embedding-004`) for inline semantic generation.
- **Warehouse & Transformation (Gold):** BigQuery Vector Search + dbt Core for table formatting and schema alignment.

## 💡 Production Engineering Framework (L4/L5 Design Decisions)
### 1. Cost Optimization & Partition Strategy
Instead of using dedicated vector databases, this architecture utilizes native **BigQuery Vector Search** to eliminate flat-rate instance compute costs. Tables are partitioned by `ingestion_date` and clustered by high-cardinality metadata keys (`document_type`) to drastically limit bytes scanned during operational searches.

### 2. Failure Recovery & Idempotency
- **Deduplication:** Source documents are processed using an explicit SHA-256 content hashing payload strategy. This guarantees that duplicate execution triggers utilize SQL `MERGE` statements, preventing data duplication in downstream analytical reporting layers.
- **Dead-Letter Storage:** Corrupted files or parsing execution timeouts route payloads seamlessly into a isolated `gs://dead-letter-box` directory paired with Google Cloud Logging alert policies.

## 🚀 Deployment Instructions
1. Clone this repository.
2. Run `cd terraform && terraform apply` to build the infrastructure layout.
3. Deploy the processing worker via `gcloud functions deploy`.
4. Run `dbt run` locally to initialize the semantic schema configurations inside BigQuery.
