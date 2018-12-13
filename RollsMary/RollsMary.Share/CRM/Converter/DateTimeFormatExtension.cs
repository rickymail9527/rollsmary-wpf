using System;
using System.Globalization;
using System.Text.RegularExpressions;
using System.Windows.Data;
using System.Windows.Markup;

namespace RollsMary.Share.CRM.Converter {
    [ValueConversion(typeof(DateTime), typeof(string))]
    public class DateTimeFormatExtension : MarkupExtension, IValueConverter, IMultiValueConverter {
        public string StringFormat { get; set; }

        public override object ProvideValue(IServiceProvider serviceProvider) {
            return this;
        }

        public object Convert(object value, Type targetType, object parameter, CultureInfo culture) {
            var dt = value as DateTime?;

            return dt?.ToString(this.StringFormat);
        }

        public object ConvertBack(object value, Type targetType, object parameter, CultureInfo culture) {
            var _dtstr = value?.ToString().Replace('年', '-').Replace('月', '-').Replace('日', ' ').Trim(' ', '-');
            if (!string.IsNullOrWhiteSpace(_dtstr)) {
                if (Regex.IsMatch(_dtstr, "^[0-9]{4}[-\\.\\\\/](0[1-9]|1[0-2])[-\\.\\\\/]((0[1-9])|((1|2)[0-9])|30|31)$")) {

                } else if (Regex.IsMatch(_dtstr, "^[0-9]{4}(0[1-9]|1[0-2])((0[1-9])|((1|2)[0-9])|30|31)$")) {
                    _dtstr = $"{_dtstr.Substring(0, 4)}-{_dtstr.Substring(4, 2)}-{_dtstr.Substring(6, 2)}";
                } else if (Regex.IsMatch(_dtstr, "^[0-9]{4}(0[1-9]|1[0-2])$")) {
                    _dtstr = $"{_dtstr.Substring(0, 4)}-{_dtstr.Substring(4, 2)}-01";
                } else if (Regex.IsMatch(_dtstr, "^[0-9]{4}$")) {
                    _dtstr = $"{_dtstr}-01-01";
                }
            }

            DateTime dt;
            return DateTime.TryParse(_dtstr, out dt) ? dt : default(DateTime?);
        }

        public object Convert(object[] values, Type targetType, object parameter, CultureInfo culture) {
            if (values?.Length == 2 && values[0] is DateTime? && values[1] is string) {
                var _dt = values[0] as DateTime?;
                var _format = values[1].ToString();

                return _dt?.ToString(_format);
            } else {
                return string.Empty;
            }
        }

        public object[] ConvertBack(object value, Type[] targetTypes, object parameter, CultureInfo culture) {
            return new[] { this.ConvertBack(value, targetTypes[0], parameter, culture) };
        }
    }
}
