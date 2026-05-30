variable "aws_region" {
  description = "Région AWS"
  default     = "us-east-1"
}

variable "project_name" {
  description = "Nom du projet"
  default     = "lab-ec2-bastion"
}

variable "key_name" {
  description = "Nom de la clé SSH sur AWS"
  default     = "lab-ec2-bastion-key"
}
