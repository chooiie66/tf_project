data "aws_vpc" "default" {
  default = true
}
data "aws_subnets" "default" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.default.id]
  }
}
resource "aws_security_group" "ai-cp2-07-sg" {
  name        = "ai-cp2-07-sg"
  description = "ai-cp2-07 security_group"
  vpc_id      = data.aws_vpc.default.id
  ingress {
    protocol    = "tcp"
    from_port   = 22 
    to_port     = 22 
    cidr_blocks = ["0.0.0.0/0"]
    #description = "SSH"
  }
  ingress {
    protocol    = "tcp"
    from_port   = 80            
    to_port     = 80            
    cidr_blocks = ["0.0.0.0/0"] 
    #description = "HTTP"
  }
  ingress {
    protocol    = "tcp"
    from_port   = 443
    to_port     = 443 
    cidr_blocks = ["0.0.0.0/0"]
    #description = "HTTPS"
  }
  egress {
    protocol    = "-1"
    from_port   = 0
    to_port     = 0
    cidr_blocks = ["0.0.0.0/0"]
  }
}
data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["amazon"]
  filter {
    name   = "name"
    values = ["al2023-ami-*"]

  }
  filter {
    name   = "architecture"
    values = ["x86_64"]
  }
}
resource "aws_instance" "ai-cp2-07-ec2" {
  tags = {
    Name = "ai-cp2-07-ec2-${count.index+1}"
  }
  ami                    = data.aws_ami.amazon_linux.id
  instance_type          = var.instance_type
  key_name               = var.key_name
  subnet_id              = data.aws_subnets.default.ids[0] #a동,b동,c동,d동 중 a동 선택.
  vpc_security_group_ids = [aws_security_group.ai-cp2-07-sg.id]
  # 동일 스펙의 ec2를 n개 구성하고 싶다면 count=n
  count = 2
}


# resource "aws_eip" "ai-cp2-07-eip" {
#   instance = aws_instance.ai-cp2-07-ec2.id
#   domain = "vpc"
# }