---
title: "16. 회귀 기울기 — 추세선의 값을 데이터로 꺼내기"
parent: 예제 모음
nav_order: 16
---

# 16. 회귀 기울기 — 추세선의 값을 데이터로 꺼내기
{: .no_toc }

**난이도** ★★☆ · **Level 4 · 집계 함수** · 집계 함수 (Aggregation function)

설비가 시간당 얼마나 밀리고 있는가. 추세선은 눈으로만 보이지만, 기울기는 정렬하고 필터하고 알림을 걸 수 있습니다.

사용 데이터: [`fab_measurement.csv`](https://github.com/cozytk/spotfire-r-expression-function/blob/main/data/fab_measurement.csv) · [스크립트 원본](https://github.com/cozytk/spotfire-r-expression-function/blob/main/examples/16_slope.R)

<details markdown="block">
  <summary>목차</summary>

1. TOC
{:toc}

</details>

### 등록 설정
{: .no_toc }

| 항목 | 값 |
|---|---|
| 이름 (Name) | `SlopePerHour` |
| 함수 유형 (Function type) | 집계 함수 (Aggregation function) |
| 반환 타입 (Return type) | `Real` |
| 범주 (Category) | 사용자 정의 |

**인자 순서** — 표현식 함수의 인자에는 이름이 없습니다. 순서가 계약입니다.

| 스크립트 변수 | 이 예제에서 넘기는 컬럼 |
|---|---|
| `input1` | `[THICKNESS]` |
| `input2` | `[MEAS_TIME]` |

```text
SlopePerHour([THICKNESS], [MEAS_TIME])
```

{: .참고 }
> 그룹은 스크립트가 아니라 **Spotfire 가 정합니다.** 이 예제 화면에서는 축을 `EQP_ID` 로 잡았고, 스크립트는 그 그룹 수만큼 호출됩니다.

---

## 시나리오

설비마다 계측값이 서서히 밀립니다(드리프트). **시간당 몇 단위씩** 밀리는지가 필요합니다.

이 숫자 하나가 있으면

- 기울기가 큰 순으로 **설비를 정렬**하고
- 규격 상한까지 **남은 시간을 역산**하고 (`(USL - 현재값) / 기울기`)
- 임계 기울기를 넘으면 **색으로 경고**할 수 있습니다.

## 왜 표현식으로는 어려운가

[15번](../15-correlation/)과 같은 이유입니다. Spotfire 는 추세선을 **그려 주지만 값을 주지 않습니다.**
그리고 그림은 정렬할 수 없습니다.

## 스크립트

```r
# 시간당 드리프트 — 그룹별 회귀 기울기
#
#   input1 = 값(y)   input2 = 시각(x)
#   output = 시간당 변화량 스칼라

y <- as.numeric(input1)
x <- as.numeric(input2) / 3600      # POSIXct 는 초 단위. 시간 단위로 바꾼다

ok <- !is.na(x) & !is.na(y)
x <- x[ok]; y <- y[ok]

if (length(x) < 10) {
  output <- NA_real_
} else {
  # 최소제곱 기울기를 직접 계산한다. lm() 은 그룹마다 호출되면 비싸다.
  xc <- x - mean(x)
  sxx <- sum(xc * xc)
  output <- if (sxx == 0) NA_real_ else round(sum(xc * (y - mean(y))) / sxx, 6)
}
```

## 핵심 포인트

- **`lm()` 을 쓰지 않았습니다.** `lm(y ~ x)$coefficients[2]` 로 써도 결과는 같지만,
  `lm` 은 모델 프레임·QR 분해·잔차·클래스 객체까지 만듭니다.
  집계 함수는 **그룹마다 호출**됩니다. 그룹이 900개면 `lm` 이 900번 돕니다.
  기울기 하나만 필요하다면 **최소제곱 공식을 직접 쓰는 것이 몇 배 빠릅니다.**

  ```text
  기울기 = Σ(x-x̄)(y-ȳ) / Σ(x-x̄)²
  ```

  이건 "최적화"가 아니라 **집계 함수를 쓸 때의 기본 자세**입니다.
  무거운 함수를 부르기 전에 "이 호출이 그룹 수만큼 반복된다"를 먼저 떠올리세요.
- **단위를 코드 안에서 정합니다.** `POSIXct` 를 `as.numeric` 하면 **초**입니다.
  3600으로 나누지 않으면 "초당 드리프트"라는, 자릿수가 이상한 숫자가 나옵니다.
  **함수 이름에 단위를 넣으세요**(`SlopePerHour`). 나중에 아무도 안 물어봅니다.
- **`sxx == 0` 방어**는 모든 x 가 같을 때(같은 시각에 찍힌 데이터만 있는 그룹) 필요합니다.
- 기울기의 신뢰도가 필요하면 **R² 를 반환하는 함수를 따로 등록**하세요.
  `R² = cor(x,y)^2` 로 간단히 구합니다. 기울기와 R² 를 나란히 놓아야
  **"많이 밀리는데 들쭉날쭉해서 못 믿을 기울기"** 를 걸러낼 수 있습니다.

## 이렇게 물어보세요 (프롬프트)

```text
Spotfire TERR 표현식 함수(집계 함수, 반환 Real)용 R 스크립트.
input1=측정값, input2=시각(POSIXct) — 한 그룹의 벡터.

시간당 변화량(회귀 기울기)을 output 에 스칼라로 담아줘.
- POSIXct 는 초 단위이므로 3600으로 나눠 시간 단위로
- lm() 쓰지 말고 최소제곱 공식 직접 계산 (그룹마다 호출되므로 가벼워야 함)
- 결측은 쌍으로 제거, 유효 표본 10개 미만이면 NA_real_
- x 의 분산이 0이면 NA_real_
- base R 만
```

## 확인 & 응용

- **`lm()` 버전과 값을 비교하세요.** R 콘솔에서 한 그룹만 뽑아
  `coef(lm(y ~ x))[2]` 와 소수점까지 일치하는지 확인하면 검산이 끝납니다.
- 기울기가 가장 큰 설비의 산점도에 추세선을 켜서 **그림과 숫자가 맞는지** 봅니다.
- 응용: **규격 도달까지 남은 시간** = `(USL - 최근값) / 기울기`.
  기울기가 0에 가까울 때 무한대가 되지 않도록 방어가 필요합니다.
- 응용: 절편을 반환하는 함수, R² 를 반환하는 함수. 셋을 함께 등록해야 쓸모가 완성됩니다.

