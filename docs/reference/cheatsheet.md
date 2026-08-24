---
title: 치트시트
parent: 레퍼런스
nav_order: 1
---

# 치트시트
{: .no_toc }

<details markdown="block">
  <summary>목차</summary>

1. TOC
{:toc}

</details>

---

## 계약

```r
# 입력: 표현식에 넘긴 순서대로 input1, input2, input3 ...
# 출력: 반드시 output 변수

output <- (input1 - input2) / input2 * 100
```

| | 컬럼 함수 | 집계 함수 |
|---|---|---|
| 호출 | 1번 | 그룹마다 |
| `input1` | 컬럼 전체 | 그 그룹의 값들 |
| `output` | 입력과 **같은 길이** | **스칼라 1개** |

## 등록

**데이터 > 데이터 함수 속성 > [표현식 함수] > 새로 만들기**

Name / Function type / Description / Script / Return type / Category

## 타입 매핑

| Spotfire | R |
|---|---|
| Real, Currency, SingleReal, LongInteger | `numeric` |
| Integer | `integer` |
| String | `character` (UTF-8) |
| Boolean | `logical` |
| Date, DateTime, Time | `POSIXct` (**UTC**) |
| TimeSpan | `difftime` |
| Binary | `raw` |

## 인라인 (등록 없이)

```text
TERR_Real("output <- input1 / input2", [A], [B])
TERRAggregation_Real("output <- mean(input1)", [X])
```

`TERR_` / `TERRAggregation_` + `Real` `Integer` `String` `Boolean` `DateTime` `TimeSpan` `Binary`
R 문자열은 **작은따옴표**로 쓰세요.

## 자주 쓰는 관용구

```r
# 길이 지키며 일부만 계산
output <- rep(NA_real_, length(input1))
output[조건] <- 값

# 정렬하되 원래 순서로 되돌리기
idx <- order(input2)
output[idx] <- 정렬상태로계산한값

# 그룹 안에서만 계산
for (g in unique(grp)) {
  idx <- which(grp == g)
  output[idx] <- 계산(input1[idx])
}

# 앞 행과 비교 (변화 지점 찾기)
changed <- c(TRUE, x[-1] != x[-length(x)])
segment_id <- cumsum(changed)

# 고유값만 계산하고 펼치기 (문자열 처리 필수)
uniq <- unique(x)
res <- 비싼계산(uniq)
output <- res[match(x, uniq)]

# 벡터 조건 분기
output <- ifelse(cond, a, b)          # if 아님

# 벡터 최소/최대
pmin(x, y); pmax(x, y)                # min/max 는 스칼라

# 집계에서 상수 컬럼 꺼내기
usl <- unique(input2[!is.na(input2)])
if (length(usl) != 1) { output <- NA_real_ }

# 안전한 통계 호출
output <- tryCatch(t.test(x, mu = m)$p.value, error = function(e) NA_real_)
```

## 방어 상수

| 반환 타입 | NA 상수 |
|---|---|
| Real | `NA_real_` |
| Integer | `NA_integer_` |
| String | `NA_character_` |
| Boolean | `NA` |

```r
is.finite(x)     # NA, NaN, Inf 를 한 번에 거른다
```

## 하지 말 것

| 금지 | 이유 |
|---|---|
| `library()` | 패키지 의존성 — 서버에 없을 수 있음 |
| `na.omit`, 필터링 후 반환 | 길이 계약 위반 |
| 정렬한 채로 반환 | 값이 통째로 어긋남 (오류 없음) |
| `if (벡터)` | 첫 원소만 보고 판단 |
| `min`/`max` 로 원소별 비교 | 스칼라가 됨 → `pmin`/`pmax` |
| `as.Date(x)` (tz 없이) | 시간대에 따라 하루 밀림 |
| 집계 함수 안에서 `lm` | 그룹 수만큼 반복 호출 |
| 집계 함수 안에서 `group_by` | 그룹핑은 Spotfire 의 일 |
| `factor` 그대로 반환 | `as.character()` 로 명시 |
| `print`, 파일 입출력 | 표현식 함수에서 의미 없음 |

## 판단 기준

```text
표현식으로 되는가?            → 된다면 만들지 않는다
같은 식을 여러 화면에 복붙?    → 표현식 함수
앞 행의 '답'이 필요한가?       → 표현식 함수
통계·문자열 알고리즘?          → 표현식 함수
결과가 표인가? 행 수가 바뀌나? → 데이터 함수
```
