// 法制作業：法規草案之總說明、逐條說明、條文對照表；議案關係文書。
// 依據：中央行政機關法制作業應注意事項第三點至第七點；立法院議案關係文書格式。

#import "util.typ": zh-num, roc-date, fake-bold, plain, distribute, segment-styles
#import "items.typ": use-items
#import "page.typ": paper, default-font, default-ming-font
#import "law.typ": article-label

// ---------------------------------------------------------------------------
// 標題
// ---------------------------------------------------------------------------

#let _no-label(no, unit) = {
  if type(no) == int { article-label(no, unit: unit) }
  else if type(no) == array { article-label(no.at(0), sub: no.at(1), unit: unit) }
  else { str(no) }
}

/// 草案標題（中央行政機關法制作業應注意事項第三點、第四點、第六點、第七點）：
/// 全案修正（修正條文達二分之一）→（名稱）修正草案；
/// 部分修正（4 條以上）→（名稱）部分條文修正草案／部分規定修正草案；
/// 少數修正（3 條以下）→（名稱）第○條、第○條修正草案。
///
/// - name (str): 法規（或行政規則）名稱；名稱有修正者，以舊名稱為標題。
/// - action (str): "enact"（制定、訂定）或 "amend"（修正）。
/// - kind (str): "law"（法規，以「條」計）或 "rule"（行政規則，以「點」計）。
/// - amended (array): 修正之條（點）次，元素為整數、(條, 之幾) 或字串，如 (5, (10, 1))。
/// - total (int, none): 全部條（點）數，用以判斷是否達二分之一；none 則不判斷。
/// - suffix (str): 附加於後，如「總說明」「對照表」。
/// -> str
#let draft-title(name, action: "amend", kind: "law", amended: (), total: none, suffix: "") = {
  let unit = if kind == "rule" { "點" } else { "條" }
  if action == "enact" { return name + "草案" + suffix }
  let n = amended.len()
  let mid = if total != none and n * 2 >= total { "修正草案" }
    else if n >= 4 { if kind == "rule" { "部分規定修正草案" } else { "部分條文修正草案" } }
    else { amended.map(x => _no-label(x, unit)).join("、") + "修正草案" }
  name + mid + suffix
}

#let _title-block(t, size) = {
  set par(first-line-indent: 0em)
  block(width: 100%, below: 1em, align(center, text(size: size, fake-bold(t))))
}

// ---------------------------------------------------------------------------
// 總說明
// ---------------------------------------------------------------------------

/// 總說明：序言說明制定（修正）理由與沿革，並逐點簡要列明要點（以 `+` 清單書寫）。
/// 序言段落首行縮排二字。
///
/// - title (str, content): 標題，可用 `draft-title(..., suffix: "總說明")` 產生。
/// - body (content): 內容。
/// - size (length): 內文字級。
/// - title-size (length): 標題字級。
/// -> content
#let general-explanation(title, body, size: 14pt, title-size: 18pt) = {
  _title-block(title, title-size)
  set text(size: size)
  set par(first-line-indent: (amount: 2em, all: true))
  show: use-items.with(style: "law", indent: 0em)
  body
}

// ---------------------------------------------------------------------------
// 對照表（立法院議案關係文書格式）
// ---------------------------------------------------------------------------

// 字框固定為 1em，使行距僅由 leading 決定，不受字型影響。
#let _em-box = (top-edge: 0.88em, bottom-edge: -0.12em)

// 去除 content 開頭之空白與分段，以便控制首行縮排。
#let _trim-start(c) = {
  if type(c) != content or not c.has("children") { return c }
  let ch = c.children
  while ch.len() > 0 and (ch.first() == [ ] or ch.first().func() == parbreak) { ch = ch.slice(1) }
  ch.join()
}

// 條文欄：首段（第○條　……）頂格，續行縮一字；第二項以下首行再空二字；
// 款縮一字，續行較標號再縮一字。
#let _article-cell(c) = if c == none { [] } else {
  let body = _trim-start(c)
  set par(hanging-indent: 1em, first-line-indent: (amount: 3em, all: true))
  show: use-items.with(style: "bill", indent: 1em, step: 1em, hang: (1em, 2em, 1em, 2em))
  // 全形空格固定為一字寬，不隨左右對齊伸縮。
  show "　": h(1em)
  h(-3em) + body + parbreak()
}

// 說明欄：文字及「一、」均頂格；「一、」之續行縮一字，「(一)」之續行縮二字。
#let _note-cell(c) = if c == none { [] } else {
  set par(hanging-indent: 0em, first-line-indent: 0em)
  show: use-items.with(style: "bill", indent: 0em, step: 1em, hang: (1em, 2em, 1em, 2em))
  c + parbreak()
}

