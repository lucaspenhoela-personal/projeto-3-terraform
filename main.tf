# ============================================
# Data sources — buscar info já existente
# ============================================

# Pega a AMI mais recente do Ubuntu 24.04 LTS
data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"] # Canonical (oficial Ubuntu)

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

# Pega a VPC default
data "aws_vpc" "default" {
  default = true
}

# ============================================
# Security Group
# ============================================

resource "aws_security_group" "web" {
  name        = "${var.project_name}-sg"
  description = "SSH do meu IP e HTTP pra qualquer um"
  vpc_id      = data.aws_vpc.default.id

  ingress {
    description = "SSH"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.my_ip]
  }

  ingress {
    description = "HTTP"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description = "Allow all outbound"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name    = "${var.project_name}-sg"
    Project = var.project_name
  }
}

# ============================================
# EC2 Instance
# ============================================

resource "aws_instance" "web" {
  ami                    = data.aws_ami.ubuntu.id
  instance_type          = var.instance_type
  key_name               = var.ssh_key_name
  vpc_security_group_ids = [aws_security_group.web.id]

  user_data = <<-EOF
              #!/bin/bash
              set -e
              LOG=/var/log/setup.log
              echo "[$(date)] Iniciando setup" | tee -a $LOG

              apt update -y >> $LOG 2>&1
              apt install -y nginx >> $LOG 2>&1
              systemctl enable nginx
              systemctl start nginx

              cat > /var/www/html/index.html << 'HTML'
              <!DOCTYPE html>
              <html lang="pt-BR">
              <head><title>Web Server via Terraform</title></head>
              <body style="font-family:sans-serif;background:#232f3e;color:#fff;padding:40px;">
                  <h1 style="color:#ff9900;">Provisionado via Terraform!</h1>
                  <p>Toda a infra desta página foi descrita em código.</p>
              </body>
              </html>
              HTML

              echo "[$(date)] Setup concluído" | tee -a $LOG
              EOF

  tags = {
    Name    = "${var.project_name}-instance"
    Project = var.project_name
  }
}