// 開會通知單範例（文書處理手冊附件1）。
#import "/lib.typ": *

#let d = datetime(year: 2026, month: 12, day: 18)

#show: 開會通知單.with(
  sender: "淡江大學學生會學生議會",
  retention: "1年",
  receiver: "如出列席者",
  date: d,
  number: doc-no("淡學議", serial(d, 12)),
  speed: "速件",
  attachments: "議程1份",
  subject: "召開第46屆學生議會第1會期第3次大會",
  time: roc-datetime(datetime(year: 2026, month: 12, day: 23, hour: 18, minute: 30, second: 0)),
  location: "本校商管大樓B302A教室",
  chair: "議長 林小芬",
  liaison: "秘書長 張小強 (02)2621-5656",
  attendees: "本會全體議員",
  observers: ("學生會會長", "學生會行政中心各部部長"),
  cc: "淡江大學學生會學生評議會",
  signer: [（淡江大學學生會學生議會條戳）],
)

+ 請出席者準時出席；不克出席者，請依議事準則第8條規定事先請假。
+ 本次會議資料將另以電子郵件寄送。
