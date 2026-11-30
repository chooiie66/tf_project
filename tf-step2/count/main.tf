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
    from_port   = 22 # 허용할 포트 범위의 시작 번호
    to_port     = 22 # 허용할 포트 범위의 끝 번호
    cidr_blocks = ["222.108.125.33/32"]
    description = "SSH"
  }
  ingress {
    protocol    = "tcp"
    from_port   = 80            # 허용할 포트 범위의 시작 번호
    to_port     = 80            # 허용할 포트 범위의 끝 번호
    cidr_blocks = ["0.0.0.0/0"] #전세계로 개방
    description = "HTTP"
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
    Name = "ai-cp2-07-ec2"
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