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

variable "project_name" {
  default     = "ai-cp2-07-eks-auto"
  description = "리소스에 적용한 프로젝트 명"
  type        = string
}

#------------------------------------
# vpc, 서브넷(2개), AZ, CIDR 배치
#-----------------------------------
variable "vpc_cidr" {
  default     = "10.0.0.0/16"
  description = "VPC의 CIDR 블럭 값, 앞 2자리 고정"
  type        = string
}
variable "availability_zones" {
  default     = ["ap-northeast-2a", "ap-northeast-2c"]
  description = "Multi AZ 구성에 사용할 가용 영역 2개"
  type        = list(string)
}
variable "public_subnet_cidrs" {
  default     = ["10.0.1.0/24", "10.0.2.0/24"]
  description = "public subnet CIDR 목록"
  type        = list(string)
}
variable "app_subnet_cidrs" {
  default     = ["10.0.11.0/24", "10.0.12.0/24"]
  description = "pod용 private subnet CIDR 목록"
  type        = list(string)
}
variable "db_subnet_cidrs" {
  default     = ["10.0.21.0/24", "10.0.22.0/24"]
  description = "rds 전용 private public subnet CIDR 목록"
  type        = list(string)
}

#------------------------------------
# EKS 관련 변수
#------------------------------------
variable "Kubernetes_version" {
  default     = "1.35"
  description = " 최신 버전보다 2단계 하위 사용 -> 최신까지 변경"
  type        = string
}
variable "cluster_endpoint_public_access_cidrs" {
  default     = ["0.0.0.0/0"]
  description = "EKS public api 접근할 수 있는 CIDR 범위"
  type        = list(string)
}
variable "additional_admin_role_arn" {
  default     = [""]
  description = "EKS에 추가 관리자 IAN ROLE ARN 목록"
  type        = set(string)
}

#---------------------------------
# RDS
#----------------------------------
variable "db_instance_class" {
  default     = "db.t3.micro"
  type        = string
  description = " DB instance 클래스 값"
}
variable "db_name" {
  default     = "appdb"
  type        = string
  description = "초기 생성될 데이터베이스 이름"
}
variable "db_username" {
  default     = "admin"
  type        = string
  description = "RDS 관리자 명"
}