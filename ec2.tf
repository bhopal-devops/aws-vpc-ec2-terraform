# Automatically fetch the latest Amazon Linux 2023 AMI (No hardcoded AMI IDs)
data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-*-x86_64"]
  }
}

# Security Group for Web Server
resource "aws_security_group" "web_sg" {
  name        = "${var.project_name}-web-sg"
  description = "Allow HTTP web traffic and restricted SSH"
  vpc_id      = aws_vpc.main.id

  ingress {
    description = "HTTP from Internet"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Note: In production, restrict SSH (port 22) to your office/bastion IP or use AWS SSM Session Manager
  ingress {
    description = "SSH access (replace with your IP in production)"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["10.0.0.0/16"]
  }

  egress {
    description = "Allow all outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name      = "${var.project_name}-web-sg"
    Project   = var.project_name
    ManagedBy = "Terraform"
  }
}

# EC2 Web Server Instance with Nginx auto-installed
resource "aws_instance" "web_server" {
  ami                    = data.aws_ami.amazon_linux.id
  instance_type          = var.instance_type
  subnet_id              = aws_subnet.public.id
  vpc_security_group_ids = [aws_security_group.web_sg.id]

  user_data = <<-EOF
              #!/bin/bash
              dnf update -y
              dnf install -y nginx
              systemctl start nginx
              systemctl enable nginx
              echo "<h1>Deployed via Terraform by Bhopal Singh Rawat</h1>" > /usr/share/nginx/html/index.html
              EOF

  tags = {
    Name        = "${var.project_name}-web-server"
    Project     = var.project_name
    Environment = "Production"
    ManagedBy   = "Terraform"
  }
}
