// 令（發布令）範例：令文不分段，動詞在前（文書處理手冊第17點）。
#import "/lib.typ": *

#let d = datetime(year: 2026, month: 12, day: 18)

#show: 令.with(
  sender: "淡江大學學生會",
  retention: "永久",
  date: d,
  number: doc-no("淡學會", serial(d, 2)),
  signature: none,  // 尚未簽名，保留空白；簽妥後改為 image("signature.png")
  seal: none,       // 尚未用印，保留空白；用印後改為 image("seal.png")
)

#block(inset: (left: 1em))[
  修正「淡江大學學生會法規標準規則」第五條、第十四條。\
  #h(1em)附修正「淡江大學學生會法規標準規則」第五條、第十四條
]
