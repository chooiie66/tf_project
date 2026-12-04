##################################
# web/was 대상으로 ec2의 개수를 최소 2대 ~ 최대 4대까지 스케일링 관리하도록 구성
# 증감 기준 : CPU 측정(트레픽에 나름 비례한다는 설정) -> 50% 기준 설정(임의) -> EC2 증감 -> Scaling -> 자동처리
####################################

# 1. 증감 대상 web, was asg 각각 생성
resource "aws_autoscaling_group" "web" {
    name = "${local.project}-web-asg"
    # 평시(장애 발생시) 2대, 트레픽 몰릴때는 최대 4대 배치
    min_size = 2
    max_size = 4
    # 기본 디자인 -> 2개 가용영역 이므로 최소 총 2개를 배치 적절함
    desired_capacity = var.web_desired_capacity

    # n개의 ec는 서브넷의 가용영역별로 구성 
    vpc_zone_identifier = [ for subnet in aws_subnet.app: subnet.id ]
    # 로드벨런서 타겟 그룹 배치
    target_group_arns   = [ aws_lb_target_group.web.arn ]
    # 헬시 체크 타입 => ELB 지정
    health_check_type = "ELB" # 탄력적 부하 분산 서비스
    # ec2 서버 구성된 후 서비스를 즉시 않될수 있음 -> 헬스 체크는 실패 할 수 있음 -> 최초 구성/업데이트 등 이슈->특정 시간까지 정상 간주
    health_check_grace_period = 180 # 설정값

    # ASG에서 Ec2 구성 -> 런치 템플릿 활용 -> 필요시 찍어내듯이 구성
    launch_template {
      # 템플릿 참조 구성
      id = aws_launch_template.web.id
      version = "$Latest"
    }

    # ec2가 내용이 변경되거나, 버전 변경괴는등 -> 교체 이슈가 발생한다면
    instance_refresh {
      # 이슈 발생시 -> 순차적 처리 -> (1개 생성 -> 1개 삭제)
      strategy = "Rolling"
      # 순차 교체 세부 조건
      preferences {
        # 최소 50% 성능 유지(기준 제시)
        min_healthy_percentage = 50 # 설정값
      }
    }
    # 태그    
    dynamic "tag" {
      # 반복 내용이 추가된 (key-value 세트가 기존 3개에서 +2개 추가됨)
      # Map의 요소만큼 반복하라. merge()를 통해서 요소의 수가 3=>5로 증가
      # 일반 리소스에서 for_each 사용시 => 변수명은 each로 고정됨
      # dynamic에서 for_each 사용시 블록 이름은 기존 변수명으로 사용됨 => dynamic "tag"로 사용 => 변수명은 tag가 됨
      for_each = merge( local.common_tags, {
        Name = "${local.project}-ASG-WEB"
        Tier = "web"
      })
      # 반복 생성한 블록의 내부 내용 기술
      content {
        # 현재 반복중이 Map key, value
        key = tag.key
        value = tag.value
        # ASG가 생성하는 ec2에도 해당 태그르 적용할지 결정 요소
        propagate_at_launch = true
      }
    }

}
resource "aws_autoscaling_group" "was" { 
    name = "${local.project}-was-asg"
    min_size = 2
    max_size = 4
    desired_capacity = var.was_desired_capacity

    vpc_zone_identifier = [ for subnet in aws_subnet.app: subnet.id ]
    target_group_arns   = [ aws_lb_target_group.was.arn ]
    health_check_type   = "ELB" # 탄력적 부하 분산 서비스
    health_check_grace_period = 240 # 설정값 (백엔드 실제->로드 속도가 더 소요될 가능성이 큼, 보수적으로 더 크게 잡음)

    launch_template {
      id = aws_launch_template.was.id
      version = "$Latest"
    }

    instance_refresh {
      strategy = "Rolling"
      preferences {
        min_healthy_percentage = 50 # 설정값
      }
    }
    dynamic "tag" {
      for_each = merge( local.common_tags, {
        Name = "${local.project}-ASG-WAS"
        Tier = "was"
      })
      content {
        key = tag.key
        value = tag.value
        propagate_at_launch = true
      }
    }
}

# # 2. 증감 조건 -> CPU 측정등 각각 생성
resource "aws_autoscaling_policy" "web_cpu" {  
    name = "${local.project}-web-cpu-50"
    # 정책을 생성하여서 특정 ASG에 연결
    autoscaling_group_name = aws_autoscaling_group.web.name
    # 정책타입 : 목표 추적 방식으로 스케일링 처리
    policy_type = "TargetTrackingScaling"
    # 설정 목표, 판단의 기준 명시
    target_tracking_configuration {
      # 평가기준
      predefined_metric_specification {
        # AWS ASG가 판단하는 지표 => CPU  사용량의 평균값
        predefined_metric_type = "ASGAverageCPUUtilization"  
      }
      # Ec2 2대 => 각각 사용량이 60%, 45% => 평균 => 50% 초과 => 경보, 로그 검토 => 증가시킴(빠르게)
      # Ec2 4대 => 각각 사용량이 20% => 평균 20% => 50% 이하 => 경보, 로그 검토 => 감소시킴(보수적)
      target_value = 50
    }
}
resource "aws_autoscaling_policy" "was_cpu" {  
    name = "${local.project}-was-cpu-50"
    autoscaling_group_name = aws_autoscaling_group.was.name
    policy_type = "TargetTrackingScaling"
    target_tracking_configuration {
      predefined_metric_specification {
        predefined_metric_type = "ASGAverageCPUUtilization"  
      }
      target_value = 50
    }
}