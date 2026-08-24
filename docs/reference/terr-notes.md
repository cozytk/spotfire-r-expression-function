---
title: TERR 주의사항
parent: 레퍼런스
nav_order: 2
---

# TERR 주의사항
{: .no_toc }

<details markdown="block">
  <summary>목차</summary>

1. TOC
{:toc}

</details>

---

## TERR 는 R 이지만 R 이 아니다

TERR(Spotfire Enterprise Runtime for R)는 R 언어와 호환되는 **별도의 실행 엔진**입니다.
Spotfire 에 번들되어 있어 설치가 필요 없다는 것이 가장 큰 장점입니다.

문법과 base·stats 함수는 R 과 같습니다. 다른 것은 주변입니다.

| 항목 | 주의 |
|---|---|
| CRAN 패키지 | **전부 되는 것이 아닙니다.** C/Fortran 코드를 R API 에 맞춰 컴파일한 패키지가 특히 문제 |
| 최신 문법 | 네이티브 파이프 `\|>`, 람다 `\(x)`, raw string `r"(...)"` 은 엔진 버전에 따라 미지원 |
| 성능 특성 | 일반 R 과 다를 수 있습니다. 벡터화의 이득은 동일하게 큽니다 |
| 실행 환경 | Analyst 는 로컬, Web Player 는 **서버 쪽 TERR** 에서 실행 |

**그래서 이 교안의 19개 예제는 전부 base·stats 만 씁니다.**
취향이 아니라, 어디서 실행되든 깨지지 않게 하려는 선택입니다.

## 안전하게 쓰는 범위

이 정도면 실무 계산의 대부분이 됩니다.

```text
벡터 연산      +  -  *  /  ^  %%  %/%  pmin  pmax  cumsum  diff  rev
조건           ifelse  which  any  all  is.na  is.finite
통계           mean  median  sd  var  quantile  mad  cor  lm  t.test  cor.test
                shapiro.test  wilcox.test  chisq.test  aov
집합/정렬      sort  order  rank  unique  duplicated  match  %in%  rle  table
문자열         paste  paste0  substr  nchar  toupper  tolower  trimws
                gsub  sub  grepl  regexpr  regmatches  sprintf  strsplit  adist
                utf8ToInt  intToUtf8
날짜           as.Date  as.POSIXct  format  difftime  seq  weekdays
보간/평활      approx  filter  splinefun
반복           vapply  sapply  lapply  Reduce  tapply  ave  split
```

## 실행 환경을 직접 확인하는 방법

**추측하지 말고 물어보세요.** 인라인 표현식으로 엔진 정보를 화면에 띄울 수 있습니다.

계산된 컬럼에 이렇게 넣습니다(아무 컬럼이나 인자로 넘기면 됩니다).

```text
TERR_String("output <- rep(R.version.string, length(input1))", [EQP_ID])
```

같은 방식으로 확인할 수 있는 것들입니다.

```text
버전       output <- rep(R.version.string, length(input1))
시간대     output <- rep(Sys.timezone(), length(input1))
플랫폼     output <- rep(R.version$platform, length(input1))
패키지     output <- rep(paste(rownames(installed.packages()), collapse=","), length(input1))
```

{: .팁 }
> **패키지 확인은 배포 전에 반드시 해보세요.**
> 특히 Web Player 에서 같은 표현식을 실행해 보면
> "내 PC 에는 있는데 서버에는 없는 패키지"를 미리 발견할 수 있습니다.
> 확인 결과가 마음에 들지 않는다면, 답은 대개 **base R 로 다시 쓰는 것**입니다.

## 패키지가 정말 필요하다면

1. 먼저 **base R 로 대체 가능한지** 검토하세요. 이 교안의 예제들이 그 증거입니다.
   보간(`approx`), 편집거리(`adist`), 이동평균(`filter`), 회귀(직접 계산) 전부 base 에 있습니다.
2. 그래도 필요하면, **표현식 함수가 아니라 데이터 함수**로 옮기는 것을 검토하세요.
   데이터 함수는 실행 시점이 명확해서 실패했을 때 영향 범위가 좁습니다.
3. 표현식 함수에서 패키지를 쓰면, **그 함수를 쓴 모든 화면이 그 패키지에 묶입니다.**

## 개발할 때의 권장 흐름

```text
[1] 일반 R(또는 TERR 콘솔)에서 base R 만으로 작성하고 테스트
        ↓
[2] 경계 입력(전부 NA / 전부 같은 값 / 길이 1 / 길이 0)으로 깨뜨려 보기
        ↓
[3] 인라인 TERR_* 로 Spotfire 안에서 실제 데이터로 확인
        ↓
[4] 표현식 함수로 등록
        ↓
[5] Web Player 에서 한 번 더 확인 (서버 환경 차이)
```

3번을 건너뛰면 "R 에서는 되는데 Spotfire 에서 안 되는" 상황의 원인을
타입 문제인지 계약 문제인지 구분하기 어려워집니다.
