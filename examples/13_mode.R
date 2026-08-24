# 최빈값 — 그룹에서 가장 자주 나온 값
#
#   input1 = 값 컬럼 (집계 함수이므로 '한 그룹의 값들'만 들어온다)
#   output = 문자열 하나(스칼라)

x <- as.character(input1)
x <- x[!is.na(x)]

if (length(x) == 0) {
  output <- NA_character_
} else {
  tab <- table(x)
  top <- names(tab)[tab == max(tab)]
  output <- sort(top)[1]        # 동률이면 사전순 첫 번째 — 규칙을 정해 두는 것이 중요하다
}
