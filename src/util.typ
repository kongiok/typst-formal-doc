// 共用工具：中文數字、民國日期、發文字號、字距等。

#let _digits = ("零", "一", "二", "三", "四", "五", "六", "七", "八", "九")
#let _units = ("", "十", "百", "千")

// 一萬以下之中文數字。依「法律統一用語表」：
// 「第九十八條」不寫「第九八條」；「第一百十八條」不寫「第一百『一』十八條」。
#let _zh-small(n) = {
  if n < 10 { return _digits.at(n) }
  if n < 20 { return "十" + if n > 10 { _digits.at(n - 10) } else { "" } }
  let out = ""
  let zero = false
  for p in (3, 2, 1, 0) {
    let d = calc.rem(calc.quo(n, calc.pow(10, p)), 10)
    if d == 0 {
      if out != "" { zero = true }
    } else {
      if zero { out += "零"; zero = false }
      // 百位以上之十位為一時，只寫「十」。
      if p == 1 and d == 1 and out != "" { out += "十" } else { out += _digits.at(d) + _units.at(p) }
    }
  }
  out
}

/// 阿拉伯數字轉中文小寫數字（法規序數用）。例：118 → 一百十八。
/// 依「法律統一用語表」：「第九十八條」不寫「第九八條」；「第一百十八條」不寫「第一百一十八條」。
///
/// - n (int): 非負整數。
/// -> str
#let zh-num(n) = {
  assert(type(n) == int and n >= 0, message: "zh-num：須為非負整數")
  if n < 10000 { return _zh-small(n) }
  let hi = calc.quo(n, 10000)
  let lo = calc.rem(n, 10000)
  zh-num(hi) + "萬" + if lo == 0 { "" } else if lo < 1000 { "零" + _zh-small(lo) } else { _zh-small(lo) }
}

/// 全形阿拉伯數字。例：12 → １２。
///
/// - n (int, str): 數字。
/// -> str
#let fw-num(n) = str(n).clusters().map(c => str.from-unicode(str.to-unicode(c) + 0xFEE0)).join()

#let _stems = ("甲", "乙", "丙", "丁", "戊", "己", "庚", "辛", "壬", "癸")
#let _branches = ("子", "丑", "寅", "卯", "辰", "巳", "午", "未", "申", "酉", "戌", "亥")

/// 天干序（甲、乙、丙……），超過十則以「甲1」形式延伸。
///
/// - n (int): 序數，自 1 起。
/// -> str
#let stem(n) = if n <= 10 { _stems.at(n - 1) } else { _stems.at(calc.rem(n - 1, 10)) + str(calc.quo(n - 1, 10)) }
/// 地支序（子、丑、寅……），超過十二則以「子1」形式延伸。
///
/// - n (int): 序數，自 1 起。
/// -> str
#let branch(n) = if n <= 12 { _branches.at(n - 1) } else { _branches.at(calc.rem(n - 1, 12)) + str(calc.quo(n - 1, 12)) }

/// 民國年。例：2026 年 → 115。
///
/// - d (datetime): 日期。
/// -> int
#let roc-year(d) = d.year() - 1911

/// 民國日期。例：中華民國115年12月18日。
/// 數字依「公文書橫式書寫數字使用原則」用阿拉伯數字。
///
/// - d (datetime, none): 日期；none 則傳回「中華民國　年　月　日」待填。
/// - prefix (bool): 是否冠「中華民國」。
/// - zh (bool): 是否改用中文數字（法規條文內之日期）。
/// -> str
#let roc-date(d, prefix: true, zh: false) = {
  if d == none { return "中華民國　年　月　日" }
  let f = if zh { zh-num } else { str }
  (if prefix { "中華民國" } else { "" }) + f(roc-year(d)) + "年" + f(d.month()) + "月" + f(d.day()) + "日"
}

/// 民國日期之點分格式。例：115.12.18（法規沿革常用）。
///
/// - d (datetime): 日期。
/// -> str
#let roc-dot(d) = str(roc-year(d)) + "." + (if d.month() < 10 { "0" } else { "" }) + str(d.month()) + "." + (if d.day() < 10 { "0" } else { "" }) + str(d.day())

#let _pad(n, w) = {
  let s = str(n)
  while s.len() < w { s = "0" + s }
  s
}

/// 依日期與流水號產生文號數字：民國年 3 碼、月日 4 碼、流水號。
/// 例：`serial(datetime(year: 2026, month: 12, day: 18), 1)` → 11512180001
///
/// - d (datetime): 發文日期。
/// - seq (int): 當日流水號。
/// - digits (int): 流水號位數，不足補零。
/// -> str
#let serial(d, seq, digits: 4) = str(roc-year(d)) + _pad(d.month(), 2) + _pad(d.day(), 2) + _pad(seq, digits)

/// 發文字號。例：`doc-no("淡學會", "11512180001")` → 淡學會字第11512180001號
///
/// - word (str): 機關代字。
/// - number (str, int): 文號數字，可用 `serial` 產生。
/// -> str
#let doc-no(word, number) = word + "字第" + str(number) + "號"

/// 將字串逐字以固定間距排開，供署名、標題用。例：「王　小　明」。
///
/// - s (str, content): 文字；非字串者照原樣傳回。
/// - gap (length): 字間距離。
/// -> content
#let spaced(s, gap: 0.5em) = {
  if type(s) != str { return s }
  s.clusters().join(h(gap))
}

/// 段落（主旨、說明、案由……）之版式覆寫，以段名為鍵，供 `bill` 等改變字型、行距用。
/// 值為 dictionary：text、par（set 規則參數）、indent（左縮排）、below（段後距離）。
/// 例：`segment-styles.update((案由: (text: (size: 14pt), indent: 2em)))`
#let segment-styles = state("roc.segment-styles", (:))

/// 將字串逐字均勻分散至整個可用寬度。例：對照表欄名「修　正　條　文」。
///
/// - s (str): 文字。
/// -> content
#let distribute(s) = s.clusters().join(h(1fr))

/// 以描邊模擬粗體（標楷體多無粗體字重）。
///
/// - body (content, str): 文字。
/// - amount (length): 描邊粗細。
/// -> content
#let fake-bold(body, amount: 0.035em) = text(stroke: amount + black, body)

/// 取 content 之純文字（供判斷與標題計算）。
///
/// - c (content, str, none): 內容；none 傳回空字串。
/// -> str
#let plain(c) = {
  if c == none { return "" }
  if type(c) == str { return c }
  if c.has("text") { return c.text }
  if c.has("children") { return c.children.map(plain).join() }
  if c.has("body") { return plain(c.body) }
  if c == [ ] { return " " }
  ""
}

#let _weekdays = ("一", "二", "三", "四", "五", "六", "日")

/// 會議時間。例：115年12月20日（星期日）下午2時30分。
///
/// - d (datetime): 日期時間；未含時分者只印日期與星期。
/// - prefix (bool): 是否冠「中華民國」。
/// - clock24 (bool): 是否用 24 小時制（如「14時30分」），否則用上午、中午、下午。
/// -> str
#let roc-datetime(d, prefix: false, clock24: false) = {
  let s = roc-date(d, prefix: prefix) + "（星期" + _weekdays.at(d.weekday() - 1) + "）"
  if d.hour() == none { return s }
  let h = d.hour()
  let hm = if clock24 { str(h) + "時" } else {
    (if h < 12 { "上午" } else if h == 12 { "中午" } else { "下午" }) + str(if h > 12 { h - 12 } else { h }) + "時"
  }
  s + hm + if d.minute() != 0 { str(d.minute()) + "分" } else if clock24 { "00分" } else { "" }
}
