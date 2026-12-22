// 法規條文排版。
// 依據：中央法規標準法第8條、第9條、第10條；中央行政機關法制作業應注意事項；
//       法律統一用語表（序數用中文小寫數字，如「第一百十八條」）。
//
//   = 總則          → 第一章　總則（章、節、款、目以 heading 層級表示）
//   #article[...]   → 第一條　……（自動編號）
//   #article(sub: 1)[...] → 第十條之一（不推進條次）
//   #article(deleted: true) → 第十二條　（刪除）
//   #point[...]     → 一、……（行政規則逐點規定，用「點」不用「條」）
//   條文內之款、目以 `+` 清單書寫：一、→（一）→ 1. →(1)

#import "util.typ": zh-num, fake-bold, plain
#import "items.typ": use-items, hanging-item, item-depth
#import "page.typ": paper, default-font

/// 條次計數器。`regulation` 開頭歸零，`article` 自動推進。
#let article-counter = counter("roc.article")
#let _article-style = state("roc.article-style", (layout: "block", numbering: "zh", gap: 1em))

/// 條次文字。例：第一條、第十條之一；`numbering: "arabic"` 則為「第 10-1 條」。
///
/// - n (int): 條次。
/// - sub (int, none): 「之幾」。
/// - numbering (str): "zh"（第一條）或 "arabic"（第 1 條，全國法規資料庫顯示方式）。
/// - unit (str): 單位，如「條」「點」。
/// -> str
#let article-label(n, sub: none, numbering: "zh", unit: "條") = {
  if numbering == "arabic" {
    "第 " + str(n) + (if sub != none { "-" + str(sub) } else { "" }) + " " + unit
  } else {
    "第" + zh-num(n) + unit + if sub != none { "之" + zh-num(sub) } else { "" }
  }
}

/// 一條條文。用法：`#article[本法依……制定之。]`、`#article[條旨][條文]`。
/// 條文內之款、目以 `+` 清單書寫：一、→（一）→ 1. → (1)。
///
/// - no (int, none): 指定條次，之後自動接續。
/// - sub (int, none): 「之幾」，如 `sub: 1` 為前條之一；不推進條次。
/// - deleted (bool): 刪除條文，只保留條次並註明「（刪除）」（中央法規標準法第10條）。
/// - ..args (content): 條文；給兩個時，前者為條旨（印於條次後之括號內）。
/// -> content
#let article(no: none, sub: none, deleted: false, ..args) = {
  let pos = args.pos()
  let (caption, body) = if pos.len() >= 2 { (pos.at(0), pos.at(1)) } else if pos.len() == 1 { (none, pos.at(0)) } else { (none, []) }
  if deleted { body = [（刪除）] }
  if no != none { article-counter.update(no) } else if sub == none { article-counter.step() }
  context {
    let st = _article-style.get()
    let n = article-counter.get().first()
    let lab = article-label(n, sub: sub, numbering: st.numbering)
    let cap = if caption != none { "（" + caption + "）" }
    if st.layout == "gazette" {
      // 條次在左欄，條文在右欄；每項另起一段。
      block(breakable: true, spacing: 0.8em, grid(
        columns: (auto, 1fr),
        column-gutter: st.gap,
        lab,
        { if cap != none { block(spacing: 0.4em, cap) }; body },
      ))
    } else {
      // 條次（條旨）獨立一行，條文置於下方（學生會法規錄等常見格式）。
      block(breakable: true, spacing: 1.2em, {
        if deleted {
          block(spacing: 0.5em, lab + h(0.5em) + body)
        } else {
          block(spacing: 0.5em, sticky: true, lab + h(0.5em) + cap)
          body
        }
      })
    }
  }
}

/// 點次計數器。`regulation` 開頭歸零，`point` 自動推進。
#let point-counter = counter("roc.point")

/// 行政規則之一點（「一、」「二、」……），點內之清單自「（一）」起。
///
/// - no (int, none): 指定點次，之後自動接續。
/// - body (content): 內容。
/// -> content
#let point(no: none, body) = {
  if no != none { point-counter.update(no) } else { point-counter.step() }
  context hanging-item(zh-num(point-counter.get().first()) + "、", body, depth: 1)
}

/// 法規全文。章、節、款、目以 heading 層級表示（`= 總則` → 第一章　總則）。
/// 依據：中央法規標準法第8條至第10條；法律統一用語表。
///
/// - title (str, content, none): 法規名稱。
/// - history (array): 沿革，每項一列，如「115.06.30第46屆學生議會大會修正通過」。
/// - history-align (alignment): 沿革對齊方式：學生會法規錄為 right；全國法規資料庫為 left。
/// - layout (str): "block"（條次獨立一行）或 "gazette"（條次在左欄）。
/// - numbering (str): "zh"（第一條）或 "arabic"（第 1 條）。
/// - divisions (array): heading 各層級之單位，預設 ("章", "節", "款", "目")；大法典可改為 ("編", "章", "節")。
/// - paragraph-indent (length): 項之首行縮排；中央法規標準法第8條「項不冠數字，空二字書寫」者設為 2em。
/// - item-indent (length): 款之縮排。
/// - font (str, array): 字型。
/// - size (length): 本文字級。
/// - title-size (length): 法規名稱字級。
/// - binding (bool): 是否印裝訂線。
/// - page-label (function, none): 頁碼格式 `(目前頁, 總頁數) => content`；none 不印。
/// - body (content): 條文。
/// -> content
#let regulation(
  title: none,
  history: (),
  history-align: right,
  layout: "block",
  numbering: "zh",
  divisions: ("章", "節", "款", "目"),
  paragraph-indent: 0em,
  item-indent: 0em,
  font: default-font,
  size: 14pt,
  title-size: 20pt,
  binding: false,
  page-label: (cur, total) => str(cur),
  body,
) = {
  show: paper.with(font: font, size: size, binding: binding, page-label: page-label, items: "law", item-indent: item-indent)
  set par(first-line-indent: (amount: paragraph-indent, all: true)) if paragraph-indent != 0em
  set document(title: plain(title))
  _article-style.update((layout: layout, numbering: numbering, gap: 1em))
  article-counter.update(0)
  point-counter.update(0)

  set heading(numbering: (..n) => {
    let lv = n.pos().len()
    "第" + zh-num(n.pos().last()) + divisions.at(calc.min(lv, divisions.len()) - 1)
  })
  show heading: it => {
    set text(size: if it.level == 1 { size * 1.15 } else { size })
    set par(first-line-indent: 0em)
    block(width: 100%, above: 1.6em, below: 1em, sticky: true, align(center, fake-bold(counter(heading).display(it.numbering) + h(1em) + it.body)))
  }

  if title != none {
    align(center, text(size: title-size, fake-bold(title)))
    v(0.5em)
  }
  if history.len() > 0 {
    align(history-align, text(size: size * 0.7, {
      set par(first-line-indent: 0em, leading: 0.35em, spacing: 0.35em)
      for h in history { block(spacing: 0.35em, h) }
    }))
    v(1em)
  }
  body
}
