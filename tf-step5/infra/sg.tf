###########################
# 보안 그룹 : ALB, web, internal ALB, was, RDS
###########################

# ALB : Public ALB : 인바운드 80 port 
resource "aws_security_group" "public_lab"{
    vpc_id = aws_vpc.main.id
    name = "${local.project}-Public-alb-sg"
    tags = {
        Name = "${local.project}-public-alb-sg"
    }
    ingress{
        description = "HTTP from internet"
        protocol    = "tcp"
        from_port   = 80
        to_port     = 80
        cidr_blocks = ["0.0.0.0/0"]
    }  
    egress {
    protocol    = "-1"
    from_port   = 0
    to_port     = 0
    cidr_blocks = ["0.0.0.0/0"]
  }
}
# web : 인바운드 80 port
resource "aws_security_group" "web"{
    vpc_id = aws_vpc.main.id
    name = "${local.project}-Web-sg"
    tags = {
        Name = "${local.project}-web-sg"
    }
    ingress{
        description = "HTTP from public ALB"
        protocol    = "tcp"
        from_port   = 80
        to_port     = 80
        # cidr_blocks = ["0.0.0.0/0"]
        # public_ALB의 보안그룹을 지정 -> 접근성 제한
        security_groups = [aws_security_group.public_lab.id]
    }  
    egress {
    protocol    = "-1"
    from_port   = 0
    to_port     = 0
    cidr_blocks = ["0.0.0.0/0"]
    }
}
# internal ALB : 인바운드 8000 port
resource "aws_security_group" "internal_ALB"{
    vpc_id = aws_vpc.main.id
    name = "${local.project}-Internal-ALB-sg"
    tags = {
        Name = "${local.project}-internal-ALB-sg"
    }
    ingress{
        description = "HTTP from web"
        protocol    = "tcp"
        from_port   = 8000
        to_port     = 8000
        # cidr_blocks = ["0.0.0.0/0"]
        # web의 보안그룹을 지정 -> 접근성 제한
        security_groups = [aws_security_group.web.id]
    }  
    egress {
    protocol    = "-1"
    from_port   = 0
    to_port     = 0
    cidr_blocks = ["0.0.0.0/0"]
    }

}
# was : 인바운드 8000 port
resource "aws_security_group" "was"{
    vpc_id = aws_vpc.main.id
    name = "${local.project}-Was-sg"
    tags = {
        Name = "${local.project}-was-sg"
    }
    ingress{
        description = "application traffic from internal ALB"
        protocol    = "tcp"
        from_port   = 8000
        to_port     = 8000
        # cidr_blocks = ["0.0.0.0/0"]
        # internal ALB의 보안그룹을 지정 -> 접근성 제한
        security_groups = [aws_security_group.internal_ALB.id]
    }  
    egress {
    protocol    = "-1"
    from_port   = 0
    to_port     = 0
    cidr_blocks = ["0.0.0.0/0"]
    }
}
# rds : 인바운드 3306 port
resource "aws_security_group" "rds"{
    vpc_id = aws_vpc.main.id
    name = "${local.project}-Rds-sg"
    tags = {
        Name = "${local.project}-rds-sg"
    }
    ingress{
        description = "mysql traffic from was"
        protocol    = "tcp"
        from_port   = 3306
        to_port     = 3306
        # cidr_blocks = ["0.0.0.0/0"]
        # was 보안그룹을 지정 -> 접근성 제한
        security_groups = [aws_security_group.was.id]
    }  
    egress {
    protocol    = "-1"
    from_port   = 0
    to_port     = 0
    cidr_blocks = ["0.0.0.0/0"]
    }
}