// 令（發布令）範例：令文不分段，動詞在前（文書處理手冊第17點）。
#import "/lib.typ": *

#let d = datetime(year: 2026, month: 12, day: 18)

#show: 令.with(
  org: "淡江大學學生會",
  retention: "永久",
  date: d,
  number: doc-no("淡學會", serial(d, 2)),
  signer: (title: "會長", name: "王小明"),
  // seal: image("seal.png", width: 4cm),  // 印信位置（限令、公告）
)

#block(inset: (left: 1em))[
  修正「淡江大學學生會法規標準規則」第五條、第十四條。\
  #h(1em)附修正「淡江大學學生會法規標準規則」第五條、第十四條
]
