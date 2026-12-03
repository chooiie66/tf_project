###########################
# tf 구성 시 반복적으로 배치되는 변수값, 상수값 들
###########################
locals {
  # 모든 리소스에 배치되는 프로젝트 명, 구분 값
  project = "${var.my_id}-IaC-3tier-V1"
  # 리소스에 반영되는 공용태그(커스텀 태그) 배치용
  common_tags = {
    Project     = local.project
    environment = var.environment
    ManageBy    = "Terraform"
  }

  # 서울 리전에 2개 가용영역(a,c) 사용
  azs = {
    a = "${var.region}a"
    c = "${var.region}c"
  }
  
  # vpc cidr 추후 추가
  public_subnets = {
    a = "10.0.1.0/24"
    c = "10.0.2.0/24"
  }
  app_subnets    = {
    a = "10.0.11.0/24"
    c = "10.0.12.0/24"
  }
  db_subnets     = {
    a = "10.0.21.0/24"
    c = "10.0.22.0/24"
  }
}