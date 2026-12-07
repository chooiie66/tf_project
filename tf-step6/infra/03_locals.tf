#-------------------------------------
# 반복,상수값들, 조합 문자열들 구성
#---------------------------------------
locals{
    cluster_name = "${vars.project_name}-${vars.environment}-ct"
    # 멀티 AZ (가용영역)
    az_keys     =["a","c"]
    # 퍼블릭 subnet의 az와 cidr 블럭 구성(반복)
    public_subnet= {
        for index, key in local.az_keys: key => {
            az  = var.availability_zones[index]
            cidr= var.public_subnet_cidrs[index]
        }
    }
    # 출력값
    # public_subnets={
    #     a = {
    #         as  = "ap-northeast-2" 
    #         cidr= "10.0.1.0/24"
    #     }
    # }
    # app subnet
    app_subnets = {
        for index, key in local.az_keys: key => {
            az  = var.availability_zones[index]
            cidr= var.var.app_subnet_cidrs
        }
    }
    # db subnet
    db_subnets = {
        for index, key in local.az_keys: key => {
            az  = var.availability_zones[index]
            cidr= var.db_subnet_cidrs[index]
        }
    }
    # 공용 태그
    common_tags = {
        Project = var.project_name
        Environment = var.environment
        ManageBy = "Terraform"
    }
}