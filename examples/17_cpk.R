# 공정능력지수 Cpk (그룹별)
#
#   input1 = 측정값   input2 = 규격상한(USL)   input3 = 규격하한(LSL)
#   output = Cpk 스칼라. 표본이 부족하거나 규격이 그룹 안에서 하나로 정해지지 않으면 NA.

x <- as.numeric(input1)
usl <- unique(as.numeric(input2)[!is.na(input2)])
lsl <- unique(as.numeric(input3)[!is.na(input3)])

x <- x[!is.na(x) & x > 0]                 # 0 은 센서 미취득이므로 제외

if (length(usl) != 1 || length(lsl) != 1 || length(x) < 30) {
  # 규격이 섞인 그룹(공정이 다른 설비를 한 축에 묶은 경우)은 계산하면 안 된다
  output <- NA_real_
} else {
  s <- sd(x)
  m <- mean(x)
  output <- if (is.na(s) || s == 0) NA_real_
            else round(min(usl - m, m - lsl) / (3 * s), 4)
}
