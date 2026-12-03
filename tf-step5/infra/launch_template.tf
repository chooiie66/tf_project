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
        name = aws_iam_instance_profile.ec2_ssm
    }
    # 서버 구성 후 초기 작업 -> 쉘 스크립트를 구성 배치 (임의편성, CI/CD 없어서 배치)
    user_data = base64encode( 내용 )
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
      create_before_destory = true
    }
}


###########################
# was ec2 -> ASG에 의해 초기구성/ ec2 증가시 사용
###########################
resource "aws_launch_template" "was"{
    
}
