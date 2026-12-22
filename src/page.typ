// 公文紙版面（文書處理手冊附件7）：
//   A4 直式，上下 2.5 公分，右 2.5 公分；
//   左側距紙緣 1.5 公分處為裝訂線，裝訂線至本文再空 1 公分。
//   文稿有 2 頁以上者，於每頁之下緣加註頁碼（第16點(二)14）。

#import "items.typ": use-items

/// 預設字型：標楷體。
#let default-font = ("BiauKaiTC",)

/// 明體：議案關係文書之說明、對照表內文用；西文及數字用 Times New Roman。
#let default-ming-font = ((name: "Times New Roman", covers: "latin-in-cjk"), "Songti TC")

/// 預設字級。可於各文件函式以 `sizes: (body: 14pt)` 局部覆寫。
/// title 機關全銜與文別 20pt；receiver 受文者 16pt；body 本文 16pt；
/// meta 檔號、地址、發文日期、正副本等 12pt；signer 首長署名 20pt；footer 頁碼 10pt。
#let default-sizes = (
  title: 20pt,     // 機關全銜、文別
  receiver: 16pt,  // 受文者
  body: 16pt,      // 主旨、說明、辦法等本文
  meta: 12pt,      // 檔號、地址、發文日期、正副本等
  signer: 20pt,    // 首長署名
  footer: 10pt,    // 頁碼
)

/// 裝訂線：虛線，中間以「裝」「訂」「線」三字分隔。
///
/// - height (length): 裝訂線長度。
/// - size (length): 「裝」「訂」「線」之字級。
/// -> content
#let binding-line(height, size: 8pt) = {
  let seg = block(height: 1fr, width: 0pt, stroke: (left: (paint: luma(90), thickness: 0.5pt, dash: "dotted")))
  let ch(c) = text(size: size, fill: luma(90), c)
  box(width: 1em, height: height, grid(
    columns: 1em,
    rows: (1fr, auto, 1fr, auto, 1fr, auto, 1fr),
    align: center,
    row-gutter: 0.3em,
    seg, ch[裝], seg, ch[訂], seg, ch[線], seg,
  ))
}

/// 頁碼格式：第1頁，共2頁（文書處理手冊第16點(二)14）。
///
/// - cur (int): 目前頁碼。
/// - total (int): 總頁數。
/// -> content
#let default-page-label = (cur, total) => [第#(cur)頁，共#(total)頁]

/// 公文紙之頁面與字型設定（文書處理手冊附件7）：
/// A4 直式，上下右邊界 2.5 公分；左側距紙緣 1.5 公分處為裝訂線。
/// 各文件函式皆以此為底，通常不直接使用。
///
/// - font (str, array): 字型。
/// - size (length): 本文字級。
/// - footer-size (length): 頁碼字級。
/// - binding (bool): 是否印裝訂線。
/// - page-label (function, none): 頁碼格式 `(目前頁, 總頁數) => content`；none 不印。
/// - margin (dictionary): 頁邊界，鍵為 top、bottom、left、right。
/// - binding-offset (length): 裝訂線距紙張左緣之距離。
/// - header (content, none): 頁首內容；none 不印。
/// - header-ascent (relative): 頁首與本文之距離。
/// - footer-descent (relative): 頁尾與本文之距離。
/// - items (str, array): 分項標號樣式，見 `use-items`。
/// - item-indent (length): 第一層標號之縮排。
/// - leading (length): 行距與段距。
/// - body (content): 文件內容。
/// -> content
#let paper(
  font: default-font,
  size: 16pt,
  footer-size: 10pt,
  binding: true,
  page-label: default-page-label,
  margin: (top: 2.5cm, bottom: 2.5cm, left: 2.5cm, right: 2.5cm),
  binding-offset: 1.5cm,
  header: none,
  header-ascent: 30%,
  footer-descent: 30%,
  items: "gongwen",
  item-indent: 1em,
  leading: 0.5em,
  body,
) = {
  set page(
    paper: "a4",
    margin: margin,
    header: header,
    header-ascent: header-ascent,
    footer-descent: footer-descent,
    background: if binding {
      context place(
        top + left,
        dx: binding-offset - 0.5em,
        dy: margin.top,
        binding-line(page.height - margin.top - margin.bottom),
      )
    },
    footer: if page-label != none {
      context align(center, text(size: footer-size, page-label(
        counter(page).get().first(),
        counter(page).final().first(),
      )))
    },
  )
  set text(font: font, lang: "zh", region: "tw", size: size, cjk-latin-spacing: none)
  set par(justify: true, leading: leading, spacing: leading)
  show: use-items.with(style: items, indent: item-indent)
  body
}
