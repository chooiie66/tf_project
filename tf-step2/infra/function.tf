# 내장함수는 필요시 찾아서 사용
output "upper" {
  # upper( 변수 ) => 변수값 모두 대문자변환 (알파벳문자만 해당)
  value = upper( local.name )
}