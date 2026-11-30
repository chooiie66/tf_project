# 내장 함수는 필요시 찾아서 사용
output "upper" {
    #value = upper( 변수 )  # 변수값을 모두 대문자 변환
    value = upper( locals.name )
}