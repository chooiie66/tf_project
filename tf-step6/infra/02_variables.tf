#----------------------------------
# 공통 환경 변수
#----------------------------------
variable "aws_region" {
  # 서울 리전
  default     = "ap-northeast-2"
  description = "AWS 내 구성된 인프라의 리전 "
  type        = string
}

variable "environment" {
  # 서울 리전
  default     = "dev"
  description = " 구동환경. 단 workspace로 state 대체 가능 "
  type        = string
}

variable "project_name"{
    default = "ai-cp2-07-eks-auto"
    description = "리소스에 적용한 프로젝트 명"
    type = string
}