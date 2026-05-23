# 1. Mapear a VPC padrão da AWS para usarmos as suas sub-redes
resource "aws_default_vpc" "default" {}

resource "aws_default_subnet" "subnet_az1" {
  availability_zone = "us-east-1a"
}

resource "aws_default_subnet" "subnet_az2" {
  availability_zone = "us-east-1b"
}

# 2. Criar o Grupo de Sub-redes obrigatório para o RDS
resource "aws_db_subnet_group" "rds_subnets" {
  name       = "grupo-subnets-rds"
  subnet_ids = [aws_default_subnet.subnet_az1.id, aws_default_subnet.subnet_az2.id]

  tags = {
    Name = "Meu Grupo de Sub-redes RDS"
  }
}

# 3. Criar o Security Group (Firewall) para trancar o acesso à Base de Dados
resource "aws_security_group" "sg_rds" {
  name        = "sg_banco_dados"
  description = "Controla o trafego de entrada na base de dados"
  vpc_id      = aws_default_vpc.default.id

  # Inbound Rule: Permite apenas tráfego na porta 3306 (Padrão do MySQL)
  ingress {
    from_port   = 3306
    to_port     = 3306
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"] # Em produção, aqui colocarias apenas o IP da sua EC2
  }
}

# 4. Provisionar a Instância do Amazon RDS
resource "aws_db_instance" "banco_producao" {
  allocated_storage    = 20
  db_name              = "db_producao"
  engine               = "mysql"
  engine_version       = "8.0"
  instance_class       = "db.t3.micro"
  username             = "admin_user"
  password             = "PalavraPasseSegura2026" # Lembra-te de usar sensitive depois!
  db_subnet_group_name = aws_db_subnet_group.rds_subnets.name
  vpc_security_group_ids = [aws_security_group.sg_rds.id]
  skip_final_snapshot  = true
}