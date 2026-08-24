---
title: "04. 로그 메시지에서 계측값 추출 — 정규식"
parent: 예제 모음
nav_order: 4
---

# 04. 로그 메시지에서 계측값 추출 — 정규식
{: .no_toc }

**난이도** ★★☆ · **Level 1 · 계약 익히기** · 컬럼 함수 (Column function)

"챔버 압력 이상: PRESSURE=13.72 mTorr" 같은 문장에서 숫자만 꺼내 숫자 컬럼으로 만듭니다.

사용 데이터: [`equipment_alarm.csv`](https://github.com/cozytk/spotfire-r-expression-function/blob/main/data/equipment_alarm.csv) · [스크립트 원본](https://github.com/cozytk/spotfire-r-expression-function/blob/main/examples/04_alarm_value.R)

<details markdown="block">
  <summary>목차</summary>

1. TOC
{:toc}

</details>

### 등록 설정
{: .no_toc }

| 항목 | 값 |
|---|---|
| 이름 (Name) | `AlarmValue` |
| 함수 유형 (Function type) | 컬럼 함수 (Column function) |
| 반환 타입 (Return type) | `Real` |
| 범주 (Category) | 사용자 정의 |

**인자 순서** — 표현식 함수의 인자에는 이름이 없습니다. 순서가 계약입니다.

| 스크립트 변수 | 이 예제에서 넘기는 컬럼 |
|---|---|
| `input1` | `[MESSAGE]` |

```text
AlarmValue([MESSAGE])
```

---

## 시나리오

설비 알람 메시지가 통째로 한 컬럼에 들어 있습니다.

```text
챔버 압력 이상: PRESSURE=17.24 mTorr (임계 12.00)
냉각수 온도 상승: TEMP=28.4 C (임계 26.0)
정기 점검 알림 — 담당자 확인 필요
```

여기서 **계측값 숫자만** 뽑아 숫자 컬럼으로 만들면
알람 심각도를 값으로 정렬하고, 추세를 그리고, 임계 초과폭을 계산할 수 있습니다.
세 번째 줄처럼 숫자가 아예 없는 메시지도 섞여 있습니다.

## 왜 표현식으로는 어려운가

Spotfire 에도 정규식 함수가 있지만(`RXReplace` 등), 실제로 해보면
**"패턴에 맞는 부분만 꺼내기"** 를 표현식으로 조립하는 일이 만만치 않습니다.
문자열을 지워 나가는 방식으로 우회하게 되고, 매칭이 없는 행에서 결과가 깨집니다.

R 에서는 `regexpr` + `regmatches` 조합이 표준 관용구이고,
**매칭 여부를 벡터로 돌려주기 때문에 "없는 행"을 깔끔하게 NA 로 처리**할 수 있습니다.

## 스크립트

```r
# 알람 메시지 본문에서 계측값만 뽑아내기
#
#   input1 = 메시지 컬럼(String)
#   output = "대문자키=숫자" 패턴의 숫자. 패턴이 없는 메시지는 NA.

txt <- as.character(input1)

pos <- regexpr("[A-Z_]+=-?[0-9]+(\.[0-9]+)?", txt)
hit <- regmatches(txt, pos)                 # 매칭된 원소만 돌아온다

output <- rep(NA_real_, length(txt))        # 길이를 먼저 확보하고
output[pos > 0] <- as.numeric(sub("^[A-Z_]+=", "", hit))   # 매칭된 자리만 채운다
```

## 핵심 포인트

- `regexpr()` 은 각 원소마다 **매칭 시작 위치**(없으면 `-1`)를 돌려줍니다.
  그래서 `pos > 0` 이 곧 "이 행은 매칭됐다"는 논리 벡터가 됩니다.
- `regmatches(txt, pos)` 는 **매칭된 것만** 돌려줍니다.
  입력이 700행이어도 결과는 620개일 수 있습니다.
  그래서 결과를 바로 `output` 에 넣으면 **길이 계약 위반**입니다.

  ```r
  output <- as.numeric(regmatches(txt, pos))   # 위험. 길이가 줄어든다
  ```

  **먼저 NA 로 채운 벡터를 만들고, 매칭된 자리만 채우는 것**이 안전한 관용구입니다.
  이 패턴은 문자열뿐 아니라 "일부 행만 계산되는 모든 상황"에 그대로 씁니다.
- R 문자열에서 역슬래시는 **두 번** 씁니다. `\\.` 가 정규식의 `\.` 입니다.
- 그리스 문자·한글이 섞여 있어도 문제 없습니다. Spotfire 는 String 컬럼을
  **UTF-8 로 인코딩된 character** 로 넘겨줍니다.

{: .팁 }
> 복잡한 패턴이라면 `perl = TRUE` 를 붙여 PCRE 문법(전방탐색 등)을 쓸 수 있습니다.
> 다만 **정규식은 등록 전에 R 콘솔에서 먼저 테스트**하세요.
> Spotfire 안에서 정규식을 디버깅하는 것은 고통스럽습니다.

## 이렇게 물어보세요 (프롬프트)

```text
Spotfire TERR 표현식 함수(컬럼 함수, 반환 Real)용 R 스크립트.
input1 은 로그 메시지 character 벡터.
"PRESSURE=17.24" 처럼 [대문자/언더스코어]=[숫자] 형태에서 숫자만 뽑아 output 에 담아줘.
- 매칭이 없는 행은 NA_real_
- 출력 길이는 반드시 input1 과 같아야 함 (regmatches 가 길이를 줄이는 것 주의)
- base R 의 regexpr/regmatches 만 사용. stringr 쓰지 마
```

## 확인 & 응용

- 원본 메시지와 추출값을 나란히 놓고 20행쯤 눈으로 확인하세요.
  **정규식은 눈으로 검산하는 것 말고 더 좋은 방법이 없습니다.**
- 숫자가 없는 메시지 수 = 결과가 NA 인 행 수 인지 확인합니다.
- 응용: 키 이름만 뽑는 `AlarmKey`(String 반환), 임계값까지 뽑아
  **초과폭 = 값 − 임계** 를 반환하는 `AlarmExcess`.
  세 함수를 등록해 두면 알람 로그가 숫자 테이블처럼 다뤄집니다.

