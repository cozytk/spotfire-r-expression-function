---
title: "09. 분위수 등급 라벨 — 문자열을 반환하는 함수"
parent: 예제 모음
nav_order: 9
---

# 09. 분위수 등급 라벨 — 문자열을 반환하는 함수
{: .no_toc }

**난이도** ★★☆ · **Level 2 · 컬럼 전체를 보는 계산** · 컬럼 함수 (Column function)

설비마다 다른 사분위 경계로 A/B/C/D 등급을 붙입니다. 문자열 반환과 factor 처리, 경계 붕괴 방어를 함께 다룹니다.

사용 데이터: [`fab_measurement.csv`](https://github.com/cozytk/spotfire-r-expression-function/blob/main/data/fab_measurement.csv) · [스크립트 원본](https://github.com/cozytk/spotfire-r-expression-function/blob/main/examples/09_quantile_grade.R)

<details markdown="block">
  <summary>목차</summary>

1. TOC
{:toc}

</details>

### 등록 설정
{: .no_toc }

| 항목 | 값 |
|---|---|
| 이름 (Name) | `QuantileGrade` |
| 함수 유형 (Function type) | 컬럼 함수 (Column function) |
| 반환 타입 (Return type) | `String` |
| 범주 (Category) | 사용자 정의 |

**인자 순서** — 표현식 함수의 인자에는 이름이 없습니다. 순서가 계약입니다.

| 스크립트 변수 | 이 예제에서 넘기는 컬럼 |
|---|---|
| `input1` | `[THICKNESS]` |
| `input2` | `[EQP_ID]` |

```text
QuantileGrade([THICKNESS], [EQP_ID])
```

---

## 시나리오

계측값을 설비별 사분위로 나눠 A/B/C/D 등급을 매깁니다.
**절대 기준이 아니라 그 설비 안에서의 상대 위치**가 필요할 때 씁니다.
색상 지정, 필터, 교차표의 축 — 등급 컬럼 하나가 화면 여러 곳에서 재사용됩니다.

## 왜 표현식으로는 어려운가

경계값을 상수로 박아 넣으면 표현식으로도 됩니다.

```text
Case when [THICKNESS] < 512 then "D" when [THICKNESS] < 520 then "C" ... end
```

문제는 **경계가 설비마다 다르고, 데이터가 바뀌면 같이 바뀌어야 한다**는 것입니다.
사분위 경계를 표현식 안에서 그룹별로 구하려면 `OVER` 안에서 분위수를 계산해야 하는데,
평균·중앙값과 달리 **임의 분위수는 기본 집계 목록에 마땅한 것이 없습니다**
(버전에 따라 다르니 표현식 편집기의 함수 목록에서 직접 확인해 보세요).

R 에서는 `quantile()` + `cut()` 두 함수면 끝나고, **분위 개수를 바꾸는 것도 숫자 하나**입니다.

## 스크립트

```r
# 분위수 기준 등급 라벨 (설비별 사분위)
#
#   input1 = 값   input2 = 그룹 키
#   output = "A"/"B"/"C"/"D" 문자열. 표본이 부족한 그룹은 NA.

val <- as.numeric(input1)
grp <- as.character(input2)

output <- rep(NA_character_, length(val))

for (g in unique(grp)) {
  idx <- which(grp == g)
  x <- val[idx]
  if (sum(!is.na(x)) < 8) next

  br <- unique(quantile(x, probs = c(0, .25, .5, .75, 1), na.rm = TRUE, type = 7))
  if (length(br) < 3) next               # 값이 몰려 경계가 겹치면 등급을 나눌 수 없다

  labs <- c("D", "C", "B", "A")[seq_len(length(br) - 1)]
  cuts <- cut(x, breaks = br, labels = labs, include.lowest = TRUE)

  output[idx] <- as.character(cuts)      # factor 를 그대로 두지 않는다
}
```

## 핵심 포인트

- **`cut()` 은 factor 를 돌려줍니다.** 문서상 Spotfire 는 factor 를 String 으로 변환하지만,
  **`as.character()` 로 명시하세요.** 이유는 두 가지입니다.
  ① 반환 타입 선언(String)과 코드가 일치해야 읽는 사람이 헷갈리지 않습니다.
  ② factor 를 숫자처럼 쓰면 **라벨이 아니라 내부 정수 코드**가 나오는 사고가 R 의 고전적 함정입니다.
- **`include.lowest = TRUE`** 를 빼면 최솟값 행 하나가 NA 가 됩니다.
  `cut` 의 구간은 기본이 `(a, b]` 라서 왼쪽 끝이 열려 있습니다.
  **경계에 걸린 한 행이 조용히 사라지는** 종류의 버그입니다.
- **`unique(br)`** 이 필요한 이유는, 값이 한 곳에 몰린 그룹에서
  `quantile` 이 같은 값을 여러 번 돌려주기 때문입니다.
  중복 경계가 있으면 `cut` 은 `'breaks' are not unique` 오류로 함수 전체를 실패시킵니다.
  **한 그룹의 데이터 모양 때문에 전체가 실패하는 것**이 표현식 함수에서 가장 흔한 사고입니다.
- 등급 라벨 순서에 주의하세요. `cut` 은 **작은 값부터** 구간을 만들므로
  `c("D","C","B","A")` 순서가 맞습니다. 뒤집으면 오류 없이 등급이 반대로 나옵니다.

{: .팁 }
> 등급 컬럼은 정렬 순서가 중요합니다. Spotfire 에서 A→D 순으로 정렬하려면
> 라벨을 `"1_A"`, `"2_B"` 처럼 만들거나, 등급 컬럼과 **등급 번호(Integer) 컬럼**을 함께 등록해
> 정렬에는 번호를, 표시에는 라벨을 쓰는 방법이 편합니다.

## 이렇게 물어보세요 (프롬프트)

```text
Spotfire TERR 표현식 함수(컬럼 함수, 반환 String)용 R 스크립트.
input1=값(numeric), input2=그룹키(character)

그룹별 사분위(quantile type=7)로 A/B/C/D 등급 문자열을 output 에 담아줘.
- 가장 낮은 구간이 "D", 가장 높은 구간이 "A"
- include.lowest=TRUE 로 최솟값 누락 방지
- 분위 경계가 중복되면(값이 몰린 그룹) 오류 내지 말고 NA 로 남길 것
- 유효 표본 8개 미만 그룹도 NA
- 반드시 as.character() 로 반환, 길이는 입력과 동일
```

## 확인 & 응용

- 등급별 행 수를 세어 보세요. 사분위이므로 **그룹 안에서 대략 25%씩** 나와야 합니다.
  한쪽으로 심하게 쏠렸다면 경계가 중복됐거나 라벨 순서가 뒤집힌 것입니다.
- NA 인 행이 있다면 그 설비의 표본 수와 값의 분포를 확인하세요.
- 응용: 분위 개수를 5개(오분위)로 바꾸기, 전체 기준 등급과 그룹 기준 등급을 나란히 만들어
  **"전사 기준으로는 B인데 자기 설비 안에서는 D"** 같은 행을 찾아보기.

