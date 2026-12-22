// 公文：函、書函、令、公告、開會（會勘）通知單、簽。
// 依據：文書處理手冊（行政院104年版）第15點至第19點、附件1、附件7、附錄6。
//
// 欄位值之約定：
//   none  → 印出欄名、內容留白（如「速別：」）。
//   false → 整列不印（如令、公告不須「受文者」）。
// 簽名（signature）、印信（seal）亦同：none → 保留空白待補；false → 不留位置。

#import "util.typ": *
#import "page.typ": paper, default-font, default-sizes, default-page-label

// ---------------------------------------------------------------------------
// 共用元件
// ---------------------------------------------------------------------------

#let _fmt(v) = {
  if v == none or v == false { [] }
  else if type(v) == datetime { roc-date(v) }
  else if type(v) == array { v.map(x => if type(x) == str { x } else { x }).join("、") }
  else { v }
}

/// 欄名＋內容一列，續行懸掛對齊於冒號之後（如「發文日期：……」）。
///
/// - name (str, content): 欄名。
/// - value (str, content, datetime, array, none, bool): 內容；datetime 轉為民國日期，陣列以「、」串接，none 或 false 留白。
/// - colon (str, content): 欄名後之冒號。
/// -> content
#let field(name, value, colon: "：") = context {
  let l = name + colon
  let w = measure(l).width
  block(spacing: par.leading, {
    set par(hanging-indent: w)
    l + _fmt(value) + parbreak()
  })
}

/// 段落（主旨、說明、辦法、依據、公告事項、擬辦……）。
/// 段名之上不冠數字；無項次時文字緊接冒號之右書寫，續行對齊；
/// 分項條列時（以 `+` 清單書寫）另列縮格書寫。字型、行距可由 `segment-styles` 依段名覆寫。
/// 通常改用 `主旨`、`說明` 等別名。
///
/// - name (str): 段名。
/// - body (content): 段落內容。
/// - colon (str, content): 段名後之冒號。
/// -> content
#let segment(name, body, colon: "：") = context {
  let st = segment-styles.get().at(name, default: (:))
  set text(..st.at("text", default: (:)))
  set par(..st.at("par", default: (:)))
  context {
    let l = name + colon
    let w = measure(l).width
    block(above: par.leading, below: st.at("below", default: par.leading), pad(left: st.at("indent", default: 0em), {
      set par(hanging-indent: w)
      l + body + parbreak()
    }))
  }
}

/// 主旨：全文精要，說明行文目的與期望；力求具體扼要，不分項。
///
/// - body (content): 段落內容。
/// -> content
#let 主旨 = segment.with("主旨")
/// 說明：敘述事實、來源或理由；分項時以 `+` 清單書寫。
///
/// - body (content): 段落內容。
/// -> content
#let 說明 = segment.with("說明")
/// 辦法：向受文者提出之具體要求；可依內容改稱「建議」「請求」「擬辦」「核示事項」。
///
/// - body (content): 段落內容。
/// -> content
#let 辦法 = segment.with("辦法")
/// 建議：「辦法」段之改稱，向上級提出建議時使用。
///
/// - body (content): 段落內容。
/// -> content
#let 建議 = segment.with("建議")
/// 請求：「辦法」段之改稱，向受文者提出請求時使用。
///
/// - body (content): 段落內容。
/// -> content
#let 請求 = segment.with("請求")
/// 擬辦：簽之第三段，承辦人提出之處理意見。
///
/// - body (content): 段落內容。
/// -> content
#let 擬辦 = segment.with("擬辦")
/// 依據：公告之依據，敘明法規名稱及條次或事實。
///
/// - body (content): 段落內容。
/// -> content
#let 依據 = segment.with("依據")
/// 公告事項：公告之具體內容；分項時以 `+` 清單書寫。
///
/// - body (content): 段落內容。
/// -> content
#let 公告事項 = segment.with("公告事項")
/// 核示事項：「辦法」段之改稱，請上級核示時使用。
///
/// - body (content): 段落內容。
/// -> content
#let 核示事項 = segment.with("核示事項")
/// 案由：議案之案由（議案關係文書用）。
///
/// - body (content): 段落內容。
/// -> content
#let 案由 = segment.with("案由")

