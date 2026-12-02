output "rds_sg_id" {
  value = aws_security_group.rds.id
}

output "rds_endpoint" {
  value = aws_db_instance.db.endpoint
}

output "rds_version" {
  value = aws_db_instance.db.engine_version_actual
}
