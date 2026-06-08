terraform {
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 5.0"
    }
  }
}

provider "google" {
  project = "your-future-gcp-project-id" # You will replace this later
  region  = "us-central1"
}

# Ingestion Bucket (Bronze Layer)
resource "google_storage_bucket" "bronze_vault" {
  name                        = "de-portfolio-bronze-vault-unique-2026"
  location                    = "us-central1" # Explicitly chosen for free-tier eligibility
  storage_class               = "STANDARD"
  uniform_bucket_level_access = true
  force_destroy               = true
}

# Dead Letter Queue Bucket (For corrupted/failed files)
resource "google_storage_bucket" "dlq_vault" {
  name                        = "de-portfolio-dlq-vault-unique-2026"
  location                    = "us-central1"
  storage_class               = "STANDARD"
  uniform_bucket_level_access = true
}

# BigQuery Dataset (Silver and Gold Layers)
resource "google_bigquery_dataset" "analytical_lake" {
  dataset_id                  = "document_intelligence"
  location                    = "US"
  description                 = "Production warehouse for parsed document metadata and embeddings"
}