// 檔號、保存年限（右上）
#let _file-box(file-no, retention) = {
  let rows = ()
  if file-no != false { rows += ([檔#h(2em)號：], _fmt(file-no)) }
  if retention != false { rows += ([保存年限：], _fmt(retention)) }
  if rows.len() > 0 {
    align(right, box(width: 6cm, grid(columns: (auto, 1fr), align: left, row-gutter: 0.35em, ..rows)))
  }
}

// （機關全銜）（文別）；會銜時機關名稱由上而下排列，主辦機關在前。
#let _title(org, kind) = {
  let orgs = if type(org) == array { org } else { (org,) }
  align(center, grid(
    columns: 2,
    column-gutter: 1em,
    align: horizon,
    stack(dir: ttb, spacing: 0.3em, ..orgs),
    kind,
  ))
}

// 發文者、受文者共用之格式：
//   (name: 名稱, zip: 郵遞區號, address: 地址, contact: 聯絡方式)
// 各鍵皆可省略。直接給字串、content 或陣列時，視為只有 name。
// 同一物件可兼作發文者與受文者；受文者不印 contact。
#let _party-keys = ("name", "zip", "address", "contact")

#let _party(v, role) = {
  if v == none or v == false { return (name: v, zip: none, address: none, contact: none) }
  if type(v) != dictionary { v = (name: v) }
  for k in v.keys() {
    if k not in _party-keys {
      panic(role + " 不認得鍵「" + k + "」；可用的鍵為 " + _party-keys.join("、"))
    }
  }
  (name: none, zip: none, address: none, contact: none) + v
}

#let _given(v) = v != none and v != false

// 郵遞區號與地址連寫，如「251301新北市淡水區英專路151號」。
#let _full-address(p) = {
  let parts = (p.zip, p.address).filter(_given)
  if parts.len() > 0 { parts.map(_fmt).join() }
}

// 地址、聯絡方式（發文機關）
#let _sender(p) = {
  let lines = ()
  let address = _full-address(p)
  let contact = p.contact
  if address != none { lines.push(field("地址", address)) }
  if _given(contact) {
    if type(contact) == dictionary {
      for (k, v) in contact { lines.push(field(k, v)) }
    } else {
      lines.push(field("聯絡方式", contact))
    }
  }
  if lines.len() > 0 { pad(left: 50%, stack(spacing: 0.35em, ..lines)) }
}

// 郵遞區號、地址（各占一列，不冠欄名）及「受文者：」。
#let _receiver(p, sz) = {
  text(size: sz.meta, {
    if _given(p.zip) { block(spacing: 0.5em, _fmt(p.zip)) }
    if _given(p.address) { block(spacing: 0.5em, _fmt(p.address)) }
  })
  text(size: sz.receiver, field("受文者", p.name))
}

// 預留之圖檔位置：有圖則置入，無圖則留白；兩者所占空間相同，補圖後版面不變。
#let _image-slot(img, width: auto, height: auto, alignment: left + horizon) = box(
  width: width, height: height, align(alignment, if img != none { img }),
)

// 署名（簽字章、條戳）。
//   signature: image(...)        → 置入簽名圖檔，高度自動縮放為 height；
//   signature: none、無 signer   → 尚未簽名，保留同高之空白；
//   signer: (title:, name:)      → 以文字署名；有圖時圖檔取代姓名，
//                                  只給 title 而無圖時，職銜後留白待簽；
//   signer: 其他 content         → 照印（如條戳文字），有圖時圖檔接於其後；
//   signer: false                → 不印署名，亦不留白。
#let _signature(signer, signature, size, height) = {
  if signer == false or signature == false { return }
  let name = none
  let label = signer
  if type(signer) == dictionary {
    label = signer.at("title", default: none)
    name = signer.at("name", default: none)
  }
  // 圖檔未自訂尺寸時，依預留高度等比例縮放。
  set image(height: height, fit: "contain")
  v(1.5em)
  block(breakable: false, text(size: size, {
    if label != none { label; h(1em) }
    if signature != none or (name == none and (label == none or type(signer) == dictionary)) {
      box(baseline: if label != none { 50% - 0.35em } else { 0% }, _image-slot(signature, height: height))
    } else if name != none { spaced(name, gap: 0.6em) }
  }))
}

// ---------------------------------------------------------------------------
// 函（及書函、令、公告之共同骨架）
// ---------------------------------------------------------------------------

