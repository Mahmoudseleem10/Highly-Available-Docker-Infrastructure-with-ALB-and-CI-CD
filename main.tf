# 1. Security Group for Application Load Balancer (ALB)
resource "aws_security_group" "alb_sg" {
  name        = "${var.project_name}-alb-sg"
  description = "Allow public HTTP traffic to ALB"

  # Ingress: Allow inbound HTTP traffic on port 80 from anywhere
  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Egress: Allow all outbound traffic from ALB
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${var.project_name}-alb-sg"
  }
}

# 2. Security Group for EC2 Instances (Web Servers)
resource "aws_security_group" "web_sg" {
  name        = "${var.project_name}-web-sg"
  description = "Allow HTTP traffic only from ALB and SSH from anywhere"

  # Ingress: Restrict HTTP port 80 to accept traffic strictly from the ALB Security Group
  ingress {
    from_port       = 80
    to_port         = 80
    protocol        = "tcp"
    security_groups = [aws_security_group.alb_sg.id]
  }

  # Ingress: Allow SSH access on port 22 for administration
  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Egress: Allow instances to access the internet (required to install Docker and packages)
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${var.project_name}-web-sg"
  }
}
# 3. AWS EC2 Instances with Docker Installed (Web Servers)
resource "aws_instance" "web_server" {
  # count = 2 tells Terraform to launch 2 identical EC2 instances for High Availability
  count         = 2
  
  # Ubuntu 24.04 LTS AMI (Free Tier eligible in us-east-1)
  ami           = "ami-04b70fa74e45c3917" 
  instance_type = var.instance_type

  # Attach the Web Security Group we created earlier
  vpc_security_group_ids = [aws_security_group.web_sg.id]

  # User Data: A shell script that runs automatically on instance startup
  user_data = <<-EOF
              #!/bin/bash
              # Update packages and install Docker
              apt-get update -y
              apt-get install -y docker.io
              
              # Start and enable Docker service
              systemctl start docker
              systemctl enable docker
              
              # Run a sample Nginx web server inside a Docker container on port 80
              docker run -d -p 80:80 --name my-web-app nginx
              
              # Overwrite default nginx page to show which server is responding (For Testing ALB)
              docker exec my-web-app sh -c 'echo "<h1>Welcome to Mahmoud Selim Infrastructure - Server ${count.index + 1}</h1>" > /usr/share/nginx/html/index.html'
              EOF

  # Tags: Dynamic naming for each instance (Server-1 and Server-2)
  tags = {
    Name = "${var.project_name}-server-${count.index + 1}"
  }
}
# 4. Application Load Balancer (ALB)
resource "aws_lb" "project_alb" {
  name               = "${var.project_name}-alb"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [aws_security_group.alb_sg.id]
  subnets            = ["subnet-xxxxxxxxxxxxxxxxx", "subnet-yyyyyyyyyyyyyyyyy"] # دول هنشيل الـ x ونحط أرقامهم الحقيقية وقت الـ Apply

  tags = {
    Name = "${var.project_name}-alb"
  }
}

# 5. ALB Target Group (Where the traffic will be routed)
resource "aws_lb_target_group" "alb_tg" {
  name        = "${var.project_name}-tg"
  port        = 80
  protocol    = "HTTP"
  vpc_id      = "vpc-xxxxxxxxxxxxxxxxx" # ده برضه هنحط رقمه الحقيقي وقت الـ Apply

  health_check {
    path                = "/"
    port                = "80"
    protocol            = "HTTP"
    healthy_threshold   = 2
    unhealthy_threshold = 2
    timeout             = 3
    interval            = 30
  }
}

# 6. ALB Listener (Listens on port 80 and forwards to Target Group)
resource "aws_lb_listener" "front_end" {
  load_balancer_arn = aws_lb.project_alb.arn
  port              = "80"
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.alb_tg.arn
  }
}

# 7. Target Group Attachment (Registering the 2 EC2 instances into the Target Group)
resource "aws_lb_target_group_attachment" "tg_attachment" {
  count            = 2
  target_group_arn = aws_lb_target_group.alb_tg.arn
  target_id        = aws_instance.web_server[count.index].id
  port             = 80
}