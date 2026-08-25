# Spotfire R 표현식 함수 교안

Spotfire **표현식 언어에 없는 계산**을, 표현식 안에서 쓸 수 있는 **내 함수**로 만드는 방법과
검증된 예제 모음입니다. 함수는 TERR(Spotfire Enterprise Runtime for R) 스크립트로 작성합니다.

```text
Cpk([THICKNESS], [USL], [LSL])          ← 등록하고 나면 이렇게 씁니다
WeightedAvg([UNIT_PRICE], [QTY])
BusinessDays([START_DATE], [DUE_DATE])
```

📖 **교안 사이트: <https://cozytk.github.io/spotfire-r-expression-function/>**

---

## 구성

```
.
├── docs/          교안 사이트 (GitHub Pages, Jekyll + just-the-docs)
├── examples/      예제 19종 — 설명(.md) + 붙여 넣는 코드(.R)
├── prompts/       생성형 AI 에게 주는 지침 파일 (붙여 넣어 쓰는 원문)
├── data/          실습용 CSV 5종 (교육용 가상 데이터)
└── scripts/       데이터 생성 / 예제 실행 검증 / 교안 빌드 (전부 R)
```

## 표현식 함수란

| | 데이터 함수 | **표현식 함수** |
|---|---|---|
| 결과 | 테이블·컬럼·문서 속성 여러 개 | **컬럼 하나 또는 집계값 하나** |
| 파라미터 | 이름을 붙임 | **`input1`, `input2` … → `output`** |
| 쓰는 사람 | 만든 사람 | **표현식을 쓰는 모든 사용자** |
| 언어 | Python / R(TERR) 등 | **TERR(R)** |

> 데이터 함수는 **결과**를 만들고, 표현식 함수는 **도구**를 만듭니다.

## 예제 19종

| Level | 예제 |
|---|---|
| **1. 계약 익히기** | 01 편차율(계약) · 02 안전한 나눗셈 · 03 좌표 거리(다중 인자) · 04 로그 정규식 파싱 |
| **2. 컬럼 전체를 보는 계산** | 05 결측 선형 보간 · 06 연속 구간 세션화 · 07 MAD 강건 이상치 · 08 EWMA 평활 · 09 분위수 등급 |
| **3. 문자열과 시간** | 10 한글 초성 추출 · 11 표기 흔들림 유사도 매칭 · 12 영업일 계산(시간대 함정) |
| **4. 집계 함수** | 13 최빈값 · 14 가중평균 · 15 상관계수 · 16 회귀 기울기 · 17 Cpk · 18 t 검정 p-value |
| **5. 운영** | 19 방어적 래퍼 템플릿 |

각 예제는 **시나리오 → 왜 표현식으로는 어려운가 → 등록 설정 → 스크립트 → 핵심 포인트 →
프롬프트 예시 → 확인·응용** 순으로 되어 있습니다.
## 예제 파일 구조

예제 하나가 **파일 두 개**입니다.

```
examples/14_weighted_avg.R     ← Spotfire [스크립트] 칸에 그대로 붙여 넣는 코드
examples/14_weighted_avg.md    ← 메타데이터 + 교안 본문 ({{CODE}} 자리에 위 코드가 삽입됨)
```

`.R` 파일에는 교안용 설명이 섞여 있지 않아 **손대지 않고 복사**할 수 있고,
교안 페이지의 코드는 항상 `.R` 원본에서 생성되므로 **설명과 코드가 어긋나지 않습니다.**

## AI 에게 주는 지침 파일

[`prompts/spotfire-r-expression-function.md`](prompts/spotfire-r-expression-function.md) 를
ChatGPT 프로젝트 지침 / Claude 프로젝트 지식 / `CLAUDE.md` 에 넣어 두면,
그 뒤로는 **"설비별 Cpk 구해줘"** 정도로 짧게 말해도 바로 등록할 수 있는 코드가 나옵니다.

실행 환경(`input1`/`output` 계약, 컬럼 함수 vs 집계 함수), 금지 목록(패키지·`na.omit`·정렬 미복원),
필수 관용구, 답변 형식, 자체 점검 목록, 그리고 **버전마다 다른 것을 단정하지 않는 규칙**까지 담았습니다.

교안 사이트에서 바로 복사하려면 →
[지침 파일 붙여 쓰기](https://cozytk.github.io/spotfire-r-expression-function/prompting/04-guide-file/)

## 개발자용: 로컬에서 실행하기

R 만 있으면 됩니다. 패키지는 필요 없습니다.

```bash
Rscript scripts/make_datasets.R      # 실습 데이터 생성 (시드 고정)
Rscript scripts/run_examples.R       # 예제 19종 전체 실행 검증
Rscript scripts/run_examples.R 12    # 12번만 실행
Rscript scripts/build_docs.R         # examples/ → docs/examples/, prompts/ → 지침 페이지 생성
```

`run_examples.R` 은 Spotfire 의 실행 방식을 흉내 냅니다.

```text
컬럼 함수    input1..N 에 컬럼 전체를 넣고 1회 실행 → 길이·타입 검사
집계 함수    그룹으로 쪼개 그룹마다 실행       → 스칼라 여부·타입 검사
```

그리고 Spotfire 가 거부하는 출력(길이 불일치, 스칼라 아님, list, 타입 불일치)까지 함께 잡아냅니다.

### 교안 사이트 로컬 미리보기

```bash
cd docs
bundle install
bundle exec jekyll serve --config _config.yml,_config.local.yml
# http://localhost:4000/spotfire-r-expression-function/
```

## 배포

**Settings → Pages → Source: Deploy from a branch** 상태에서 기본 브랜치의 `docs/` 폴더를
지정하면 GitHub 기본 빌더가 빌드·배포합니다. `_config.yml` 이 `remote_theme` 을 쓰므로
별도 설정이 필요 없습니다.

Pages 소스를 **GitHub Actions** 로 바꾸면 `.github/workflows/pages.yml` 이
**예제 검증 → 페이지 재생성 → 빌드** 까지 수행합니다.

## 검증 범위

- **사양**(등록 절차, 입출력 계약, 타입 매핑, 인라인 `TERR_*` 함수)은 Spotfire / TERR 공식 문서 기준
- **예제 코드 19종**은 R 에서 실제로 실행해 계약·타입·값을 검증
- 회귀 기울기는 `lm()` 과, 가중평균은 `Sum(v*w)/Sum(w)` 와 대조해 일치 확인
- **화면 배치·메뉴 이름·저장 위치처럼 버전에 따라 달라지는 것**은 단정하지 않고
  [자주 겪는 문제](https://cozytk.github.io/spotfire-r-expression-function/reference/faq/) 에
  "확인 필요" 와 확인 방법을 함께 적었습니다

## 데이터

`data/` 의 CSV 5종은 전부 `scripts/make_datasets.R` 로 생성한 **교육용 가상 데이터**입니다.
사내 실제 데이터가 아닙니다.