/// 公文骨架。函、書函、令、公告均由此衍生；通常直接用 `函`（letter）等文別。
/// 欄位值之約定：none 印出欄名、內容留白；false 整列不印。
///
/// - kind (str): 文別，如「函」「書函」「令」「公告」。
/// - sender (dictionary, str, content, array): 發文者，格式為
///   `(name: 名稱, zip: 郵遞區號, address: 地址, contact: 聯絡方式)`，各鍵皆可省略；只給字串時視為 name。
///   name 為機關全銜，會銜時傳陣列（主辦機關在前）；zip 與 address 合印為「地址：」；
///   contact 可為 dictionary，如 `(承辦人: "王小明", 電話: "(02)2621-5656", 電子信箱: "x@y.z")`，逐列印出。
/// - sender-info (bool): 是否印發文者地址與聯絡方式；令、公告預設 false。
/// - receiver (dictionary, str, content, array, none, bool): 受文者，格式同 sender。
///   zip、address 各占一列印於「受文者」之上（郵寄時使用）；不印 contact。
///   name 為陣列時以「、」串接；none 留白；false 不列受文者。
/// - file-no (str, content, none, bool): 檔號。
/// - retention (str, content, none, bool): 保存年限，如「1年」「永久」。
/// - date (datetime, str, content, none): 發文日期；datetime 轉為「中華民國115年12月18日」，none 印「中華民國　年　月　日」待填。
/// - number (str, content, none): 發文字號，可用 `doc-no("淡學會", serial(date, 1))` 產生。
/// - speed (str, none, bool): 速別：最速件、速件、普通件。
/// - secrecy (str, none, bool): 密等及解密條件或保密期限。
/// - attachments (str, content, array, none, bool): 附件。
/// - to (str, content, array, none, bool): 正本。
/// - cc (str, content, array, none, bool): 副本。
/// - signer (dictionary, content, none, bool): 署名。`(title: "會長", name: "王小明")` 以文字署名；
///   只給 title 時職銜後留白待簽；其他 content 照印（如條戳文字）；false 不印亦不留白。
/// - signature (content, none, bool): 簽名圖檔，如 `image("signature.png")`，取代署名之姓名；
///   none 保留空白待補；false 不留位置。
/// - signature-height (length): 簽名圖檔之高度，亦為留白之高度。
/// - seal (content, none, bool): 印信圖檔，如 `image("seal.png")`，置於發文字號右側（附件7說明三）；
///   none 保留空白待補；false 不留位置（函、書函之預設）。
/// - seal-size (length): 印信之邊長，亦為留白之大小。
/// - font (str, array): 字型，預設標楷體。
/// - sizes (dictionary): 覆寫字級，鍵為 title、receiver、body、meta、signer、footer，如 `(body: 14pt)`。
/// - binding (bool): 是否印裝訂線。
/// - page-label (function, none): 頁碼格式 `(目前頁, 總頁數) => content`；none 不印。
/// - body (content): 本文（主旨、說明、辦法等段落）。
/// -> content
#let official(
  kind: "函",
  sender: "（機關全銜）",
  sender-info: true,
  receiver: none,
  file-no: none,
  retention: none,
  date: none,
  number: none,
  speed: none,
  secrecy: none,
  attachments: none,
  to: none,
  cc: none,
  signer: none,
  signature: none,
  signature-height: 2.4cm,
  seal: false,
  seal-size: 5.5cm,
  font: default-font,
  sizes: (:),
  binding: true,
  page-label: default-page-label,
  body,
) = {
  let sz = default-sizes + sizes
  show: paper.with(font: font, size: sz.body, footer-size: sz.footer, binding: binding, page-label: page-label)
  let from = _party(sender, "sender")
  let org = from.name
  set document(title: plain(if type(org) == array { org.first() } else { org }) + kind)

  text(size: sz.meta, _file-box(file-no, retention))
  v(0.4em)
  text(size: sz.title, _title(org, kind))
  v(0.2em)
  if sender-info { text(size: sz.meta, _sender(from)) }

  // 受文者
  if receiver != false {
    v(0.6em)
    _receiver(_party(receiver, "receiver"), sz)
  } else { v(0.6em) }

  // 發文日期、字號等；右側為印信位置
  let meta = text(size: sz.meta, {
    v(0.3em)
    field("發文日期", if date == none { roc-date(none) } else { date })
    field("發文字號", number)
    if speed != false { field("速別", speed) }
    if secrecy != false { field("密等及解密條件或保密期限", secrecy) }
    if attachments != false { field("附件", attachments) }
  })
  if seal == false { meta } else {
    set image(width: seal-size, fit: "contain")
    grid(
      columns: (1fr, seal-size),
      column-gutter: 0.5em,
      meta,
      _image-slot(seal, width: seal-size, height: seal-size, alignment: center + horizon),
    )
  }

  v(1.2em)
  body

  // 正本、副本
  if to != false or cc != false {
    v(0.8em)
    text(size: sz.meta, {
      if to != false { field("正本", to) }
      if cc != false { field("副本", cc) }
    })
  }

  _signature(signer, signature, sz.signer, signature-height)
}

