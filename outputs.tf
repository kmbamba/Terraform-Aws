output "bastion_public_ip" {
  description = "IP publique du Bastion"
  value       = aws_instance.bastion.public_ip
}

output "webserver_private_ip" {
  description = "IP privée du Web Server"
  value       = aws_instance.webserver.private_ip
}
