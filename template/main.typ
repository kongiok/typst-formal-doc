// 以 `typst init @local/formal-doc-template:0.1.0 my-doc` 建立。
// 其他文別（令、公告、簽、開會通知單、法規、條文對照表、議案關係文書）見 examples/。
#import "@local/formal-doc-template:0.1.0": *

#let today = datetime.today()

#show: 函.with(
  sender: (
    name: "（機關全銜）",
    zip: "（郵遞區號）",
    address: "（地址）",
    contact: (承辦人: "○○○", 電話: "(02)0000-0000", 電子信箱: "name@example.org"),
  ),
  receiver: "（受文者）",  // 郵寄時改為 (name: "…", zip: "…", address: "…")
  retention: "1年",
  date: today,
  number: doc-no("○○", serial(today, 1)),
  speed: "普通件",
  attachments: none,
  to: "（正本受文者）",
  cc: none,
  // 簽名：尚未簽名時為 none，保留空白；簽妥後將圖檔放在本檔旁邊，改為：
  // signature: image("signature.png"),
  signature: none,
  // 印信：函通常不蓋；令、公告預設保留空白，需要時改為：
  // seal: image("seal.png"),
)

#主旨[（全文精要，說明行文目的與期望），請查照。]

#說明[
+ 依據……辦理。
+ ……
]
