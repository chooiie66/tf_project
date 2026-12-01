
resource "aws_security_group" "ai-cp2-07-sg" {
  name        = "ai-cp2-07-sg"
  description = "ai-cp2-07 security_group"
  # TODO 커스텀 vpc로 교체
  vpc_id      = aws_vpc.ai-cp2-07-vpc.id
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
  egress {
    protocol    = "-1"
    from_port   = 0
    to_port     = 0
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_instance" "ai-cp2-07-ec2" {
  depends_on = [ aws_security_group.ai-cp2-07-sg ]
  tags = {
    Name = "ai-cp2-07-ec2-${count.index+1}"
  }
  ami                    = data.aws_ami.amazon_linux.id
  instance_type          = var.instance_type
  key_name               = var.key_name

  # 커스텀 VPC의 서브넷으로 지정, ec2 리소스가 위치할 서브넷 지정
  subnet_id              = aws_subnet.public.id
  vpc_security_group_ids = [aws_security_group.ai-cp2-07-sg.id]
  # ec2 생성 후 초기 수행 스크립트 작성
  # #!/bin/bash : bash 쉘을 이용하여 아래 명령 수행해라. 
  # 아마존 리눅스 (레드햇 계열) -> 패키지 관리자 (dnf)
  # <<- EOF : EOF 여러줄 문자열을 한번에 스크립트 혹은 파일로 전달함.
  # ec2-instance-connect : 브라우저에서 ec2에 접속시 필요한 패키지
  user_data = <<- EOF
    #!/bin/bash
    dnf install -y ec2-instance-connect
  EOF
}


locals{
  instance_types = {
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

