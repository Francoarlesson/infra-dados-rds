output "rds_endpoint" {
  description = "O endereco de ligacao para a base de dados"
  value       = aws_db_instance.banco_producao.endpoint
}