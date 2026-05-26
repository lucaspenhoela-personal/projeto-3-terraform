output "instance_id" {
  description = "ID da instância EC2 criada"
  value       = aws_instance.web.id
}

output "public_ip" {
  description = "IP público da instância"
  value       = aws_instance.web.public_ip
}

output "public_dns" {
  description = "DNS público da instância"
  value       = aws_instance.web.public_dns
}

output "website_url" {
  description = "URL do site"
  value       = "http://${aws_instance.web.public_ip}"
}

output "ssh_command" {
  description = "Comando pra conectar via SSH"
  value       = "ssh -i ~/.ssh/${var.ssh_key_name}.pem ubuntu@${aws_instance.web.public_ip}"
}