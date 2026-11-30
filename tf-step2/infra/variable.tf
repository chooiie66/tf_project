###################################
# 변수 정의
###################################
#variable "name" {
#    # 기본값 세팅
#    default = "테라폼" # 타입은 값이 세팅되면 결정 -> 문자열
#}

variable "name"{
    # 기본값 세팅
    default = "테라폼"
}

variable "age"{
    # 수치 타입
    default = 100
}

variable "is_old"{
    # bool 타입
    default = false
}

variable "books" {
    # 리스트 타입
    default = ["1","2"]
}

variable "stations"{
    # map 타입
    default = {
        A = "영등포역", 
        B = 100

    }
}
###################################
# 값 출력
###################################
#output "name" {
#    
#    value = var.변수
#}
output "age"{
    value = var.age
}
output "is_old"{
    value = var.is_old
}
output "books"{
    value = var.books
}
output "stations"{
    value = var.stations
}