// 以 `typst init @local/roc-template:0.1.0 my-doc` 建立。
// 其他文別（令、公告、簽、開會通知單、法規、條文對照表、議案關係文書）見 examples/。
#import "@local/roc-template:0.1.0": *

#let today = datetime.today()

#show: 函.with(
  org: "（機關全銜）",
  retention: "1年",
  address: "（郵遞區號及地址）",
  contact: (承辦人: "○○○", 電話: "(02)0000-0000", 電子信箱: "name@example.org"),
  receiver: "（受文者）",
  date: today,
  number: doc-no("○○", serial(today, 1)),
  speed: "普通件",
  attachments: none,
  to: "（正本受文者）",
  cc: none,
  signer: (title: "（首長職稱）", name: "○○○"),
)

#主旨[（全文精要，說明行文目的與期望），請查照。]

#說明[
+ 依據……辦理。
+ ……
]
