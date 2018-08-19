using RollsMary.Share.CRM.Utils;
using System;
using System.Collections.Generic;
using System.Globalization;
using System.Text.RegularExpressions;
using System.Windows.Data;
using System.Windows.Markup;

namespace RollsMary.Share.CRM.Converter {
    [ValueConversion(typeof(DateTime), typeof(string))]
    public class ChineseCalendarFormatExtension : MarkupExtension, IValueConverter {
        public LunarFormatType FormatType { get; set; }

        public override object ProvideValue(IServiceProvider serviceProvider) {
            return this;
        }

        public object Convert(object value, Type targetType, object parameter, CultureInfo culture) {
            var _lunar = string.Empty;

            if (value is DateTime) {
                switch (this.FormatType) {
                    case LunarFormatType.Day:
                        _lunar = ChineseCalendar.GetLunarDay((DateTime)value);
                        break;
                    case LunarFormatType.Month:
                        _lunar = $"{ChineseCalendar.GetLunarMonth(((DateTime)value).Month)}月";
                        break;
                    case LunarFormatType.YearMonth:
                        _lunar = $"{((DateTime)value).Year}年{ChineseCalendar.GetLunarMonth(((DateTime)value).Month)}月";
                        break;
                    case LunarFormatType.YearMonthDay:
                        _lunar = ChineseCalendar.GetLunarYearMonthDay((DateTime)value);
                        break;
                    default:
                        break;
                }
            }

            return _lunar;
        }

        public object ConvertBack(object value, Type targetType, object parameter, CultureInfo culture) {
            var _lunar = value?.ToString() ?? string.Empty;
            var _date = default(DateTime?);

            switch (this.FormatType) {
                case LunarFormatType.Day:
                    break;
                case LunarFormatType.Month:
                    break;
                case LunarFormatType.YearMonth: {
                        var _reg1 = "^[0-9]{4}年[正一二三四五六七八九十]{1,2}月$"; // 2018年正月
                        var _reg2 = "^[0-9]{4}年[0-1]{0,1}[0-9]月$"; // 2018年1月
                        var _reg3 = "^[0-9]{4}[0-1][0-9]$"; // 201801

                        if (Regex.IsMatch(_lunar, _reg1)) {
                            var _dt = _lunar.Split(new[] { '年', '月' }, StringSplitOptions.RemoveEmptyEntries);
                            var _year = int.Parse(_dt[0]);
                            var _month = new List<string>() { "正", "一", "二", "三", "四", "五", "六", "七", "八", "九", "十", "十一", "十二" }.IndexOf(_dt[1]);
                            _date = new DateTime(_year, _month == 0 ? 1 : _month, 1);
                        } else if (Regex.IsMatch(_lunar, _reg2)) {
                            var _dt = _lunar.Split(new[] { '年', '月' }, StringSplitOptions.RemoveEmptyEntries);
                            var _year = int.Parse(_dt[0]);
                            var _month = int.Parse(_dt[1]);
                            _date = new DateTime(_year, _month == 0 ? 1 : _month, 1);
                        } else if (Regex.IsMatch(_lunar, _reg3)) {
                            var _year = int.Parse(_lunar.Substring(0, 4));
                            var _month = int.Parse(_lunar.Substring(4, 2));
                            _date = new DateTime(_year, _month == 0 ? 1 : _month, 1);
                        } else {
                            DateTime result;
                            if (DateTime.TryParse(_lunar, out result)) {
                                _date = new DateTime(result.Year, result.Month, 1);
                            }
                        }
                    }
                    break;
                case LunarFormatType.YearMonthDay:
                    break;
                default:
                    break;
            }

            return _date;
        }
    }

    public enum LunarFormatType {
        Day,
        Month,
        YearMonth,
        YearMonthDay
    }
}
