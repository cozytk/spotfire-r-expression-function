# 0 나누기와 결측을 방어하는 나눗셈
#
#   input1 = 분자   input2 = 분모
#   output = input1 / input2. 분모가 0 이거나 어느 한쪽이 결측이면 NA.

num <- as.numeric(input1)
den <- as.numeric(input2)

invalid <- is.na(num) | is.na(den) | den == 0

# if 가 아니라 ifelse — input 은 값 하나가 아니라 컬럼 전체(벡터)다
output <- ifelse(invalid, NA_real_, num / den)