// 標題：楷體，不加粗，自表格左緣縮排。
#let _table-title(t, font, size) = block(
  above: 0em, below: 0.9em, sticky: true, pad(left: 3.8em, {
    set par(first-line-indent: 0em, hanging-indent: 0em)
    text(font: font, size: size, .._em-box, t)
  }),
)

// 外框粗線、內部細線；欄名逐字分散；跨頁時不重複欄名。
#let _table(header, columns, rows, font, size) = {
  let last = columns.len() - 1
  let (thick, thin) = (1.5pt, 0.5pt)
  set text(font: font, size: size, .._em-box)
  set par(justify: true, leading: 0.5em, spacing: 0.5em)
  // 橫線均以內容（而非格線）繪製，跨頁處始不致出現橫線。
  let rule = line(length: 100%, stroke: (thickness: thick, cap: "square"))
  let separator = table.cell(colspan: columns.len(), inset: 0pt, stroke: none, line(length: 100%, stroke: thin))
  block(above: 0pt, below: 0pt, sticky: true, rule)
  block(above: 0pt, below: 0pt, table(
    columns: columns,
    inset: (x: 0.5em, y: 0.35em),
    align: left + top,
    stroke: (x, y) => (
      left: if x == 0 { thick } else { thin },
      right: if x == last { thick } else { thin },
    ),
    ..header.map(distribute),
    ..rows.map(r => (separator, ..r)).flatten(),
  ))
  block(above: 0pt, rule)
}

/// 修正條文對照表（三欄：修正條文｜現行條文｜說明），依立法院議案關係文書格式。
/// rows 每列一個 dictionary：`(no: 5, new: [第五條　……], old: [第五條　……], note: [……])`。
/// 項與項之間空一行，自動縮排；款、目以 `+` 清單書寫。新增條文省略 old；刪除條文 new 寫 `[第十二條　（刪除）]`。
/// 修正處以 `#ins[...]` 加底線：新增文字標於修正條文欄，刪除文字標於現行條文欄。
///
/// - name (str): 法規名稱，供自動產生標題。
/// - kind (str): "law"（條文）或 "rule"（規定）。
/// - total (int, none): 全部條（點）數，供判斷標題用語，見 `draft-title`。
/// - title (auto, str, content): 標題；auto 則依 `draft-title` 規則產生。
/// - rows (array): 各列，鍵為 no（條次：整數、(10, 1) 或字串）、new、old、note。
/// - columns (array): 三欄之寬度。
/// - font (str, array): 表格內文字型（明體）。
/// - size (length): 表格內文字級。
/// - title-font (str, array): 標題字型（楷體）。
/// - title-size (length): 標題字級。
/// -> content
#let amend-table(
  name: "（法規名稱）",
  kind: "law",
  total: none,
  title: auto,
  rows: (),
  columns: (1fr, 1fr, 1fr),
  font: default-ming-font,
  size: 10.5pt,
  title-font: default-font,
  title-size: 14pt,
) = {
  let amended = rows.filter(r => "no" in r).map(r => r.no)
  let t = if title == auto {
    draft-title(name, kind: kind, amended: amended, total: total, suffix: "對照表")
  } else { title }
  _table-title(t, title-font, title-size)
  let header = if kind == "rule" { ("修正規定", "現行規定", "說明") } else { ("修正條文", "現行條文", "說明") }
  _table(header, columns, rows.map(r => (
    _article-cell(r.at("new", default: none)),
    _article-cell(r.at("old", default: none)),
    _note-cell(r.at("note", default: none)),
  )), font, size)
}

/// 制定（訂定）案之逐條說明（兩欄：條文｜說明）。
/// rows 每列一個 dictionary：`(text: [第一條　……], note: [……])`。
///
/// - name (str): 法規名稱，供自動產生標題。
/// - kind (str): "law"（條文）或 "rule"（規定）。
/// - title (auto, str, content): 標題；auto 則為「（名稱）草案」。
/// - rows (array): 各列，鍵為 text、note。
/// - columns (array): 兩欄之寬度。
/// - font (str, array): 表格內文字型（明體）。
/// - size (length): 表格內文字級。
/// - title-font (str, array): 標題字型（楷體）。
/// - title-size (length): 標題字級。
/// -> content
#let enact-table(
  name: "（法規名稱）",
  kind: "law",
  title: auto,
  rows: (),
  columns: (1fr, 1fr),
  font: default-ming-font,
  size: 10.5pt,
  title-font: default-font,
  title-size: 14pt,
) = {
  let t = if title == auto { draft-title(name, action: "enact") } else { title }
  _table-title(t, title-font, title-size)
  let header = if kind == "rule" { ("規定", "說明") } else { ("條文", "說明") }
  _table(header, columns, rows.map(r => (
    _article-cell(r.at("text", default: none)),
    _note-cell(r.at("note", default: none)),
  )), font, size)
}

