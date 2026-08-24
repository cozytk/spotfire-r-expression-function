# 두 좌표 사이의 거리(km) — 하버사인 공식
#
#   input1 = 위도1   input2 = 경도1   input3 = 위도2   input4 = 경도2
#   표현식 함수의 인자에는 이름이 없다. 순서가 곧 계약이다.

EARTH_R_KM <- 6371.0088
rad <- function(deg) deg * pi / 180

lat1 <- rad(as.numeric(input1)); lon1 <- rad(as.numeric(input2))
lat2 <- rad(as.numeric(input3)); lon2 <- rad(as.numeric(input4))

a <- sin((lat2 - lat1) / 2)^2 + cos(lat1) * cos(lat2) * sin((lon2 - lon1) / 2)^2
a <- pmin(1, pmax(0, a))            # 부동소수 오차로 asin(>1) 이 되는 것을 막는다

output <- round(2 * EARTH_R_KM * asin(sqrt(a)), 3)
