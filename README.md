# formal-doc-template

以 Typst 撰寫中華民國公文、法規與法制作業文書的範本。

| 類別 | 函式（中文別名） | 範例 |
| --- | --- | --- |
| 函 | `letter`（`函`） | `examples/letter.typ` |
| 書函 | `note-letter`（`書函`） | — |
| 令 | `order`（`令`） | `examples/order.typ` |
| 公告 | `announcement`（`公告`） | `examples/announcement.typ` |
| 開會（會勘）通知單 | `meeting-notice`（`開會通知單`） | `examples/meeting-notice.typ` |
| 簽 | `memo`（`簽`） | `examples/memo.typ` |
| 法規全文 | `regulation`、`article`、`point` | `examples/regulation.typ` |
| 修正草案條文對照表 | `amend-table` | `examples/bill.typ` |
| 制定草案總說明＋逐條說明 | `general-explanation`、`enact-table` | `examples/enact.typ` |
| 議案關係文書 | `bill`、`signers` | `examples/bill.typ` |

## 安裝與使用

```sh
mise run install   # 將本專案連結為 @local/formal-doc-template:0.1.0
mise run build     # 編譯 examples/ 至 out/

typst init @local/formal-doc-template:0.1.0 my-letter   # 由範本建立新文件
```

```typ
#import "@local/formal-doc-template:0.1.0": *

#let d = datetime(year: 2026, month: 12, day: 18)

#show: 函.with(
  sender: (name: "淡江大學學生會", address: "新北市淡水區英專路151號"),
  receiver: "淡江大學學生事務處",
  date: d,                                  // → 中華民國115年12月18日
  number: doc-no("淡學會", serial(d, 1)),   // → 淡學會字第11512180001號
  speed: "普通件",
  to: "淡江大學學生事務處",
  cc: ("學生議會", "學生評議會"),
  signer: (title: "會長", name: "王小明"),
)

#主旨[檢送……1份，請查照。]

#說明[
+ 依據……辦理。
+ 修正重點如下：
  + ……
    + ……
]
```

分項標號直接用 Typst 的 `+` 清單書寫，會自動換成正確標號並懸掛縮排：

- 公文：一、→ (一) → １、→ (１) → 甲、→ (甲) → 子、→ (子)（全形，括號半形；文書處理手冊第16點、附件3）
- 法規：一、→（一）→ 1. → (1)（中央法規標準法第8條：款、目）

### 欄位慣例

- 值為 `none`：印出欄名，內容留白（如「速別：」）。
- 值為 `false`：整列不印。令、公告預設不印受文者、正副本等（附件7「令、公告不須此項」）。
- `sender`（發文者）與 `receiver`（受文者）格式相同：`(name: "…", zip: "…", address: "…", contact: …)`，各鍵皆可省略，只給字串時視為 `name`。同一物件可兼作兩者，例如先 `#let 學務處 = (name: "淡江大學學生事務處", zip: "251301", address: "…")`，回函時當 `sender`、去函時當 `receiver`。
  - 發文者：`name` 為機關全銜（會銜傳陣列，主辦機關在前）；`zip` 與 `address` 合印為「地址：」；`contact` 可傳 dictionary，逐列印出：`(承辦人: "…", 電話: "…", 電子信箱: "…")`。令、公告、開會通知單只印 `name`。
  - 受文者：`zip`、`address` 各占一列印於「受文者」之上（郵寄時使用）；不印 `contact`。`name` 傳陣列時以「、」串接。

### 簽名與印信

```typ
signature: none,                     // 尚未簽名：保留空白
signature: image("signature.png"),   // 已簽名：置入圖檔，版面不變
seal: none,                          // 尚未用印：保留空白（令、公告預設）
seal: image("seal.png"),             // 已用印
```

- 圖檔放在文件 `.typ` 旁邊，建議用去背 PNG 或 SVG，並裁掉四周空白。圖檔自動縮放，大小以 `signature-height`（預設 2.4cm）、`seal-size`（預設 5.5cm）調整。
- 圖檔已含職銜（如「主任委員○○○」）時，不必填 `signer`。只有姓名時用 `signer: (title: "會長")`，職銜後留白或接圖檔。
- `signer: (title: "會長", name: "王小明")` 以文字署名，不留白；同時給 `signature` 時，圖檔取代姓名。
- `signer: false` 不印署名也不留白；`seal: false` 不留印信位置（函、書函預設）。
- `signature` 適用函、書函、令、公告、開會通知單、簽；`seal` 適用前四者。

