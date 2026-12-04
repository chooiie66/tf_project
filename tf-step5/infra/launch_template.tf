###########################
# web ec2 -> ASG에 의해 초기구성/ ec2 증가시 사용
###########################
resource "aws_launch_template" "web"{
    name_prefix = "${local.project}-web-"           # 고정이름-해시값 (수시로 증감을 해도 충돌 x)
    image_id    =  data.aws_ami.amazon_linux.id     # ami 리소스 조회하여 적용
    instance_type = var.instance_type               # 인스턴스 유형
    vpc_security_group_ids = [ aws_security_group.web.id ] # 보안그룹

    # ec2 인스턴스에 접속하는 방식 SSM 접속 지정(pem x) -> iam.tf
    iam_instance_profile {
        # 커스텀 구성한 role 부여 -> ec2 권한, ssm 권한을 가진 role.
        name = aws_iam_instance_profile.ec2_ssm.name
    }
    # 서버 구성 후 초기 작업 -> 쉘 스크립트를 구성 배치 (임의편성, CI/CD 없어서 배치)
    # shell script를 읽어서 -> baset64encode 처리 -> user_data 세팅 -> ec2 구성되면 자동 실행 처리
    user_data = base64encode( templatefile("${path.module}/userdata-web.sh.tftpl", 
    # 테라폼에 의해 인프라가 구성될 때 internal_alb의 dns 값을 알게 됨. -> 동적 배치 하여서 전달해야함.
    {internal_alb_dns= aws_lb.internal.dns_name})
    )
    # 태그 
    tag_specifications {
      resource_type = "instance"
      # 기존 태그 + 커스텀 내용 병합하여 태그로 재구성
      tags = merge(local.common_tags, {
        Name = "${local.project}-WEB"
        Tier = "web" 
      })
    }
    # lifecycle -> 삭제 전 생성 -> ec2 숫자 유지시 유용하게 활용 
    lifecycle {
        create_before_destroy = true
    }
}


###########################
# was ec2 -> ASG에 의해 초기구성/ ec2 증가시 사용
###########################
resource "aws_launch_template" "was"{
    name_prefix = "${local.project}-was-"           
    image_id    =  data.aws_ami.amazon_linux.id     
    instance_type = var.instance_type               
    vpc_security_group_ids = [ aws_security_group.was.id ] 

    iam_instance_profile {
        name = aws_iam_instance_profile.ec2_ssm.name
    }
    user_data = base64encode( templatefile("${path.module}/userdata-was.sh.tftpl", 
    {
      # rds 서비스를 통해서 동적으로 생성된 db의 정보 전달
      db_host = aws_db_instance.mysql.address
      db_port = aws_db_instance.mysql.port
      db_name = var.db_name
      db_user = var.db_username
    })
    )
    tag_specifications {
      resource_type = "instance"
      tags = merge(local.common_tags, {
        Name = "${local.project}-WEB"
        Tier = "web" 
      })
    }
    lifecycle {
        create_before_destroy = true
    }
}
