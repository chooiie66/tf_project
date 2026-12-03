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


# # 1. vpc 정보 출력
# output "default_vpc_id" {
#   description = "서울 리전의 기본 vpc의 id"
#   value       = aws_vpc.ai-cp2-07-vpc.id
# }

# # 2. 서브넷 출력
# output "default_susbnets_ids" {
#   description = "서울 리전의 기본 vpc에 속한 서브넷들의 id 리스트"
#   value       = aws_subnet.public.id
# }

# # 3. AMI 아이디 출력
# output "aws_ami_amazon_linux_id" {
#   description = "아마존 리눅스의 ami id"
#   value       = data.aws_ami.amazon_linux.id
# }

# # 4. EIP 출력
# output "public_ip" {
#   value = aws_eip.ai-cp2-07-eip.public_ip
# }

# # 5. ec2 instance id 출력
# output "instance" {
#   value = aws_instance.ai-cp2-07-ec2.id
# }