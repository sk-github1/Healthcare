output "reports_bucket" { value = aws_s3_bucket.reports.bucket }
output "connector_public_ip" { value = aws_instance.connector.public_ip }
output "db_endpoint" { value = aws_db_instance.fhir.address }
output "kms_key_arn" { value = aws_kms_key.s3_key.arn }
