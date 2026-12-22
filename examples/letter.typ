// 函（平行文）範例。編譯：typst compile --root . examples/letter.typ
#import "/lib.typ": *

#let today = datetime(year: 2026, month: 12, day: 18)

#show: 函.with(
  sender: (
    name: "淡江大學學生會",
    zip: "251301",
    address: "新北市淡水區英專路151號",
    contact: (承辦人: "王小明", 電話: "(02)2621-5656", 電子信箱: "president@example.org"),
  ),
  receiver: (
    name: "淡江大學學生事務處",
    zip: "251301",
    address: "新北市淡水區英專路151號",
  ),
  file-no: none,
  retention: "1年",
  date: today,
  number: doc-no("淡學會", serial(today, 1)),
  speed: "普通件",
  secrecy: none,
  attachments: "如說明三",
  to: "淡江大學學生事務處",
  cc: ("淡江大學學生會學生議會", "淡江大學學生會學生評議會"),
  signer: (title: "會長", name: "王小明"),
)

#主旨[檢送本會「淡江大學學生會法規標準規則部分條文修正草案」1份，請查照。]

#說明[
+ 依「淡江大學學生會組織章程」第5條及「淡江大學學生會法規標準規則」第5條規定辦理。
+ 本次修正重點如下：
  + 明定法規名稱之冠名方式，避免名稱不一致。
  + 修正生效日期之計算方式，使其與中央法規標準法第13條規定一致：
    + 法規明定自公布或發布日施行者，自公布或發布之日起算至第3日起發生效力。
+ 檢附修正草案條文對照表及總說明各1份。
]

#辦法[請於115年12月31日前惠復意見，俾利彙整後提請學生議會審議。]
