variable "aws_region" {
  description = "Região AWS onde os recursos serão criados"
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Nome do projeto, usado em tags e nomes de recursos"
  type        = string
  default     = "portfolio-web-server"
}

variable "instance_type" {
  description = "Tipo da instância EC2"
  type        = string
  default     = "t3.micro"
}

variable "my_ip" {
  description = "Seu IP público pra acesso SSH (formato CIDR)"
  type        = string
}

variable "ssh_key_name" {
  description = "Nome da Key Pair já criada no console AWS"
  type        = string
}