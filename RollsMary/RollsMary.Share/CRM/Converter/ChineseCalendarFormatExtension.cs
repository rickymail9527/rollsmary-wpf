using RollsMary.Share.CRM.Utils;
using System;
using System.Globalization;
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
                    case LunarFormatType.YearMonthDay:
                        _lunar = ChineseCalendar.GetLunarYearMonthDay((DateTime)value);
                        break;
                    default:
                        _lunar = ChineseCalendar.GetLunarDay((DateTime)value);
                        break;
                }
            }

            return _lunar;
        }

        public object ConvertBack(object value, Type targetType, object parameter, CultureInfo culture) {
            throw new NotImplementedException();
        }
    }

    public enum LunarFormatType {
        Day,
        YearMonthDay
    }
}
