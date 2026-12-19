// 分項標號。
//
// 公文（文書處理手冊第16點(四)、附件3）：
//   一、 → (一) → １、 → (１) → 甲、 → (甲) → 子、 → (子)
//   以全形書寫，惟「( )」以半形為之；應另列縮格。
// 法規（中央法規標準法第8條）：
//   款冠以一、二、三；目冠以（一）、（二）、（三）；目以下依慣例用 1. → (1)。
//
// 使用方式：以 Typst 之 `+` 編號清單書寫，套用本模組之 show 規則後即自動換成上述標號，
// 並以「懸掛縮排」使續行與標號後之文字對齊。

#import "util.typ": zh-num, fw-num, stem, branch

#let item-depth = state("roc.item-depth", 0)

#let label-styles = (
  gongwen: (
    n => zh-num(n) + "、",
    n => "(" + zh-num(n) + ")",
    n => fw-num(n) + "、",
    n => "(" + fw-num(n) + ")",
    n => stem(n) + "、",
    n => "(" + stem(n) + ")",
    n => branch(n) + "、",
    n => "(" + branch(n) + ")",
  ),
  law: (
    n => zh-num(n) + "、",
    n => "（" + zh-num(n) + "）",
    n => str(n) + ".",
    n => "(" + str(n) + ")",
    n => stem(n) + "、",
    n => "（" + stem(n) + "）",
  ),
)

#let _labels(style) = if type(style) == array { style } else { label-styles.at(style) }

/// 排一個帶標號的項目：標號後接內文，續行懸掛對齊。
/// - label: 標號字串（如「一、」）。
/// - offset: 相對於外層之左縮排。
/// - depth: 內文中之巢狀清單所處層級。
#let hanging-item(label, body, offset: 0em, depth: none) = context {
  let w = measure(label).width
  block(spacing: par.leading, pad(left: offset, {
    set par(hanging-indent: w, first-line-indent: (amount: w, all: false))
    if depth != none { item-depth.update(depth) }
    label + body + parbreak()
    if depth != none { item-depth.update(depth - 1) }
  }))
}

/// 將一個 enum 依指定標號樣式重排。
/// - indent: 第一層標號相對外層之縮排。
/// - step: 每下一層，標號比上一層標號再縮排多少。
#let render-enum(it, style: "gongwen", indent: 1em, step: 1em) = context {
  let labels = _labels(style)
  let d = item-depth.get()
  let fmt = labels.at(calc.min(d, labels.len() - 1))
  let off = if d == 0 { indent } else { step }
  let n = if it.start == auto { 1 } else { it.start }
  for item in it.children {
    if item.number != auto { n = item.number }
    hanging-item(fmt(n), item.body, offset: off, depth: d + 1)
    n += 1
  }
}

/// 套用分項標號之 show 規則。用法：`#show: use-items.with(style: "law")`
#let use-items(style: "gongwen", indent: 1em, step: 1em, body) = {
  show enum: it => render-enum(it, style: style, indent: indent, step: step)
  body
}
