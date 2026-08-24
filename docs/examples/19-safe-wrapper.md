---
title: "19. 방어적 래퍼 — 운영에 올리기 전에 씌우는 껍데기"
parent: 예제 모음
nav_order: 19
---

# 19. 방어적 래퍼 — 운영에 올리기 전에 씌우는 껍데기
{: .no_toc }

**난이도** ★★☆ · **Level 5 · 운영** · 컬럼 함수 (Column function)

표현식 함수가 실패하면 그 함수를 쓴 화면 전체가 멈춥니다. 내 PC 에서 잘 돌던 함수가 남의 화면에서 죽는 것을 막는 골격입니다.

사용 데이터: [`fab_measurement.csv`](https://github.com/cozytk/spotfire-r-expression-function/blob/main/data/fab_measurement.csv) · [스크립트 원본](https://github.com/cozytk/spotfire-r-expression-function/blob/main/examples/19_safe_wrapper.R)

<details markdown="block">
  <summary>목차</summary>

1. TOC
{:toc}

</details>

### 등록 설정
{: .no_toc }

| 항목 | 값 |
|---|---|
| 이름 (Name) | `SafeLogWinsor` |
| 함수 유형 (Function type) | 컬럼 함수 (Column function) |
| 반환 타입 (Return type) | `Real` |
| 범주 (Category) | 사용자 정의 |

**인자 순서** — 표현식 함수의 인자에는 이름이 없습니다. 순서가 계약입니다.

| 스크립트 변수 | 이 예제에서 넘기는 컬럼 |
|---|---|
| `input1` | `[THICKNESS]` |

```text
SafeLogWinsor([THICKNESS])
```

---

## 시나리오

함수를 만들어 팀에 공유했습니다. 그리고 **한 달 뒤 남의 화면에서 깨집니다.**

- 필터를 걸었더니 어떤 그룹에 데이터가 0행이 됐다
- 새 설비가 들어와 값이 전부 같은 컬럼이 생겼다
- 데이터 로딩이 실패해 컬럼이 통째로 결측이 됐다

내 PC 의 데이터에는 없던 모양입니다. 그리고 **표현식 함수가 실패하면
그 함수를 쓴 계산된 컬럼·차트가 함께 실패합니다.**
사용자에게는 "설명할 수 없는 오류 메시지"만 보입니다.

## 이 예제의 주제

계산 내용(로그 변환 + 양 끝 1% 절단)은 중요하지 않습니다.
**그 계산을 감싸는 껍데기**가 주제입니다. 세 겹입니다.

| 겹 | 하는 일 | 없으면 |
|---|---|---|
| 입력 정제 | 계산이 정의되지 않는 값을 NA 로 | `log10(-1)` → NaN + 경고 |
| `tryCatch` | 예상 못 한 오류를 삼키고 NA 반환 | 화면 전체 실패 |
| 길이 재확인 | 어떤 경로로 와도 길이 계약 보장 | Spotfire 가 함수 거부 |

## 스크립트

```r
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
```

## 핵심 포인트

- **`tryCatch` 는 오류만 잡습니다. 경고까지 잡지 마세요.**
  `warning = function(w) ...` 까지 붙이면 사소한 경고 하나에 결과 전체가 NA 가 됩니다.
  **조용히 전부 비어 버리는 함수**는 오류를 내는 함수보다 훨씬 찾기 어렵습니다.
  경고는 원인을 없애야지 삼킬 대상이 아닙니다.
- **길이 재확인은 형식적인 코드가 아닙니다.**
  `compute()` 가 중간에 `return()` 으로 빠져나가거나, 필터·`na.omit` 이 섞이면
  길이가 줄어드는 경로가 생깁니다. **마지막 한 줄이 그 모든 경로를 막습니다.**
- **`is.finite()` 로 `Inf` 까지 거릅니다.** `is.na()` 만으로는 `Inf` 가 통과합니다.
  앞선 계산에서 0으로 나눈 결과가 이 함수의 입력이 되는 상황은 실제로 자주 생깁니다.
- **실패를 조용히 처리하되, 알 수는 있어야 합니다.**
  `output` 이 전부 NA 인 것을 화면에서 알아볼 수 있어야 합니다.
  실무에서는 **결과 컬럼과 함께 "계산 성공 여부"를 Boolean 으로 반환하는 함수**를
  하나 더 등록해 두면, 사용자가 "값이 왜 없지?"를 스스로 판단할 수 있습니다.

{: .팁 }
> **개발 중에는 방어를 걷어내세요.** `tryCatch` 를 씌운 채로 개발하면
> 진짜 오류 메시지를 볼 수 없어 디버깅이 몇 배로 오래 걸립니다.
> 먼저 방어 없이 만들어 오류를 다 보고, **마지막에 껍데기를 씌워 배포**하는 순서가 맞습니다.

## 이렇게 물어보세요 (프롬프트)

```text
아래 R 계산을 Spotfire TERR 표현식 함수(컬럼 함수, 반환 Real)로 안전하게 감싸줘.

계산: log10 변환 후 상하위 1% 로 winsorize

방어 요구사항:
- 0 이하, Inf, NA 는 계산 전에 NA_real_ 로
- 계산 전체를 tryCatch(error 만)로 감싸고, 실패하면 입력 길이만큼 NA_real_ 반환
- 경고까지 잡지는 말 것
- 마지막에 length(output) == length(input1) 을 강제
- base R 만
```

## 확인 & 응용

- **일부러 깨뜨려 보세요.** `input1` 을 전부 NA 로, 전부 0으로, 길이 1로 바꿔 넣고
  각각 오류 없이 NA 벡터가 나오는지 확인합니다. 이게 이 예제의 유일한 테스트입니다.
- 이 골격을 [05](../05-interpolate/)·[11](../11-fuzzy-match/) 처럼 복잡한 함수에 씌워 보세요.
  운영에 올릴 함수와 실습용 함수의 차이가 여기서 갈립니다.

