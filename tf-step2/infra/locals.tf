# 정의
#locals {
#    project = " 인프라 자동화"
#    env = "dev"
#    # 로컬,변수 참조 시 -> ${local.이름}
#    name = ""
#}

locals {
    # locals { } 내부에서 변수들을 정의
    project = " 인프라 자동화"
    env = "dev"
    # 로컬,변수 참조 시 -> ${local.이름}
    # 여러 변수를 조합해 리소스 명 구성, 태그값 구성 등등 활용함.
    name = "${local.project}-${local.env}-${var.environment}"
}

# 출력 확인
output "local_value"{
    value = local.name
}