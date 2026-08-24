---
title: "02. 안전한 나눗셈 — 0과 결측 방어"
parent: 예제 모음
nav_order: 2
---

# 02. 안전한 나눗셈 — 0과 결측 방어
{: .no_toc }

**난이도** ★☆☆ · **Level 1 · 계약 익히기** · 컬럼 함수 (Column function)

실무 데이터의 나눗셈은 반드시 0과 결측을 만납니다. ifelse 로 벡터 전체를 한 번에 방어하는 습관을 들입니다.

사용 데이터: [`fab_measurement.csv`](https://github.com/cozytk/spotfire-r-expression-function/blob/main/data/fab_measurement.csv) · [스크립트 원본](https://github.com/cozytk/spotfire-r-expression-function/blob/main/examples/02_safe_div.R)

<details markdown="block">
  <summary>목차</summary>

1. TOC
{:toc}

</details>

### 등록 설정
{: .no_toc }

| 항목 | 값 |
|---|---|
| 이름 (Name) | `SafeDiv` |
| 함수 유형 (Function type) | 컬럼 함수 (Column function) |
| 반환 타입 (Return type) | `Real` |
| 범주 (Category) | 사용자 정의 |

**인자 순서** — 표현식 함수의 인자에는 이름이 없습니다. 순서가 계약입니다.

| 스크립트 변수 | 이 예제에서 넘기는 컬럼 |
|---|---|
| `input1` | `[TARGET]` |
| `input2` | `[THICKNESS]` |

```text
SafeDiv([TARGET], [THICKNESS])
```

---

## 시나리오

센서가 값을 못 받은 행의 측정값이 `0` 으로 들어와 있습니다.
이 컬럼으로 나눗셈을 하면 `Inf` 가 생기고, 그 컬럼으로 만든 차트는 축이 무너집니다.

`0` 과 결측을 모두 **NA(빈 값)** 로 처리하는 나눗셈 함수를 만듭니다.

## 왜 함수로 만드나

Spotfire 표현식으로도 쓸 수는 있습니다.

```text
If([THICKNESS] = 0 or [THICKNESS] is null, null, [TARGET] / [THICKNESS])
```

문제는 **이 방어가 필요한 나눗셈이 한두 군데가 아니라는 것**입니다.
수율, 가동률, 편차율, 단가… 나눗셈이 나오는 곳마다 같은 `If` 를 복사하게 되고,
그러다 한 군데를 빠뜨리면 그 차트만 조용히 틀립니다.

**한 번 등록해 두면 `SafeDiv([A], [B])` 로 끝납니다.**
표현식 함수의 가장 현실적인 쓸모는 어려운 계산이 아니라 **반복되는 방어 코드의 제거**입니다.

## 스크립트

```r
# 0 나누기와 결측을 방어하는 나눗셈
#
#   input1 = 분자   input2 = 분모
#   output = input1 / input2. 분모가 0 이거나 어느 한쪽이 결측이면 NA.

num <- as.numeric(input1)
den <- as.numeric(input2)

invalid <- is.na(num) | is.na(den) | den == 0

# if 가 아니라 ifelse — input 은 값 하나가 아니라 컬럼 전체(벡터)다
output <- ifelse(invalid, NA_real_, num / den)
```

## 핵심 포인트

- **`if` 가 아니라 `ifelse`.** 이게 R 초보가 겪는 1번 함정입니다.

  ```r
  if (den == 0) NA else num / den     # 틀림 — 벡터의 첫 원소만 보고 판단한다
  ifelse(den == 0, NA, num / den)     # 맞음 — 원소마다 판단한다
  ```

  최근 R 은 조건이 길이 1이 아니면 오류를 내지만, TERR 버전에 따라
  **경고만 내고 첫 원소로 계산해 버릴 수 있습니다.** 조용히 틀리는 쪽이 훨씬 위험합니다.
- **`NA` 가 아니라 `NA_real_`.** 그냥 `NA` 는 logical 타입이라
  숫자와 섞이면 타입이 흔들릴 수 있습니다. 반환 타입이 Real 이면 `NA_real_`,
  String 이면 `NA_character_` 를 쓰세요.
- **`is.na()` 를 먼저 검사**해야 합니다. `den == 0` 은 `den` 이 NA 일 때 `NA` 를 돌려주고,
  `ifelse(NA, ...)` 는 NA 를 반환합니다. 여기서는 결과가 같지만
  조건이 복잡해지면 이 차이가 버그가 됩니다.
- Spotfire 의 빈 값(Empty)은 R 에 **NA 로 들어오고, NA 는 다시 빈 값으로 돌아갑니다.**
  숫자 컬럼의 무효값은 종류에 관계없이 전부 NA 로 옵니다.

## 이렇게 물어보세요 (프롬프트)

```text
Spotfire TERR 표현식 함수(컬럼 함수)용 R 코드.
input1(분자), input2(분모) 벡터를 받아 output 에 나눗셈 결과를 담되
분모가 0이거나 어느 쪽이든 NA 면 NA_real_ 이 되게 해줘.
if 대신 ifelse 로 벡터화하고, 출력 길이는 input1 과 같아야 해.
```

## 확인 & 응용

- `SafeDiv([TARGET], [THICKNESS])` 결과에 빈 값이 몇 % 인지 확인해 보세요.
  `THICKNESS` 가 0이거나 결측인 행의 수와 일치해야 합니다.
- 0 대신 **직전 유효값으로 나누고 싶다**면 [05번 보간](../05-interpolate/) 과 조합하세요.
- 분모가 0일 때 NA 대신 0을 반환하는 버전(`SafeDivZero`)도 따로 등록해 두면,
  "빈칸이 보기 싫다"는 요구에 표현식을 다시 짜지 않아도 됩니다.

