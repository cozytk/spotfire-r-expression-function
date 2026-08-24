# 가중평균 — 수량을 가중치로 한 단가 평균
#
#   input1 = 값(단가)   input2 = 가중치(수량)
#   output = 스칼라 하나

v <- as.numeric(input1)
w <- as.numeric(input2)

ok <- !is.na(v) & !is.na(w) & w > 0

output <- if (!any(ok)) NA_real_ else round(sum(v[ok] * w[ok]) / sum(w[ok]), 4)
