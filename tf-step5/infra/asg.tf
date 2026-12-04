###########################
# web/was 대상으로 ec2의 개수를 최소 2대 ~ 최대 4대까지 스케일링 관리하도록 구성
# 증감 기준 : CPU 측정( traffic에 나름 비례한다는 설정) -> 50% 기준 설정(임의) -> EC2 증감 -> Scaling -> 자동 처리
###########################

# 1. 증감 대상 web, was asg 각각 생성
resource "aws_autoscaling_group" "web"{
    name = "${local.project}-web-asg"
    # 평시(장애 발생시) : 2대, 트래픽 몰릴 때 최대 4대 배치
    min_size = 2
    max_size = 4
    # 기본 디자인 => 2개 가용영역이므로 최소 총 2개를 배치 적절함.
    desired_capacity = var.web_desired_capacity

    # n개 ec2는 서브넷의 가용영역별로 구성 -> 
    vpc_zone_identifier = [ for subnet in aws_subnet:web.subnet.id]
    # 로드 밸랜서 타겟 그룹 배치
    target_group_arns = [ aws_lb_target_group.web.arn]
    # 헬시 체크 확인 => ELB 지정
    health_check_type = "ELB" # 탄력적 부하 분산 서비스
    # ec2 서버 구성된 후 서비스가 즉시 안될 수 있음. -> 헬시 체크는 실패할 수 있음. -> 최초 구성/업데이트 등 이슈 
    #    -> 특정 시간까지 정상 간주
    health_check_grace_period = 180     # 3분. 설정값

    # ASG에서 ec2 구성 -> 런치 템플릿 활용 -> 필요시 찍어내듯이 구성
    launch_template {
      # 템플릿 참조 구성
      id = aws_launch_template.web.id
      version = "$Lastest"
    }
    
    # ec2가 내용이 변경되거나 , 버저 변경 등 - 교체 이슈가 발견된다면{
    instance_refresh{      
        # 이슈 발생 시 -> 순차적 처리 -> 1개 생성 -> 삭제
        strategy = "Rolling"
        # 순차 교제 조건
        preferences {
          # 순차 조ㅈ건 세부 명세 최소 성능 50% 상상승
              min_healthy_advantage = 50
          }
    }
        # 태그 
        dynamic "tag" {
          # 반복 내용이 추가된 key-value 세트가 기존 3개에서 2계위 됨.
          # MAP의 요소만큼 반복하라. merge( ) 를 통해서 요소의 수가 3 =>5로 증가.
          # 일반 리소스에서 for_each 사용 시 => 변수 명은 each로 고정됨
          # dynamic 에서 for_each 사용시 블록이름은 기존 변수명으로 사용됨
          # => dynamic "tag"로 사용 => 변수 명은 tag가 됨. 
          for_each = merge(local.common_tags, {Name = "${local.project}-ASG-WEB"
          Tier= "web"
          } )
          # 반복 생성한 블록의 내부 내용 기술
          content {
            # 현재 반복중의 map key, value
            key = tag.key 
            value = tag.value
            # ASG가 생성한 ec2에도 해당 태그로 적용할지 결정
            propagate_at_launch = true
          }
          
        }


}
resource "aws_autoscaling_group" "was"{
        name = "${local.project}-was-asg"
    min_size = 2
    max_size = 4
    desired_capacity = var.was_desired_capacity

    vpc_zone_identifier = [ for subnet in aws_subnet.app:subnet.id]
    target_group_arns = [ aws_lb_target_group.web.arn]
    health_check_type = "ELB"   # 탄력적 부하분산 서비스
    health_check_grace_period = 240 # 설정값( 백엔드 실제 -> 로드 속도가 더 소요될 가능성 큼 -> 보수적으로 더 크게 잡음) 
    launch_template {
      id = aws_launch_template.was.id
      version = "$Lastest"
    }
    instance_refresh{      
        strategy = "Rolling"
        # 순차 교제 조건
        preferences {
              min_healthy_percentage = 50
          }
    }
        # 태그 
        dynamic "tag" {
          for_each = merge(local.common_tags, {Name = "${local.project}-ASG-WEB"
          Tier= "web"
          } )
          content {
            key = tag.key 
            value = tag.value
            propagate_at_launch = true
          }
          
        }
}
# # 2. 증감 조건 -> CPU 측정 등 각각 생성 
# resource "aws_autoscaling_policy" "web_cpu"{
    
# }
# resource "aws_autoscaling_policy" "was_cpu"{
    
# }