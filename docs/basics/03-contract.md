---
title: 3. 입출력 계약
parent: 기초
nav_order: 3
---

# 3. 입출력 계약
{: .no_toc }

<details markdown="block">
  <summary>목차</summary>

1. TOC
{:toc}

</details>

---

표현식 함수에서 나는 오류의 대부분은 계산이 틀려서가 아니라 **계약을 어겨서** 납니다.
계약은 세 줄입니다.

## 계약 1 — 입력은 `input1`, `input2`, …

표현식에 넘긴 **순서대로** 이름이 붙습니다.

```text
GeoDistanceKm([LAT], [LON], [HUB_LAT], [HUB_LON])
                 │      │        │          └── input4
                 │      │        └───────────── input3
                 │      └────────────────────── input2
                 └───────────────────────────── input1
```

- **이름을 바꿀 수 없습니다.** 데이터 함수와 달리 파라미터에 의미 있는 이름을 붙일 수 없습니다.
- 그래서 스크립트 첫 줄에서 **의미 있는 이름으로 옮겨 담는 습관**을 권합니다.

  ```r
  lat1 <- input1; lon1 <- input2
  lat2 <- input3; lon2 <- input4
  ```

  코드를 읽는 사람이 순서를 되짚지 않아도 되고, 나중에 인자를 추가할 때 실수가 줄어듭니다.

## 계약 2 — 출력은 `output`

```r
output <- 계산결과
```

- 변수 이름은 **정확히 `output`** 입니다. `result`, `out`, `Output` 전부 안 됩니다.
- 스크립트 마지막 줄의 **값이 아니라 변수 할당**이 결과입니다.
  R 콘솔처럼 마지막 식의 값이 반환되지 않습니다.

  ```r
  (input1 - input2) / input2      # 아무 일도 일어나지 않는다
  output <- (input1 - input2) / input2   # 이렇게 해야 한다
  ```

## 계약 3 — 길이

여기서 **함수 유형**이 갈립니다.

### 컬럼 함수 — 입력과 같은 길이

문서 표현으로는 "입력과 같은 행 수의 벡터 또는 1열 data.frame".
실무에서는 **그냥 벡터로 반환**하세요. 단순합니다.

길이를 줄이는 흔한 실수들입니다.

```r
output <- na.omit(input1)                    # 결측을 지우면 길이가 준다
output <- input1[input1 > 0]                 # 필터링도 마찬가지
output <- regmatches(txt, regexpr(p, txt))   # 매칭된 것만 돌아온다
output <- unique(input1)                     # 말할 것도 없다
output <- sum(input1)                        # 스칼라 = 길이 1
```

**안전한 관용구**는 이것입니다.

```r
output <- rep(NA_real_, length(input1))   # 먼저 길이를 확보하고
output[조건] <- 계산값                     # 해당하는 자리만 채운다
```

정렬이 필요할 때도 같은 원리입니다.
정렬한 결과를 그대로 반환하지 말고 **인덱스에 대입**해서 원래 순서를 지키세요.

```r
idx <- order(input2)
output[idx] <- 정렬한상태로계산한값
```

### 집계 함수 — 스칼라 하나

```r
output <- mean(input1, na.rm = TRUE)     # 길이 1
```

- `input1` 은 **그 그룹의 값들만** 담고 있습니다. 스크립트는 그룹을 신경 쓰지 않습니다.
- 그룹은 **Spotfire 가 정합니다.** 축을 바꾸면 그룹이 바뀌고, 스크립트는 그대로입니다.
- **길이 2 이상을 반환하면 거부됩니다.** `range()`, `quantile()`, `table()` 을
  그대로 반환하는 실수가 자주 나옵니다.

```r
output <- quantile(input1, 0.9)              # 이름 붙은 길이 1 — 되긴 하지만
output <- as.numeric(quantile(input1, 0.9))  # 이렇게 이름을 떼는 편이 안전하다
output <- range(input1)                      # 길이 2 — 거부된다
```

## 계약을 어겼을 때 나는 증상

| 증상 | 대개의 원인 |
|---|---|
| 함수는 등록됐는데 결과가 비어 있음 | `output` 에 할당하지 않음 / 이름 오타 |
| 길이 관련 오류 | 컬럼 함수가 길이를 바꿈 (필터·`na.omit`·집계) |
| 값이 통째로 어긋남 (오류는 없음) | 정렬 후 원래 순서로 되돌리지 않음 |
| 타입 오류 | 반환 타입과 R 타입 불일치 → [4장](../04-datatypes/) |
| 그룹마다 같은 값 | 집계 함수인데 그룹을 스크립트에서 나누려 함 |
| 화면 전체가 실패 | 특정 그룹에서 오류 → [19번 예제](../../examples/19-safe-wrapper/) 의 방어 패턴 |

{: .팁 }
> **개발 중에는 R 콘솔에서 먼저 돌리세요.**
> `input1 <- c(1, 2, NA, 4)` 처럼 직접 만들어 놓고 스크립트를 실행한 뒤
> `length(output) == length(input1)` 을 확인하면, Spotfire 에 붙여 넣기 전에
> 계약 위반의 90% 를 잡을 수 있습니다.
> 이 저장소의 [`scripts/run_examples.R`](https://github.com/cozytk/spotfire-r-expression-function/blob/main/scripts/run_examples.R)
> 이 하는 일이 정확히 그것입니다.
