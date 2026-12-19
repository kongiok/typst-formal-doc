// 法制作業：法規草案之總說明、逐條說明、條文對照表；議案關係文書。
// 依據：中央行政機關法制作業應注意事項第三點至第七點；立法院議案關係文書格式。

#import "util.typ": zh-num, roc-date, fake-bold, spaced, plain
#import "items.typ": use-items
#import "page.typ": paper, default-font
#import "law.typ": article-label

// ---------------------------------------------------------------------------
// 標題
// ---------------------------------------------------------------------------

#let _no-label(no, unit) = {
  if type(no) == int { article-label(no, unit: unit) }
  else if type(no) == array { article-label(no.at(0), sub: no.at(1), unit: unit) }
  else { str(no) }
}

/// 草案標題（法制作業應注意事項第三點、第四點、第六點、第七點）。
///
/// - name: 法規（或行政規則）名稱；名稱有修正者，以舊名稱為標題。
/// - action: "enact"（制定、訂定）或 "amend"（修正）。
/// - kind: "law"（法規，以「條」計）或 "rule"（行政規則，以「點」計）。
/// - amended: 修正之條（點）次陣列，元素為整數、(條, 之幾) 或字串，如 (5, (10, 1))。
/// - total: 全部條（點）數；修正條文達二分之一者為「修正草案」。
/// - suffix: 附加於後，如「總說明」「條文對照表」。
///
/// 規則：
///   全案修正（≥ 1/2）　→（名稱）修正草案
///   部分修正（≥ 4）　　→（名稱）部分條文修正草案／部分規定修正草案
///   少數修正（≤ 3）　　→（名稱）第○條、第○條修正草案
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
#let general-explanation(title, body, size: 14pt, title-size: 18pt) = {
  _title-block(title, title-size)
  set text(size: size)
  set par(first-line-indent: (amount: 2em, all: true))
  show: use-items.with(style: "law", indent: 0em)
  body
}

// ---------------------------------------------------------------------------
// 對照表
// ---------------------------------------------------------------------------

#let _cell(c) = if c == none { [] } else {
  set par(justify: true, first-line-indent: 0em)
  c
}

#let _table(header, columns, rows, size) = {
  set text(size: size)
  show: use-items.with(style: "law", indent: 0em)
  table(
    columns: columns,
    inset: (x: 0.5em, y: 0.6em),
    align: left + top,
    stroke: 0.6pt,
    table.header(..header.map(h => table.cell(align: center + horizon, fill: luma(235), h))),
    ..rows.flatten(),
  )
}

/// 修正條文對照表（三欄：修正條文｜現行條文｜說明）。
///
/// rows：每列一個 dictionary：
///   (no: 5, new: [第五條　……], old: [第五條　……], note: [……])
///   - no：條次（供自動標題用），可為整數、(10, 1)（第十條之一）或字串。
///   - 新增條文 old 省略；刪除條文 new 可寫 [第十二條　（刪除）]。
/// title：auto 則依 draft-title 規則產生。
/// 修正處可用 `#ins[...]`（加底線）標示。
#let amend-table(
  name: "（法規名稱）",
  kind: "law",
  total: none,
  title: auto,
  rows: (),
  columns: (1fr, 1fr, 1fr),
  size: 12pt,
  title-size: 18pt,
) = {
  let amended = rows.filter(r => "no" in r).map(r => r.no)
  let t = if title == auto {
    draft-title(name, kind: kind, amended: amended, total: total, suffix: if kind == "rule" { "對照表" } else { "條文對照表" })
  } else { title }
  _title-block(t, title-size)
  let header = if kind == "rule" { ([修正規定], [現行規定], [說明]) } else { ([修正條文], [現行條文], [說明]) }
  _table(header, columns, rows.map(r => (
    _cell(r.at("new", default: none)),
    _cell(r.at("old", default: none)),
    _cell(r.at("note", default: none)),
  )), size)
}

/// 制定（訂定）案之逐條說明（兩欄：條文｜說明）。
/// rows：(text: [第一條　……], note: [……])
#let enact-table(
  name: "（法規名稱）",
  kind: "law",
  title: auto,
  rows: (),
  columns: (1fr, 1fr),
  size: 12pt,
  title-size: 18pt,
) = {
  let t = if title == auto { draft-title(name, action: "enact") } else { title }
  _title-block(t, title-size)
  let header = if kind == "rule" { ([規定], [說明]) } else { ([條文], [說明]) }
  _table(header, columns, rows.map(r => (
    _cell(r.at("text", default: none)),
    _cell(r.at("note", default: none)),
  )), size)
}

/// 修正處標示（底線）。
#let ins(body) = underline(offset: 0.15em, body)

// ---------------------------------------------------------------------------
// 議案關係文書（立法院格式）
// ---------------------------------------------------------------------------

/// 提案人、連署人名單：每列若干人，姓名逐字排開。
#let signers(label, names, columns: 5, size: none) = context {
  let l = label + "："
  let w = measure(l).width
  block(spacing: 0.8em, grid(
    columns: (w, ..((1fr,) * columns)),
    row-gutter: 0.6em,
    l,
    ..names.enumerate().map(((i, n)) => {
      let cell = spaced(n, gap: 0.3em)
      if i > 0 and calc.rem(i, columns) == 0 { ([], cell) } else { (cell,) }
    }).flatten(),
  ))
}

/// 議案關係文書（仿立法院議案關係文書）。
///
/// - assembly: 議會名稱，如「立法院」「淡江大學學生會學生議會」。
/// - session: 屆次會期，如「第46屆第1會期第3次大會」。
/// - serial: 右上角編號，如 ("議總第12號", "議員提案第34號")。
/// - date: 印發日期。
/// 本文常用 `#案由[]`、`#說明[]`、`#signers("提案人", (...))`，其後接總說明與對照表。
#let bill(
  assembly: "立法院",
  session: none,
  serial: (),
  date: none,
  font: default-font,
  size: 14pt,
  binding: false,
  page-label: (cur, total) => [－#(cur)－],
  body,
) = {
  show: paper.with(font: font, size: size, binding: binding, page-label: page-label, items: "law")
  set document(title: assembly + "議案關係文書")
  align(center, text(size: size * 1.15, fake-bold(assembly + (if session != none { session } else { "" }) + "議案關係文書")))
  v(0.3em)
  grid(
    columns: (1fr, auto),
    align: (left + bottom, right),
    text(size: size * 0.85, if date != none { roc-date(date) + "印發" }),
    if serial.len() > 0 {
      box(stroke: 0.6pt, inset: 0.5em, text(size: size * 0.85, stack(spacing: 0.4em, ..serial)))
    },
  )
  v(1em)
  body
}
