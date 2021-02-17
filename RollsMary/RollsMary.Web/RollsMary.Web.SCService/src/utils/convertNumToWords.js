export default function convertToWords(num, lang) {
  const zh_TWWords = [
    "零",
    "一",
    "二",
    "三",
    "四",
    "五",
    "六",
    "七",
    "八",
    "九",
    "十"
  ];
  const zh_CNWords = [
    "零",
    "一",
    "二",
    "三",
    "四",
    "五",
    "六",
    "七",
    "八",
    "九",
    "十"
  ];
  const en_USWords = [
    "first",
    "second",
    "third",
    "fourth",
    "fifth",
    "sixth",
    "seventh",
    "eighth",
    "ninth",
    "tenth"
  ];
  const ja_JPWords = [
    "〇",
    "一",
    "二",
    "三",
    "四",
    "五",
    "六",
    "七",
    "八",
    "九",
    "十"
  ];
  const ko_KRWords = [
    "제로",
    "하나",
    "둘",
    "셋",
    "넷",
    "다섯",
    "여섯",
    "일곱",
    "여덟",
    "아홉",
    "열"
  ];
  const th_THWrods = [
    "ศูนย์",
    "หนึ่ง",
    "สอง",
    "สาม",
    "สี่",
    "ห้า",
    "หก",
    "เจ็ด",
    "แปด",
    "เก้า",
    "สิบ"
  ];

  switch (lang) {
    case "zh-TW":
      return zh_TWWords[num];
    case "zh-CN":
      return zh_CNWords[num];
    case "en-US":
      return en_USWords[num];
    case "jp-JP":
      return ja_JPWords[num];
    case "ko-KR":
      return ko_KRWords[num];
    case "th-TH":
      return th_THWrods[num];
    default:
      return zh_TWWords[num];
  }
}
