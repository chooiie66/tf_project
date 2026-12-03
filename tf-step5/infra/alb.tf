###########################################################
# public ALB : internet <-> ALB <-> WEB ASG auto scale group
###########################################################


# 1. LB 생성
resource "aws_lb" "public" {
    load_balancer_type = "application"
    name = "${local.project}-public-alb"
    # 체계 규정 : internal
    internal = false # 인터넷 경계, 인터넷과 직접 연계
    # internal = true : internal alb
    # 보안그룹
    security_groups = [aws_security_group.public_lab.id] 
    # 관련 서브넷 -> 서브넷의 id는 resource가 생성된 후 확인 가능, 하드코딩 불가
    # 반복문을 이용해 표기 -> 전체는 []로 감싸서 자료구조를 맞춤.
    subnets = [ for subnet in aws_subnet.public:
        subnet.id]
    tags = {
        Name = "${local.project}-public-ALB"
    }
}
# 2. LB가 주기적으로 대상 EC2의 상태를 체크 ( == AUTO)
resource "aws_lb_target_group" "web"{
    # 기본 정보
    name        = "${local.project}-web-tg" # tg : targetGroup 
    port        = 80
    protocol    = "HTTP"
    target_type = "instance"
    vpc_id      = aws_vpc.main.id
    # 주기적 점검 내용:
    health_check {
    enabled       = true      # health_check 사용 여부
    path          = "/health" # 체크하는 URL 
    protocol      = "HTTP"
    matcher       = 200       # 정상 응답 코드값
    interval      = 30        # 체크 간격(초)
    timeout       = 5         # 응답 대기시간 (초)
    healthy_threshold   = 2   # 연속 몇번(2회) 성공해야 정상상태 간주.  -> 상태 변경
    unhealthy_threshold = 2   # 연속 몇번(2회) 실패해야 비정상상태 간주 -> 상태 변경
    } 
    # 태그 
    tags = {
        Name = "${local.project}-web-TG"
    }
}
# 3. 80 요청 -> 전달, 리스너 구성
resource "aws_lb_listener" "public_http" {
    port = 80
    protocol = "HTTP"
    # arn: (Amazon_Resource_Name) : 리소스 식별하는 고유한 이름(식별자)
    #   리전, 서비스명, 계정, 리소스 정보 세팅
    # id : 리소스 고유한 번호값
    load_balancer_arn = aws_lb.public.arn
    # 요청 -> ALB -> forward(전달) -> web 
    default_action {
      type = "forward"
      target_group_arn = aws_lb_target_group.web.arn
    }
}
###########################################################
# internal ALB : WEB ASG <-> internal ALB <-> WAS ASG
###########################################################

# 4. LB 생성
resource "aws_lb" "internal"{
    load_balancer_type = "application"
    name = "${local.project}-internal-alb"
    # 체계 규정 : internal
    internal = true # 내부용
    # internal = true : internal alb
    # 보안그룹
    security_groups = [aws_security_group.internal_ALB.id] 
    # 관련 서브넷 -> 서브넷의 id는 resource가 생성된 후 확인 가능, 하드코딩 불가
    # 반복문을 이용해 표기 -> 전체는 []로 감싸서 자료구조를 맞춤.
    subnets = [ for subnet in aws_subnet.app :
        subnet.id]
    tags = {
        Name = "${local.project}-internal-ALB"
    }
}
# 5. LB가 주기적으로 대상 EC2의 상태를 체크 ( == AUTO)
resource "aws_lb_target_group" "was"{
    name        = "${local.project}-was-tg" # tg : targetGroup 
    port        = 8000
    protocol    = "HTTP"
    target_type = "instance"
    vpc_id      = aws_vpc.main.id
    # 주기적 점검 내용:
    health_check {
    enabled       = true      # health_check 사용 여부
    path          = "/health" # 체크하는 URL 
    protocol      = "HTTP"
    matcher       = 200       # 정상 응답 코드값
    interval      = 30        # 체크 간격(초)
    timeout       = 5         # 응답 대기시간 (초)
    healthy_threshold   = 2   # 연속 몇번(2회) 성공해야 정상상태 간주.  -> 상태 변경
    unhealthy_threshold = 2   # 연속 몇번(2회) 실패해야 비정상상태 간주 -> 상태 변경
    } 
    # 태그 
    tags = {
        Name = "${local.project}-was-TG"
    }
}
# 6. 8000 요청 -> 전달, 리스너 구성
resource "aws_lb_listener" "internal_http" {
    port = 8000
    protocol = "HTTP"
    load_balancer_arn = aws_lb.public.arn
    # web 요청 -> internal ALB -> forward(전달) -> was 전달
    default_action {
      type = "forward"
      target_group_arn = aws_lb_target_group.web.arn
    }
}