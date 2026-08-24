---
title: "03. 좌표 사이 거리(km) — 인자가 여러 개인 함수"
parent: 예제 모음
nav_order: 3
---

# 03. 좌표 사이 거리(km) — 인자가 여러 개인 함수
{: .no_toc }

**난이도** ★★☆ · **Level 1 · 계약 익히기** · 컬럼 함수 (Column function)

하버사인 공식으로 두 위경도 사이 거리를 구합니다. 인자가 4개가 되면서 '순서가 곧 계약'이라는 사실이 피부에 와닿습니다.

사용 데이터: [`site_location.csv`](https://github.com/cozytk/spotfire-r-expression-function/blob/main/data/site_location.csv) · [스크립트 원본](https://github.com/cozytk/spotfire-r-expression-function/blob/main/examples/03_geo_distance.R)

<details markdown="block">
  <summary>목차</summary>

1. TOC
{:toc}

</details>

### 등록 설정
{: .no_toc }

| 항목 | 값 |
|---|---|
| 이름 (Name) | `GeoDistanceKm` |
| 함수 유형 (Function type) | 컬럼 함수 (Column function) |
| 반환 타입 (Return type) | `Real` |
| 범주 (Category) | 사용자 정의 |

**인자 순서** — 표현식 함수의 인자에는 이름이 없습니다. 순서가 계약입니다.

| 스크립트 변수 | 이 예제에서 넘기는 컬럼 |
|---|---|
| `input1` | `[LAT]` |
| `input2` | `[LON]` |
| `input3` | `[HUB_LAT]` |
| `input4` | `[HUB_LON]` |

```text
GeoDistanceKm([LAT], [LON], [HUB_LAT], [HUB_LON])
```

---

## 시나리오

사이트별 위경도와 허브(기흥) 좌표가 있습니다. 두 지점 사이의 **직선 거리(km)** 가 필요합니다.
물류 리드타임 분석, 출장 동선, 설비 이설 검토 어디에나 나오는 계산입니다.

## 왜 표현식으로는 어려운가

하버사인 공식은 이렇게 생겼습니다.

```text
a = sin²(Δφ/2) + cos φ1 · cos φ2 · sin²(Δλ/2)
d = 2R · asin(√a)
```

Spotfire 표현식에도 삼각함수는 있습니다. 그러니 **불가능하지는 않습니다.**
다만 라디안 변환 4번, 제곱 2번, 중간식 재사용 불가까지 감안하면
**한 줄에 300자쯤 되는 표현식**이 나오고, 그걸 화면 세 곳에 복사하게 됩니다.

R 로는 6줄이고, 무엇보다 **읽으면 하버사인인지 바로 알 수 있습니다.**

## 스크립트

```r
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
```

## 핵심 포인트

- **인자에 이름이 없습니다.** `GeoDistanceKm([LAT],[LON],[HUB_LAT],[HUB_LON])` 에서
  순서가 하나만 어긋나도 **오류 없이 조용히 틀린 거리**가 나옵니다.
  이게 표현식 함수의 가장 위험한 실패 방식입니다.
  → Description 칸에 `GeoDistanceKm(위도1, 경도1, 위도2, 경도2)` 라고 못 박아 두세요.
- **`pmin`/`pmax` 는 벡터용, `min`/`max` 는 전체 최솟값·최댓값**입니다.
  여기서 `min(1, a)` 를 썼다면 벡터 전체가 스칼라로 뭉개져
  **길이 계약 위반** 오류가 납니다. R 에서 자주 나오는 실수입니다.
- `a` 를 `[0,1]` 로 자르는 한 줄은 장식이 아닙니다.
  같은 좌표끼리 계산할 때 부동소수 오차로 `a` 가 `1.0000000000000002` 가 되면
  `asin` 이 `NaN` 을 뱉습니다. **경계값은 항상 손으로 막아 두세요.**
- 스크립트 안에서 `rad()` 같은 **보조 함수를 정의해도 됩니다.**
  표현식 함수의 스크립트는 "한 줄짜리 식"이 아니라 그냥 R 스크립트입니다.

{: .팁 }
> 좌표가 하나라도 NA 면 결과도 NA 가 됩니다. 이 데이터에는 좌표가 빠진 사이트가 2곳 있는데,
> 별도 처리 없이도 그 행만 빈 값이 됩니다. **NA 전파는 대개 고쳐야 할 버그가 아니라 올바른 동작입니다.**

## 이렇게 물어보세요 (프롬프트)

```text
Spotfire TERR 표현식 함수(컬럼 함수)용 R 스크립트.
input1=위도1, input2=경도1, input3=위도2, input4=경도2 (모두 numeric 벡터, 도 단위)
하버사인 공식으로 km 거리를 계산해서 output 에 담아줘.
- 지구 반지름 6371.0088 km
- 벡터화 필수, for 문 금지
- asin 인자가 부동소수 오차로 1을 넘지 않게 clamp
- base R 만. geosphere 같은 패키지 쓰지 마
```

## 확인 & 응용

- 허브 좌표를 그대로 넣어 **자기 자신과의 거리**를 구해 보세요. 정확히 `0` 이 나와야 합니다.
  clamp 를 빼면 여기서 `NaN` 이 나올 수 있습니다.
- 서울–부산 실제 직선거리는 약 325km 입니다. 알려진 두 지점으로 **자릿수 검산**을 꼭 해보세요.
- 응용: 두 시점의 좌표로 **이동 속도(km/h)** 를 구하는 함수. 시간 컬럼이 `input5` 로 붙습니다.