- `sizes: (body: 14pt)`：覆寫字級；預設機關全銜 20pt、受文者與本文 16pt、其餘欄位 12pt。

### 法規

```typ
#show: regulation.with(
  title: "淡江大學學生會法規標準規則",
  history: ("104.06.10第34屆學生議會大會通過全文27條",),
  layout: "block",      // 或 "gazette"：條次在左欄
  numbering: "zh",      // 或 "arabic"：第 1 條
)

= 總則                       // → 第一章　總則（== 為節）
#article[條旨][條文。]       // → 第一條（條旨）
#article(sub: 1)[……]          // → 第一條之一
#article(deleted: true)       // → 第二條（刪除）
#article(no: 27)[……]          // 指定條次
#point[……]                    // 行政規則：一、二、三……
```

### 法制作業

`draft-title` 依《中央行政機關法制作業應注意事項》第四點、第七點自動決定草案標題：

| 修正條數 | 標題 |
| --- | --- |
| 達全部條文二分之一（需給 `total`） | （名稱）修正草案 |
| 4 條以上 | （名稱）部分條文修正草案（行政規則：部分規定修正草案） |
| 3 條以下 | （名稱）第五條、第十條之一修正草案 |

### 條文對照表

版面依立法院議案關係文書：明體 10.5pt、外框粗線內部細線、欄名逐字分散、跨頁不重複欄名。

```typ
#amend-table(
  name: "某某規則",
  total: 27,                                  // 全部條數，供標題判斷
  rows: (
    (
      no: 5,                                  // 標題由各列的 no 自動產生
      new: [第五條　第一項文字。

        第二項文字，應於#ins[十日]內公布。],    // 項與項之間空一行，自動縮排
      old: [第五條　第一項文字。

        第二項文字，應於#ins[十四日]內公布。],
      note: [為使……，爰修正第二項。],          // 分點時用 `+`
    ),
    (no: (10, 1), new: [第十條之一　……], note: [+ 本條新增。]),   // 新增：省略 old
  ),
)
```

`#ins[...]` 加底線：新增文字標於修正條文欄，刪除文字標於現行條文欄。制定案用 `enact-table`，版面相同。

### 議案關係文書

```typ
#show: bill.with(
  assembly: "淡江大學學生會學生議會",
  session: "第46屆第1會期第3次會議",             // 與名稱合為每頁頁首
  bill-no: "46010300340000",                   // 議案編號，可省略
  serial: ("議總第12號", "議員提案第34號"),
  date: d,
  start-page: 1,
  page-label: (cur, total) => [議#h(0.5em)#cur],   // 預設「委 1」
)

#案由[……]
#說明[……]                      // 修正要點寫在這裡，不另附總說明
#signers("提案人", (……))
#signers("連署人", (……))
#pagebreak()
#amend-table(……)
```

## 字型

預設為 macOS 內建的標楷體 `BiauKaiTC`。其他環境請傳 `font:`，例如 Windows 用 `font: "DFKai-SB"`，或安裝全字庫正楷體後用 `font: "TW-Kai"`。議案及對照表內文用明體 `Songti TC` 與 `Times New Roman`，其他環境請於 `bill` 傳 `ming-font:`、於 `amend-table`／`enact-table` 傳 `font:`（標題為 `title-font:`），例如 Windows 用 `"PMingLiU"`。字型清單只列實際安裝的字型，否則 Typst 會對缺少的字型發出警告。標楷體沒有粗體，標題以描邊模擬（`fake-bold`）。

## 依據

- 行政院《文書處理手冊》（104年7月）：公文類別與結構（第15–19點）、分項標號（附件3）、公文紙格式（附件7）、開會通知單（附件1）、作法舉例（附錄6）、數字使用原則（附錄5）
- 《中央行政機關法制作業應注意事項》（113年11月11日修正）：草案標題、總說明、逐條說明、條文對照表
- 法律統一用語表：序數用中文小寫，如「第一百十八條」，不寫「第一百一十八條」
- 立法院議事暨公報資訊網：議案關係文書格式（案由、提案人、連署人、對照表）
- 《淡江大學學生會法規錄》（民115）：法規沿革與條文排版、公文字號格式

## 授權

[MPL-2.0](LICENSE)
