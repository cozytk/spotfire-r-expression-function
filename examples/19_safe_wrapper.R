# 실패해도 화면을 죽이지 않는 표현식 함수 템플릿
#
#   input1 = 값
#   output = 계산 결과. 계산이 실패하면 전부 NA (오류를 밖으로 던지지 않는다)
#
# 안쪽 compute() 자리에 실제 계산을 넣어 쓰는 골격이다.

n <- length(input1)

compute <- function(v) {
  x <- as.numeric(v)
  x[!is.finite(x) | x <= 0] <- NA_real_       # 로그는 양수에서만 정의된다
  z <- log10(x)

  q <- quantile(z, c(0.01, 0.99), na.rm = TRUE)
  if (any(is.na(q))) return(rep(NA_real_, length(x)))
  pmin(pmax(z, q[1]), q[2])                    # 양 끝 1% 를 잘라낸다(winsorize)
}

result <- tryCatch(compute(input1), error = function(e) rep(NA_real_, n))

# 길이 계약을 마지막에 한 번 더 강제한다.
# 여기서 어긋난 채로 반환하면 Spotfire 가 함수 전체를 실패시킨다.
if (length(result) != n) result <- rep(NA_real_, n)

output <- as.numeric(result)
