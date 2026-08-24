# 목표값과의 차이가 통계적으로 유의한가 (일표본 t 검정)
#
#   input1 = 측정값   input2 = 목표값(행마다 같은 값)
#   output = p-value 스칼라

x <- as.numeric(input1)
mu <- unique(as.numeric(input2)[!is.na(input2)])

x <- x[!is.na(x) & x > 0]

if (length(mu) != 1 || length(x) < 15) {
  output <- NA_real_
} else {
  # 통계 함수는 입력 모양에 따라 오류를 낸다. 함수 전체가 실패하지 않도록 감싼다.
  output <- tryCatch(round(t.test(x, mu = mu)$p.value, 6),
                     error = function(e) NA_real_)
}
