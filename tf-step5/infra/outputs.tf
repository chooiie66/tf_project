#############################
# 인프라 구성 후 생성되는 동적값, 변수값 등 출력
#############################

output "common_tags" {
  value       = local.common_tags
  description = "모든 리소스에 삽입되는 공통 태그"
}

output "azs" {
  value       = local.azs
  description = "멀티 az 사용값들"
}
# 인프라 구서 후 출력값
output "public_alb_url" {
  value = "http://${aws_lb.public.dns_name}"
  description = "브라우저 상 접속 주소"
}
output "public_alb_dns"{
  value = aws_lb.public.dns_name
  description = "alb 주소"
}
output "rds_endpoint" {
  value = aws_db_instance.mysql.endpoint
  description = "db 액세스 주소"
}
output "rds_secret_arn"{
  value       = try(aws_db_instance.mysql.master_user_secret[0].secret_arn, null)
  description = "aws secret manager에서 관리하는 db 비번 arn"
}
