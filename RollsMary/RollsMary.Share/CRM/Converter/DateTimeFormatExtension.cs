using System;
using System.Globalization;
using System.Text.RegularExpressions;
using System.Windows.Data;
using System.Windows.Markup;

namespace RollsMary.Share.CRM.Converter {
    [ValueConversion(typeof(DateTime), typeof(string))]
    public class DateTimeFormatExtension : MarkupExtension, IValueConverter {
        public override object ProvideValue(IServiceProvider serviceProvider) {
            return this;
        }

        public object Convert(object value, Type targetType, object parameter, CultureInfo culture) {
            return value;
        }

        public object ConvertBack(object value, Type targetType, object parameter, CultureInfo culture) {
            var _dtstr = value?.ToString();
            if (!string.IsNullOrWhiteSpace(_dtstr)) {
                if (Regex.IsMatch(_dtstr, "^[0-9]{4}[-\\.\\\\/][0-1][1-9][-\\.\\\\/][0-3][1-9]$")) {

                } else if (Regex.IsMatch(_dtstr, "^[0-9]{4}[0-1][1-9][0-3][1-9]$")) {
                    _dtstr = $"{_dtstr.Substring(0, 4)}-{_dtstr.Substring(4, 2)}-{_dtstr.Substring(6, 2)}";
                } else if (Regex.IsMatch(_dtstr, "^[0-9]{4}[0-1][0-9]$")) {
                    _dtstr = $"{_dtstr.Substring(0, 4)}-{_dtstr.Substring(4, 2)}-01";
                } else if (Regex.IsMatch(_dtstr, "^[0-9]{4}")) {
                    _dtstr = $"{_dtstr}-01-01";
                }
            }

            DateTime dt;
            return DateTime.TryParse(_dtstr, out dt) ? dt : default(DateTime?);
        }
    }
}
