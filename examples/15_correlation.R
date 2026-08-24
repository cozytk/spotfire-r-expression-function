# 두 컬럼의 상관계수 (그룹별)
#
#   input1, input2 = 한 그룹의 두 값 벡터
#   output = 상관계수 스칼라. 표본이 부족하거나 한쪽이 상수면 NA.

x <- as.numeric(input1)
y <- as.numeric(input2)

ok <- !is.na(x) & !is.na(y)          # 두 값이 모두 있는 행만 (쌍으로 삭제)
x <- x[ok]; y <- y[ok]

if (length(x) < 8 || sd(x) == 0 || sd(y) == 0) {
  output <- NA_real_
} else {
  output <- round(cor(x, y, method = "pearson"), 4)
}
