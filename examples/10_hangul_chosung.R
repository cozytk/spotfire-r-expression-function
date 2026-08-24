# 한글 문자열의 초성만 뽑아내기 (초성 검색용 컬럼 만들기)
#
#   input1 = 문자열 컬럼
#   output = 초성 문자열. 한글이 아닌 문자는 그대로 둔다.

# ㄱㄲㄴㄷㄸㄹㅁㅂㅃㅅㅆㅇㅈㅉㅊㅋㅌㅍㅎ (호환 자모 U+3131~U+314E)
# 인코딩 사고를 피하려고 한글 리터럴 대신 코드포인트로 적는다
CHO <- intToUtf8(c(0x3131, 0x3132, 0x3134, 0x3137, 0x3138, 0x3139, 0x3141,
                   0x3142, 0x3143, 0x3145, 0x3146, 0x3147, 0x3148, 0x3149,
                   0x314A, 0x314B, 0x314C, 0x314D, 0x314E), multiple = TRUE)

HANGUL_BASE <- 0xAC00   # '가'
HANGUL_LAST <- 0xD7A3   # '힣'

to_chosung <- function(s) {
  if (is.na(s) || !nzchar(s)) return(s)
  chars <- vapply(utf8ToInt(s), function(cp) {
    if (cp >= HANGUL_BASE && cp <= HANGUL_LAST) {
      CHO[(cp - HANGUL_BASE) %/% 588 + 1]      # 588 = 중성 21 * 종성 28
    } else {
      intToUtf8(cp)
    }
  }, character(1))
  paste(chars, collapse = "")
}

output <- vapply(as.character(input1), to_chosung, character(1), USE.NAMES = FALSE)
