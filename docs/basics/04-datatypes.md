---
title: 4. 데이터 타입
parent: 기초
nav_order: 4
---

# 4. 데이터 타입
{: .no_toc }

<details markdown="block">
  <summary>목차</summary>

1. TOC
{:toc}

</details>

---

## Spotfire ↔ TERR 타입 매핑

공식 문서의 매핑입니다. 양방향 모두 이 표를 따릅니다.

| Spotfire | TERR / R |
|---|---|
| Real, SingleReal, Currency, LongInteger | `numeric` |
| Integer | `integer` |
| String | `character` (UTF-8) |
| Boolean | `logical` |
| Date, DateTime | `POSIXct` 또는 `POSIXlt` (**UTC**) |
| Time | `POSIXct` (UTC, 1970-01-01 기준) |
| TimeSpan | `difftime` |
| Binary | `raw` |

**표에 없는 타입은 지원하지 않습니다.**

## 함정 1 — 날짜는 전부 UTC 로 들어온다

가장 자주, 가장 조용히 틀리는 부분입니다.

```r
d <- as.Date(input1)               # 위험. R 이 로컬 시간대로 해석한다
d <- as.Date(input1, tz = "UTC")   # 이렇게 써야 한다
```

Spotfire 는 Date / DateTime / Time 을 **UTC 기준 POSIXct** 로 넘겨줍니다.
`tz` 를 생략하면 R 은 실행 환경의 시간대를 씁니다.
개발 PC 와 Web Player 서버의 시간대가 다르면 **같은 함수가 다른 답**을 냅니다.

포맷팅도 마찬가지입니다.

```r
format(input1, "%Y-%m-%d")                 # 위험
format(input1, "%Y-%m-%d", tz = "UTC")     # 안전
```

{: .주의 }
> R 의 `date` 클래스(소문자, 구형 S 타입)는 쓰지 마세요.
> 문서에 명시된 대로 Spotfire 는 이것을 **Real 로 변환**해 버립니다.
> 날짜는 `POSIXct` 로 다루세요.

## 함정 2 — 무효값은 전부 NA 로 온다

Spotfire 의 숫자 무효값(빈 값 등)은 **종류에 관계없이 R 에서 `NA`** 가 됩니다.
반대로 R 의 `NA` 는 Spotfire 의 빈 값으로 돌아갑니다.

그래서 스크립트에서 항상 결정해야 합니다.

```r
mean(input1)                    # NA 가 하나라도 있으면 결과는 NA
mean(input1, na.rm = TRUE)      # NA 를 빼고 계산
```

**어느 쪽이 옳은지는 업무가 정합니다.** 다만 `na.rm = TRUE` 를 습관적으로 붙이면
**"데이터의 절반이 비어 있는데 평균이 멀쩡히 나오는"** 상황을 못 알아챕니다.
표본 수를 함께 반환하거나, 유효 표본 하한을 두는 편이 안전합니다.

`NaN` 과 `Inf` 도 주의하세요. `NA` 검사만으로는 걸러지지 않습니다.

```r
is.na(c(NA, NaN, Inf))        # TRUE TRUE FALSE   ← Inf 가 통과한다
is.finite(c(NA, NaN, Inf))    # FALSE FALSE FALSE ← 이쪽이 안전
```

## 함정 3 — 타입이 맞지 않으면 조용히 바뀐다

R 은 타입을 자동으로 승격시킵니다. Spotfire 는 그렇지 않습니다.

```r
output <- ifelse(x > 0, 1, NA)          # NA 는 logical → 결과 타입이 흔들린다
output <- ifelse(x > 0, 1, NA_real_)    # 명시적으로
```

반환 타입별로 쓸 NA 상수를 정해 두세요.

| 반환 타입 | NA 상수 |
|---|---|
| Real | `NA_real_` |
| Integer | `NA_integer_` |
| String | `NA_character_` |
| Boolean | `NA` |

**Integer 반환**은 특히 명시가 필요합니다.

```r
output <- cumsum(flags)                 # double 이 될 수 있다
output <- as.integer(cumsum(flags))     # 반환 타입 Integer 와 맞춘다
```

## 함정 4 — factor

문서상 TERR 의 factor 는 Spotfire 의 String 으로 변환됩니다.
그래도 **`as.character()` 로 명시하는 편이 좋습니다.**

```r
output <- cut(x, breaks = br, labels = c("D","C","B","A"))     # factor
output <- as.character(cut(x, breaks = br, labels = ...))      # 권장
```

이유는 R 쪽에 있습니다. factor 를 숫자처럼 다루면 **라벨이 아니라 내부 정수 코드**가
나오는 것이 R 의 오래된 함정이고, 그 사고가 함수 안에서 일어나면 원인을 찾기 어렵습니다.

## 함정 5 — 문자열 인코딩

String 컬럼은 **UTF-8 character** 로 들어옵니다. 한글도 그대로 다룰 수 있습니다.

다만 **스크립트 자체의 인코딩**은 다른 문제입니다.
외부 편집기에서 작성해 붙여 넣는 과정에서 한글 리터럴이 깨지는 경우가 있습니다.
자모나 특수문자를 코드에 넣어야 한다면 **코드포인트로 적는 편**이 안전합니다.

```r
CHO <- intToUtf8(c(0x3131, 0x3132, 0x3134), multiple = TRUE)   # ㄱ ㄲ ㄴ
```

([10번 예제](../../examples/10-hangul-chosung/))

## 반환 타입 고르기

| 하고 싶은 것 | 반환 타입 | 이유 |
|---|---|---|
| 계산값·점수·지표 | Real | 대부분 여기 |
| 개수·순번·구간 번호 | Integer | 정렬과 조인에 유리 |
| 등급·판정·라벨 | String | 색상 규칙·필터에 바로 쓰임 |
| 조건 충족 여부 | Boolean | 필터·색상에서 가장 다루기 쉬움 |
| 기간 | TimeSpan | Spotfire 가 시간 형식으로 표시해 줌 |

{: .팁 }
> 판정 결과는 **String 보다 Boolean 이 다루기 쉬울 때가 많습니다.**
> `"OUT"`/`"OK"` 문자열은 다국어·오타 문제가 생기지만
> `TRUE`/`FALSE` 는 필터에서 체크박스로 바로 걸립니다.
> 화면에 글자로 보여야 할 때만 String 을 쓰세요.
