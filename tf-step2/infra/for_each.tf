locals {
    servers = {
        web = "t3.micro"
        was = "t3.small"
        db = "t3.medium"
    }
}
output "servers_spec"{
    value = {
        for name, type in local.servers:
        # 변수 값은 직접 사용, 문자열 내에서는 ${변수} 활용
        name => "서버명: ${name}, 인스턴스: ${type}"
    }
}

# terraform_data : 외부 인프라 없이 테라폼 자체 관리 리소스용
# 리소스 생성 시 유용
resource "terraform_data" "server" {
    for_each = local.servers

    input = {
    # for_each에 세팅, each로 접근, 각각은 key, value
        name = each.key
        name = each.key
    }
}