---
title: "18. t 검정 p-value — R 을 쓰는 가장 강력한 이유"
parent: 예제 모음
nav_order: 18
---

# 18. t 검정 p-value — R 을 쓰는 가장 강력한 이유
{: .no_toc }

**난이도** ★★★ · **Level 4 · 집계 함수** · 집계 함수 (Aggregation function)

설비 평균이 목표값에서 벗어난 것이 우연인가 아닌가. 통계 검정은 표현식 언어에 아예 없는 영역이고, R 에는 전부 있습니다.

사용 데이터: [`fab_measurement.csv`](https://github.com/cozytk/spotfire-r-expression-function/blob/main/data/fab_measurement.csv) · [스크립트 원본](https://github.com/cozytk/spotfire-r-expression-function/blob/main/examples/18_ttest.R)

<details markdown="block">
  <summary>목차</summary>

1. TOC
{:toc}

</details>

### 등록 설정
{: .no_toc }

| 항목 | 값 |
|---|---|
| 이름 (Name) | `TTestP` |
| 함수 유형 (Function type) | 집계 함수 (Aggregation function) |
| 반환 타입 (Return type) | `Real` |
| 범주 (Category) | 사용자 정의 |

**인자 순서** — 표현식 함수의 인자에는 이름이 없습니다. 순서가 계약입니다.

| 스크립트 변수 | 이 예제에서 넘기는 컬럼 |
|---|---|
| `input1` | `[THICKNESS]` |
| `input2` | `[TARGET]` |

```text
TTestP([THICKNESS], [TARGET])
```

{: .참고 }
> 그룹은 스크립트가 아니라 **Spotfire 가 정합니다.** 이 예제 화면에서는 축을 `EQP_ID` 로 잡았고, 스크립트는 그 그룹 수만큼 호출됩니다.

---

## 시나리오

설비별 평균 두께가 목표값과 조금씩 다릅니다.
`520.4` vs 목표 `520` — **이 차이가 의미 있는 차이인가, 그냥 흔들림인가?**

표본이 300개면 0.4의 차이도 확실한 편향일 수 있고,
표본이 15개면 2의 차이도 우연일 수 있습니다. **평균만 봐서는 판단할 수 없습니다.**

일표본 t 검정의 p-value 가 이 질문에 답합니다.
`p < 0.05` 면 "목표값에서 벗어났다고 볼 근거가 있다"는 뜻입니다.

## 왜 표현식으로는 어려운가

이건 "어렵다"가 아니라 **"없다"** 입니다.
Spotfire 표현식 언어에 통계 검정은 존재하지 않습니다.
t 분포의 누적분포함수가 필요한데, 그건 표현식으로 조립할 수 있는 종류의 것이 아닙니다.

R 에는 `t.test()` 가 있습니다. 그리고 `wilcox.test`, `shapiro.test`, `chisq.test`,
`aov`, `ks.test` 도 전부 base·stats 에 들어 있어 **추가 설치 없이 씁니다.**

**통계가 필요해지는 순간이, 표현식 함수를 R 로 만드는 가장 분명한 이유입니다.**

## 스크립트

```r
# 목표값과의 차이가 통계적으로 유의한가 (일표본 t 검정)
#
#   input1 = 측정값   input2 = 목표값(행마다 같은 값)
#   output = p-value 스칼라

x <- as.numeric(input1)
mu <- unique(as.numeric(input2)[!is.na(input2)])

x <- x[!is.na(x) & x > 0]

if (length(mu) != 1 || length(x) < 15) {
  output <- NA_real_
} else {
  # 통계 함수는 입력 모양에 따라 오류를 낸다. 함수 전체가 실패하지 않도록 감싼다.
  output <- tryCatch(round(t.test(x, mu = mu)$p.value, 6),
                     error = function(e) NA_real_)
}
```

## 핵심 포인트

- **`tryCatch` 로 감쌉니다.** 통계 함수는 입력 모양에 민감합니다.
  값이 전부 같으면 `t.test` 는 `data are essentially constant` 오류를 냅니다.
  집계 함수에서 오류가 나면 **그 그룹 하나가 아니라 화면 전체가 실패**할 수 있습니다.
  통계 함수를 부를 때는 `tryCatch` 를 기본값으로 생각하세요.
- **표본 하한을 두세요.** t 검정 자체는 표본 3개로도 돌아갑니다. 결과가 의미 없을 뿐입니다.
- **p-value 는 "차이의 크기"가 아닙니다.** 표본이 아주 많으면 실무적으로 무의미한
  0.01 의 차이도 `p < 0.001` 이 됩니다.
  **효과 크기와 함께 봐야 합니다.** `(mean(x) - mu) / sd(x)` 를 반환하는
  `EffectSize` 함수를 나란히 등록하는 것을 권합니다.
- 반환값을 그대로 쓰는 것보다 **`p < 0.05` 를 Boolean 으로 반환하는 함수**가
  화면에서는 더 쓸모 있을 때가 많습니다. 색상 규칙에 바로 연결됩니다.

{: .주의 }
> 검정을 자동화하면 **다중 비교 문제**가 따라옵니다.
> 설비 100개에 대해 p < 0.05 를 적용하면, 아무 문제가 없어도 평균 5개가 걸립니다.
> 그룹이 많을 때는 Bonferroni(`p × 그룹수`)나 FDR 보정을 고려하세요.
> `p.adjust()` 는 그룹 전체를 한 번에 봐야 하므로 **집계 함수가 아니라 데이터 함수**의 일입니다.

## 이렇게 물어보세요 (프롬프트)

```text
Spotfire TERR 표현식 함수(집계 함수, 반환 Real)용 R 스크립트.
input1=측정값, input2=목표값(행마다 같은 값이 반복) — 한 그룹의 벡터.

일표본 t 검정으로 p-value 를 구해 output 에 스칼라로 담아줘.
- 목표값은 unique() 로 꺼내고 2종류 이상이면 NA
- 측정값 0/NA 제외, 유효 표본 15개 미만이면 NA
- t.test 가 오류를 낼 수 있으니 tryCatch 로 감싸 NA_real_ 반환
- base R(stats) 만
```

## 확인 & 응용

- p-value 옆에 **평균과 표본 수**를 나란히 놓으세요. 세 숫자를 함께 봐야 해석이 됩니다.
- 검산: R 콘솔에서 한 설비의 값으로 `t.test(x, mu = 520)` 을 직접 돌려 보세요.
- 응용: 정규성 검정 `shapiro.test(x)$p.value`(표본 5000개 제한 주의),
  두 그룹 비교 `wilcox.test`, 분산 동질성 `bartlett.test`.
  **골격은 전부 같습니다.** `tryCatch` + 표본 하한 + 스칼라 반환.