/// 函：各機關處理公務（上行、平行、下行）及民眾與機關間申請與答復時使用。
/// 結構採「主旨」「說明」「辦法」3段式，可用1段完成者不必湊成2段、3段。
/// 參數見 `official`。用法：`#show: 函.with(sender: …, receiver: …, …)`
/// -> content
#let letter = official.with(kind: "函")

/// 書函：公務未決階段磋商、徵詢意見或通報，或簡單答復、寄送文件時使用。
/// 署名通常改蓋機關（單位）條戳，可傳 `signer: [（淡江大學學生會條戳）]`。參數見 `official`。
/// -> content
#let note-letter = official.with(kind: "書函")

/// 令：公布法律、發布法規命令、人事命令時使用。不分段，動詞在前。
/// 不列受文者、正副本、速別、密等、附件，不印發文者地址與聯絡方式；預設保留印信位置。
/// 參數見 `official`。
/// -> content
#let order = official.with(
  kind: "令",
  sender-info: false, receiver: false,
  speed: false, secrecy: false, attachments: false, to: false, cc: false,
  seal: none,
)

/// 公告：就主管業務或依法令規定，向公眾或特定對象宣布周知時使用。
/// 結構分「主旨」「依據」「公告事項」（或「說明」）3段。
/// 刊登於公報、電子公布欄者免蓋印信、免署首長職銜姓名（`seal: false, signer: false`）。
/// 不列受文者、正副本、速別、密等、附件，不印發文者地址與聯絡方式；預設保留印信位置。
/// 參數見 `official`。
/// -> content
#let announcement = official.with(
  kind: "公告",
  sender-info: false, receiver: false,
  speed: false, secrecy: false, attachments: false, to: false, cc: false,
  seal: none,
)

// ---------------------------------------------------------------------------
// 開會（會勘）通知單（附件1）
// ---------------------------------------------------------------------------

/// 開會（會勘）通知單（文書處理手冊附件1）。本文印於「備註」。
///
/// - prefix (str): 「開會」或「會勘」，用於標題及事由、時間、地點之欄名。
/// - sender (dictionary, str, content, array): 發文者，格式同 `official`；只印 name（機關全銜）。
/// - receiver (dictionary, str, content, array, none, bool): 受文者，格式同 `official`。
/// - file-no (str, content, none, bool): 檔號。
/// - retention (str, content, none, bool): 保存年限。
/// - date (datetime, str, content, none): 發文日期。
/// - number (str, content, none): 發文字號。
/// - speed (str, none, bool): 速別。
/// - secrecy (str, none, bool): 密等及解密條件或保密期限。
/// - attachments (str, content, array, none, bool): 附件，如「議程1份」。
/// - subject (str, content, none): 開會事由。
/// - time (str, content, none): 開會時間，可用 `roc-datetime` 產生。
/// - location (str, content, none): 開會地點。
/// - chair (str, content, none): 主持人。
/// - liaison (str, content, none): 聯絡人及電話。
/// - attendees (str, content, array, none, bool): 出席者。
/// - observers (str, content, array, none, bool): 列席者。
/// - cc (str, content, array, none, bool): 副本。
/// - signer (dictionary, content, none, bool): 署名，通常為條戳，如 `[（淡江大學學生會學生議會條戳）]`。
/// - signature (content, none, bool): 簽名或條戳圖檔；與 signer 均為 none 時保留空白待補。
/// - signature-height (length): 圖檔之高度，亦為留白之高度。
/// - font (str, array): 字型。
/// - sizes (dictionary): 覆寫字級，見 `official`。
/// - binding (bool): 是否印裝訂線。
/// - page-label (function, none): 頁碼格式；none 不印。
/// - body (content): 備註。
/// -> content
#let meeting-notice(
  prefix: "開會",
  sender: "（機關全銜）",
  receiver: none,
  file-no: none,
  retention: none,
  date: none,
  number: none,
  speed: none,
  secrecy: none,
  attachments: none,
  subject: none,
  time: none,
  location: none,
  chair: none,
  liaison: none,
  attendees: none,
  observers: none,
  cc: none,
  signer: none,
  signature: none,
  signature-height: 2.4cm,
  font: default-font,
  sizes: (:),
  binding: true,
  page-label: default-page-label,
  body,
) = {
  let sz = default-sizes + sizes
  show: paper.with(font: font, size: sz.body, footer-size: sz.footer, binding: binding, page-label: page-label)
  let org = _party(sender, "sender").name
  set document(title: plain(if type(org) == array { org.first() } else { org }) + prefix + "通知單")

  text(size: sz.meta, _file-box(file-no, retention))
  v(0.4em)
  text(size: sz.title, _title(org, prefix + "通知單"))
  v(0.6em)
  if receiver != false { _receiver(_party(receiver, "receiver"), sz) }

  text(size: sz.meta, {
    v(0.3em)
    field("發文日期", if date == none { roc-date(none) } else { date })
    field("發文字號", number)
    if speed != false { field("速別", speed) }
    if secrecy != false { field("密等及解密條件或保密期限", secrecy) }
    if attachments != false { field("附件", attachments) }
  })

  v(1.2em)
  field(prefix + "事由", subject)
  field(prefix + "時間", time)
  field(prefix + "地點", location)
  field("主持人", chair)
  field("聯絡人及電話", liaison)

  v(0.8em)
  text(size: sz.meta, {
    if attendees != false { field("出席者", attendees) }
    if observers != false { field("列席者", observers) }
    if cc != false { field("副本", cc) }
  })

  v(0.4em)
  segment("備註", body)
  _signature(signer, signature, sz.receiver, signature-height)
}

