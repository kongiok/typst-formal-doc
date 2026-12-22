// formal-doc-template：以 Typst 撰寫中華民國公文、法規與法制作業文書。
//
//   公文　　：letter（函）、note-letter（書函）、order（令）、announcement（公告）、
//             meeting-notice（開會通知單）、memo（簽）
//   法規　　：regulation、article、point
//   法制作業：draft-title、general-explanation、amend-table、enact-table
//   議案　　：bill、signers
//
// 中文別名：函、書函、令、公告、開會通知單、簽、主旨、說明、辦法、擬辦、依據、公告事項……

#import "src/util.typ": zh-num, fw-num, stem, branch, roc-year, roc-date, roc-dot, roc-datetime, serial, doc-no, spaced, distribute, fake-bold
#import "src/items.typ": use-items, render-enum, hanging-item, label-styles
#import "src/page.typ": paper, binding-line, default-font, default-ming-font, default-sizes
#import "src/gongwen.typ": *
#import "src/law.typ": regulation, article, point, article-label, article-counter, point-counter
#import "src/draft.typ": draft-title, general-explanation, amend-table, enact-table, ins, bill, signers
