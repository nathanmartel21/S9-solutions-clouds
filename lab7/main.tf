terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.0"
    }
  }
}

provider "aws" {
  region     = var.region
  access_key = var.access_key
  secret_key = var.secret_key
}

# Suffixe aléatoire : un nom de bucket doit être unique dans le monde entier
resource "random_id" "suffix" {
  byte_length = 4
}

resource "aws_s3_bucket" "lab" {
  bucket = "${var.prefix}-lab7-${random_id.suffix.hex}"
  force_destroy = true

  tags = {
    Pair = var.prefix
    Lab  = "lab7"
  }
}

# Bloquer tout accès public
resource "aws_s3_bucket_public_access_block" "lab" {
  bucket = aws_s3_bucket.lab.id

  block_public_policy = true
  restrict_public_buckets = true
}

# Désactiver les ACL : le propriétaire du bucket possède tous les objets
resource "aws_s3_bucket_ownership_controls" "lab" {
  bucket = aws_s3_bucket.lab.id

  rule {
    object_ownership = "BucketOwnerEnforced"
  }
}

# Chiffrement par défaut SSE-S3
resource "aws_s3_bucket_server_side_encryption_configuration" "lab" {
  bucket = aws_s3_bucket.lab.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

# Versioning
resource "aws_s3_bucket_versioning" "lab" {
  bucket = aws_s3_bucket.lab.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_lifecycle_configuration" "lab" {
  bucket = aws_s3_bucket.lab.id

  rule {
    id = "cleanup"
    status = "Enabled"

    filter {}

    # Anciennes versions supprimées 7 jours après avoir été remplacées
    noncurrent_version_expiration {
      noncurrent_days = 7
    }

    # Supprimer les delete markers qui ne cachent plus aucune version
    expiration {
      expired_object_delete_marker = true
    }

    # Abandonner les uploads en plusieurs parties non terminés
    abort_incomplete_multipart_upload {
      days_after_initiation = 1
    }
  }

  depends_on = [aws_s3_bucket_versioning.lab]
}