/// 修正處標示（底線，標點亦連續劃線）。
///
/// - body (content): 修正之文字。
/// -> content
#let ins(body) = underline(offset: 0.16em, stroke: 0.5pt, evade: false, body)

// ---------------------------------------------------------------------------
// 議案關係文書（立法院格式）
// ---------------------------------------------------------------------------

/// 提案人、連署人名單：每列 columns 人；二字姓名中間空一字，與三字姓名等寬。
///
/// - label (str): 名單標題，如「提案人」「連署人」。
/// - names (array): 姓名。
/// - columns (int): 每列人數。
/// - indent (length): 名單左縮排。
/// -> content
#let signers(label, names, columns: 5, indent: 11em) = context {
  let l = label + "："
  let w = measure(l).width
  let cell = measure(h(5em)).width
  block(above: par.leading, below: par.leading, pad(left: indent, block(width: w + cell * columns, {
    set par(justify: false, first-line-indent: 0em, hanging-indent: w)
    l
    for n in names {
      let c = if type(n) == str and n.clusters().len() == 2 { n.clusters().join(h(1em)) } else { n }
      // 姓名過長者占用二格以上。
      let span = calc.max(1, calc.ceil((measure(c).width + measure(h(0.5em)).width) / cell))
      box(width: cell * span, c)
    }
    parbreak()
  })))
}

/// 議案關係文書（仿立法院議案關係文書）。
/// 本文依序為 `#案由[]`、`#說明[]`、`#signers("提案人", (...))`、`#signers("連署人", (...))`，
/// 換頁後接 `#amend-table(...)`。
///
/// - assembly (str): 議會名稱，如「立法院」「淡江大學學生會學生議會」。
/// - session (str, none): 屆次會期，如「第46屆第1會期第3次會議」；印於每頁頁首。
/// - bill-no (str, content, none): 議案編號（右上角）；none 不印。
/// - since (str, none): 標題旁之編號起始註記，如「中華民國41年9月起編號」；none 不印。
/// - serial (array): 字號，如 ("院總第20號", "委員提案第11008086號")，首項字級較大。
/// - date (datetime, none): 印發日期；none 不印。
/// - start-page (int): 起始頁碼。
/// - font (str, array): 標題與案由之字型（楷體）。
/// - ming-font (str, array): 其餘內文之字型（明體）。
/// - size (length): 內文字級。
/// - binding (bool): 是否印裝訂線。
/// - page-label (function, none): 頁碼格式，預設「委 59」（委員提案）。
/// - body (content): 案由、說明、提案人及連署人名單、對照表。
/// -> content
#let bill(
  assembly: "立法院",
  session: none,
  bill-no: none,
  since: none,
  serial: (),
  date: none,
  start-page: 1,
  font: default-font,
  ming-font: default-ming-font,
  size: 10.5pt,
  binding: false,
  page-label: (cur, total) => [委#h(0.5em)#cur],
  body,
) = {
  let head = assembly + (if session != none { session } else { "" }) + "議案關係文書"
  show: paper.with(
    font: ming-font, size: size, footer-size: size, binding: binding, page-label: page-label,
    margin: (top: 3.5cm, bottom: 3cm, left: 2.5cm, right: 2.4cm),
    header: align(center, text(size: size, head)),
    header-ascent: 17pt,
    footer-descent: 30pt,
  )
  set document(title: assembly + "議案關係文書")
  set text(.._em-box)
  // 說明之行距為二倍行高；「一、」縮一字，「(一)」再縮二字。
  set par(leading: 1em, spacing: 1em)
  show: use-items.with(style: "bill", indent: 1em, step: 2em)
  counter(page).update(start-page)
  segment-styles.update((
    案由: (text: (font: font, size: 14pt), par: (leading: 0.73em, spacing: 0.73em), indent: 1.86em, below: 33pt),
  ))

  let kai(size, body) = text(font: font, size: size, body)
  if bill-no != none { block(below: 14pt, width: 100%, align(right, [議案編號：#bill-no#h(1.5em)])) }
  let small = ()
  if since != none { small.push("（" + since + "）") }
  if date != none { small.push(roc-date(date) + "印發") }
  // 標題與印發日期並列；名稱過長時，日期改置於標題下方。
  block(below: 33pt, width: 100%, layout(area => {
    let title = box(kai(21pt, assembly + "議案關係文書"))
    let notes = kai(size, stack(spacing: 0pt, ..small))
    let row = pad(left: 4em, grid(columns: 2, column-gutter: 1em, align: horizon, title, notes))
    if measure(row).width <= area.width { row } else {
      stack(spacing: 8pt, title, align(right, pad(right: 1.5em, notes)))
    }
  }))
  if serial.len() > 0 {
    block(below: 33pt, for (i, s) in serial.enumerate() {
      if i > 0 { h(2em) }
      kai(if i == 0 { 21pt } else { 17pt }, s)
    })
  }
  body
  segment-styles.update((:))
}
