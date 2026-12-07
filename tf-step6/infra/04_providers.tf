provider "aws" {
  region = var.aws_region
  # 공통 태그 적요 -> 기본 태그로 적용 -> 리소스에 기본 반영됨.
  default_tags {
    tags = local.common_tags
  }
}