# Lab EC2 Bastion — Terraform

## Description
Déploiement d'une architecture Bastion Host + Web Server sur AWS
en utilisant Terraform (Infrastructure as Code).

---

## Architecture
Internet
↓
Bastion Host (EC2 public)  ← connexion SSH depuis Internet
↓
Web Server (EC2 privé)     ← accessible uniquement depuis le Bastion

---

## Prérequis
- AWS CLI installé et configuré (`aws configure`)
- Terraform installé
- Un compte AWS avec un utilisateur IAM

---

## Structure des fichiers

### providers.tf
Déclare les outils que Terraform va utiliser.
- Indique à Terraform d'utiliser le plugin AWS version 5.x
- Configure la région AWS depuis les variables

### variables.tf
Déclare toutes les variables du projet.
- `aws_region` : région AWS (défaut: us-east-1)
- `project_name` : préfixe pour nommer toutes les ressources
- `key_name` : nom de la clé SSH sur AWS

### main.tf
Fichier principal — contient toutes les ressources AWS à créer.

| Ressource | Description |
|---|---|
| `aws_vpc` | Réseau virtuel isolé sur AWS |
| `aws_subnet public` | Sous-réseau accessible depuis Internet |
| `aws_subnet private` | Sous-réseau isolé, accès interne uniquement |
| `aws_internet_gateway` | Porte d'entrée vers Internet |
| `aws_route_table` | Règles de routage du réseau |
| `aws_security_group bastion` | Firewall — autorise SSH depuis Internet |
| `aws_security_group webserver` | Firewall — autorise SSH depuis Bastion uniquement |
| `aws_ami` | Récupère automatiquement la dernière Amazon Linux 2 |
| `aws_instance bastion` | EC2 dans le subnet public |
| `aws_instance webserver` | EC2 dans le subnet privé avec Apache installé |

### outputs.tf
Affiche les informations importantes après `terraform apply`.
- IP publique du Bastion pour se connecter en SSH
- IP privée du Web Server pour y accéder depuis le Bastion

---

## Étapes réalisées

### 1. Installation des outils
```bash
# AWS CLI
curl "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o "awscliv2.zip"
unzip awscliv2.zip
sudo ./aws/install

# Terraform
wget -O - https://apt.releases.hashicorp.com/gpg | sudo gpg --dearmor -o /usr/share/keyrings/hashicorp-archive-keyring.gpg
echo "deb [signed-by=/usr/share/keyrings/hashicorp-archive-keyring.gpg] https://apt.releases.hashicorp.com $(lsb_release -cs) main" | sudo tee /etc/apt/sources.list.d/hashicorp.list
sudo apt update && sudo apt install terraform -y
```

### 2. Configuration AWS CLI
```bash
aws configure
# Access Key ID     : AKIA...
# Secret Access Key : xxxxxx
# Region            : us-east-1
# Output format     : json

# Vérification
aws sts get-caller-identity
```

### 3. Création de la clé SSH
```bash
mkdir -p ~/.ssh
aws ec2 create-key-pair \
  --key-name lab-ec2-bastion-key \
  --query 'KeyMaterial' \
  --output text > ~/.ssh/lab-ec2-bastion-key.pem
chmod 400 ~/.ssh/lab-ec2-bastion-key.pem
```

### 4. Déploiement Terraform
```bash
# Initialiser (télécharge le plugin AWS)
terraform init

# Vérifier ce qui va être créé
terraform plan

# Créer l'infrastructure sur AWS
terraform apply
```

### 5. Connexion au Bastion
```bash
ssh -i ~/.ssh/lab-ec2-bastion-key.pem ec2-user@<bastion_public_ip>
```

### 6. Connexion au Web Server depuis le Bastion
```bash
# Copier la clé sur le Bastion
scp -i ~/.ssh/lab-ec2-bastion-key.pem \
  ~/.ssh/lab-ec2-bastion-key.pem \
  ec2-user@<bastion_public_ip>:~/.ssh/

# Depuis le Bastion
chmod 400 ~/.ssh/lab-ec2-bastion-key.pem
ssh -i ~/.ssh/lab-ec2-bastion-key.pem ec2-user@<webserver_private_ip>
```

### 7. Destruction de l'infrastructure
```bash
terraform destroy
```

---

## Concepts appris

- **VPC** : réseau virtuel privé sur AWS
- **Subnet public/privé** : segmentation du réseau
- **Internet Gateway** : connexion entre VPC et Internet
- **Security Group** : firewall au niveau instance
- **Bastion Host** : serveur de rebond sécurisé
- **Terraform IaC** : infrastructure décrite en code
- **terraform init/plan/apply/destroy** : cycle de vie Terraform

---

## Auteur
Bamba — Portfolio DevOps
