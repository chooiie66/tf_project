data "aws_vpc" "default" {
  default = true
}
data "aws_subnets" "default" {
  # 암묵적으로 vpc 먼저 구성되어야 참조 가능.
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.default.id]
  }
}
# resource "aws_security_group" "ai-cp2-07-sg" {
#   name        = "ai-cp2-07-sg"
#   description = "ai-cp2-07 security_group"
#   vpc_id      = data.aws_vpc.default.id
#   ingress {
#     protocol    = "tcp"
#     from_port   = 22 
#     to_port     = 22 
#     cidr_blocks = ["0.0.0.0/0"]
#     #description = "SSH"
#   }
#   ingress {
#     protocol    = "tcp"
#     from_port   = 80            
#     to_port     = 80            
#     cidr_blocks = ["0.0.0.0/0"] 
#     #description = "HTTP"
#   }
#   ingress {
#     protocol    = "tcp"
#     from_port   = 443
#     to_port     = 443 
#     cidr_blocks = ["0.0.0.0/0"]
#     #description = "HTTPS"
#   }
#   egress {
#     protocol    = "-1"
#     from_port   = 0
#     to_port     = 0
#     cidr_blocks = ["0.0.0.0/0"]
#   }
# }

# 다이나믹 적용
locals{
  ports = [22,80,443]
}
resource "aws_security_group" "ai-cp2-07-sg" {
  name        = "ai-cp2-07-sg"
  description = "ai-cp2-07 security_group"
  vpc_id      = data.aws_vpc.default.id

  dynamic "ingress"{
    for_each = local.ports # 값의 개수만큼 반복 => 3회
    content{
      protocol = "tcp"  # 고정하려면 hard cording
      # dynamic ingress => ingress
      from_port   = ingress.value   # 22 -> 80 -> 443 순으로 반복
      to_port     = ingress.value
      cidr_blocks = ["0.0.0.0/0"] # 고정
    }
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
  # 명시적으로 선언 => ec2 만들기 전에 보안 그룹이 먼저 생성된다! 라는 의미.
  depends_on = [ aws_security_group.ai-cp2-07-sg ]
  tags = {
    Name = "ai-cp2-07-ec2-${count.index+1}"
  }
  ami                    = data.aws_ami.amazon_linux.id
  instance_type          = var.instance_type
  key_name               = var.key_name
  # 암묵적 선언, 서브넷이 먼저 생성되어있어야 함 -> 그래야 ID를 쓸 수 있음

  subnet_id              = data.aws_subnets.default.ids[0] #a동,b동,c동,d동 중 a동 선택.
  vpc_security_group_ids = [aws_security_group.ai-cp2-07-sg.id]
  # 동일 스펙의 ec2를 n개 구성하고 싶다면 count=n
  count = 2
}


# resource "aws_eip" "ai-cp2-07-eip" {
#   instance = aws_instance.ai-cp2-07-ec2.id
#   domain = "vpc"
#   # EIP 삭제하지 않는다. 
#   lifecycle {
#     prevent_destroy = true
#   }
# }

# 워크 스페이스 실습
locals{
  instance_types = {
    # 상태값을 키로 설정, 실습을 위해서 구분했음
    dev = "t3.micro"
    test = "t3.small"
    prod = "t3.medium"
  }
}

resource "aws_instance" "web"{
  ami = data.aws_ami.amazon_linux.id
  instance_type = local.instance_types[ terraform.workspace ]
  tags = {
    Name= "web-${terraform.workspace}"
  }
}