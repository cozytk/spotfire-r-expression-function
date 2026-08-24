# 규격 중심값 대비 편차율(%)
#
#   input1 = 측정값 컬럼   input2 = 목표값 컬럼
#   output = 편차율(%). 입력과 길이가 같은 numeric 벡터여야 한다.

output <- (input1 - input2) / input2 * 100
