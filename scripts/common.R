# 예제 파일을 읽고 파싱하는 공통 유틸리티.
#
# 예제 하나는 파일 두 개로 이루어집니다.
#
#   examples/02_safe_div.R    Spotfire 표현식 함수의 [스크립트] 칸에 그대로 붙여 넣는 코드
#   examples/02_safe_div.md   메타데이터(YAML) + 교안 본문. 본문의 {{CODE}} 자리에 위 코드가 들어간다
#
# 이렇게 나눈 이유는 .R 파일이 "손대지 않고 복사할 수 있는 상태" 로 남아야 하기 때문입니다.
# 설명은 .md 에만 있으므로 예제 코드에는 교안용 주석이 섞이지 않습니다.

repo_root <- function() {
  args <- commandArgs(trailingOnly = FALSE)
  f <- grep("^--file=", args, value = TRUE)
  if (length(f)) return(dirname(dirname(normalizePath(sub("^--file=", "", f[1])))))
  normalizePath(".")
}

ROOT <- repo_root()
EXAMPLES_DIR <- file.path(ROOT, "examples")
DATA_DIR <- file.path(ROOT, "data")
DOCS_DIR <- file.path(ROOT, "docs")

# "key: value" 한 줄짜리 메타데이터만 다룬다. 값에 콜론이 들어가도 되도록 첫 콜론에서만 자른다.
parse_meta <- function(lines) {
  meta <- list()
  for (ln in lines) {
    if (!nzchar(trimws(ln))) next
    pos <- regexpr(":", ln, fixed = TRUE)
    if (pos < 0) stop("메타데이터 형식 오류: ", ln)
    key <- trimws(substr(ln, 1, pos - 1))
    val <- trimws(substr(ln, pos + 1, nchar(ln)))
    if (grepl('^".*"$', val)) val <- substr(val, 2, nchar(val) - 1)
    meta[[key]] <- val
  }
  meta
}

split_list <- function(x) {
  if (is.null(x) || !nzchar(x)) return(character(0))
  trimws(strsplit(x, ",", fixed = TRUE)[[1]])
}

parse_example <- function(md_path) {
  lines <- readLines(md_path, encoding = "UTF-8", warn = FALSE)
  if (length(lines) < 3 || trimws(lines[1]) != "---")
    stop(basename(md_path), ": 첫 줄이 '---' 가 아닙니다.")
  close_at <- which(trimws(lines[-1]) == "---")[1] + 1
  if (is.na(close_at)) stop(basename(md_path), ": 메타데이터 블록이 닫히지 않았습니다.")

  meta <- parse_meta(lines[2:(close_at - 1)])
  body <- paste(lines[(close_at + 1):length(lines)], collapse = "\n")

  slug <- sub("\\.md$", "", basename(md_path))
  r_path <- file.path(dirname(md_path), paste0(slug, ".R"))
  if (!file.exists(r_path)) stop(basename(md_path), ": 짝이 되는 .R 파일이 없습니다.")

  code <- paste(readLines(r_path, encoding = "UTF-8", warn = FALSE), collapse = "\n")

  list(
    slug   = slug,
    number = as.integer(sub("_.*$", "", slug)),
    meta   = meta,
    body   = trimws(body, "both"),
    code   = trimws(code, "right"),
    r_path = r_path,
    md_path = md_path,
    args   = split_list(meta$args)
  )
}

load_examples <- function() {
  files <- sort(list.files(EXAMPLES_DIR, pattern = "^[0-9]{2}_.*\\.md$", full.names = TRUE))
  lapply(files, parse_example)
}

# Spotfire 는 Date/DateTime/Time 컬럼을 POSIXct(UTC) 로 건네줍니다.
# CSV 를 그대로 읽으면 문자열이 되므로, 실행기에서 같은 모양으로 맞춰 줍니다.
read_dataset <- function(name) {
  df <- read.csv(file.path(DATA_DIR, name), stringsAsFactors = FALSE,
                 encoding = "UTF-8", na.strings = c("", "NA"))
  for (col in names(df)) {
    if (grepl("_TIME$", col)) df[[col]] <- as.POSIXct(df[[col]], tz = "UTC")
    if (grepl("_DATE$", col)) df[[col]] <- as.POSIXct(paste(df[[col]], "00:00:00"), tz = "UTC")
  }
  df
}

# Spotfire 반환 타입 -> R 쪽에서 허용되는 형태
TYPE_CHECK <- list(
  Real       = function(x) is.numeric(x),
  SingleReal = function(x) is.numeric(x),
  Currency   = function(x) is.numeric(x),
  Integer    = function(x) is.integer(x) || (is.numeric(x) && all(x[!is.na(x)] %% 1 == 0)),
  LongInteger= function(x) is.numeric(x),
  String     = function(x) is.character(x),
  Boolean    = function(x) is.logical(x),
  DateTime   = function(x) inherits(x, "POSIXt"),
  Date       = function(x) inherits(x, "POSIXt"),
  Time       = function(x) inherits(x, "POSIXt"),
  TimeSpan   = function(x) inherits(x, "difftime"),
  Binary     = function(x) is.raw(x)
)
