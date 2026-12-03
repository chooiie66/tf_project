###########################
# tf 전체에서 사용할 변수 정의
###########################
variable "region" {
  # 서울 리전
  default     = "ap-northeast-2"
  description = "AWS 내 구성된 인프라의 리전 "
  type        = string
}

variable "environment" {
  # 서울 리전
  default     = "ap-northeast-2"
  description = " 구동환경. 단 workspace로 state 대체 가능 "
  type        = string
}

variable "instance_type" {
  default     = "t3.micro"
  description = "WEB/WAS 서비스의 EC2 인스턴스 유형"
  type        = string
}

variable "web_desired_capacity" {
  default     = 2
  description = "WEB 서비스의 EC2 인스턴스 개수"
  type        = number
}

variable "was_desired_capacity" {
  default     = 2
  description = "was 서비스의 EC2 인스턴스 개수"
  type        = number
}

variable "my_id" {
  default     = "ai-cp2-07"
  description = "인프라 관리자/프로젝트 관리 구분값"
  type        = string
}
# DB: rds-mysql 섹션
