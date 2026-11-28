resource "random_id" "s" {
  byte_length = 3
}

resource "aws_s3_bucket" "lab_public" {
  bucket        = "cs-lab-public-${random_id.s.hex}"
  force_destroy = true
  tags = {
    data = var.lab_data_tag
    env  = "dev"
  }
}

resource "aws_s3_bucket_public_access_block" "lab_public" {
  bucket                  = aws_s3_bucket.lab_public.id
  block_public_acls       = false
  ignore_public_acls      = false
  block_public_policy     = false
  restrict_public_buckets = false
}

output "lab_bucket" {
  value = aws_s3_bucket.lab_public.id
}