// ---------------------------------------------------------------------------
// 簽（第19點、附錄6）
// ---------------------------------------------------------------------------

/// 簽：承辦人員就職掌事項，或下級機關首長對上級機關首長有所陳述、請示、請求、建議時使用。
/// 先簽後稿者按「主旨」「說明」「擬辦」3段式；簽宜載明年月日及單位（文書處理手冊第19點、附錄6）。
///
/// - unit (str, content): 簽辦單位，印於「於」之後。
/// - date (datetime, none): 日期；none 則印「　年　月　日」待填。
/// - mode (str, content, none): 左上角標註，如「簽稿併陳」「先簽後稿」；none 不印。
/// - file-no (str, content, none, bool): 檔號。
/// - retention (str, content, none, bool): 保存年限。
/// - closing (content, none): 文末陳核語，如 `[敬陳　主任秘書　轉陳　會長]`；none 不印。
/// - signer (dictionary, content, none, bool): 承辦人署名，如 `[承辦人　王小明]`；
///   只印職稱、姓名留白待簽用 `(title: "承辦人")`。
/// - signature (content, none, bool): 簽名圖檔；與 signer 均為 none 時保留空白待補。
/// - signature-height (length): 簽名圖檔之高度，亦為留白之高度。
/// - font (str, array): 字型。
/// - sizes (dictionary): 覆寫字級，見 `official`。
/// - binding (bool): 是否印裝訂線。
/// - page-label (function, none): 頁碼格式；none 不印。
/// - body (content): 本文（主旨、說明、擬辦）。
/// -> content
#let memo(
  unit: "（單位）",
  date: none,
  mode: none,
  file-no: none,
  retention: none,
  closing: none,
  signer: none,
  signature: none,
  signature-height: 2.4cm,
  font: default-font,
  sizes: (:),
  binding: true,
  page-label: default-page-label,
  body,
) = {
  let sz = default-sizes + sizes
  show: paper.with(font: font, size: sz.body, footer-size: sz.footer, binding: binding, page-label: page-label)
  set document(title: "簽")

  grid(
    columns: (1fr, auto),
    align: (left + bottom, right + top),
    text(size: sz.meta * 1.2, if mode != none { mode }),
    text(size: sz.meta, _file-box(file-no, retention)),
  )
  v(0.2em)
  grid(
    columns: (auto, auto),
    column-gutter: 1.2em,
    align: horizon,
    text(size: sz.title * 1.4)[簽],
    text(size: sz.meta * 1.2, tracking: 0.25em, stack(
      spacing: 0.5em,
      if date == none { "　年　月　日" } else { roc-date(date, prefix: false) },
      [於#h(0.5em)#unit],
    )),
  )
  v(1.5em)
  body
  if closing != none { v(1em); closing }
  _signature(signer, signature, sz.receiver, signature-height)
}

// 中文別名
/// 函。見 `letter`。
/// -> content
#let 函 = letter
/// 書函。見 `note-letter`。
/// -> content
#let 書函 = note-letter
/// 令。見 `order`。
/// -> content
#let 令 = order
/// 公告。見 `announcement`。
/// -> content
#let 公告 = announcement
/// 開會（會勘）通知單。見 `meeting-notice`。
/// -> content
#let 開會通知單 = meeting-notice
/// 簽。見 `memo`。
/// -> content
#let 簽 = memo
