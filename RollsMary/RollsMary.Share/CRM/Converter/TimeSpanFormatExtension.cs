using System;
using System.Globalization;
using System.Text.RegularExpressions;
using System.Windows.Data;
using System.Windows.Markup;

namespace RollsMary.Share.CRM.Converter {
    [ValueConversion(typeof(TimeSpan), typeof(string))]
    public sealed class TimeSpanFormatExtension : MarkupExtension, IValueConverter {
        public string StringFormat { get; set; }

        public object Convert(object value, Type targetType, object parameter, CultureInfo culture) {
            var _ts = (TimeSpan)value;
            if (string.IsNullOrWhiteSpace(this.StringFormat))
                this.StringFormat = @"hh\:mm\:ss";

            return _ts.ToString(this.StringFormat);
        }

        public object ConvertBack(object value, Type targetType, object parameter, CultureInfo culture) {
            var _reg1 = $"^([0-1][0-9]|2[0-3])[0-5][0-9][0-5]?[0-9]?$";
            var _reg2 = $"^([0-1]?[0-9]|2[0-3])[:][0-5]?[0-9][:]?[0-5]?[0-9]?$";

            var _ts = new TimeSpan(0, 0, 0);
            var _text = value?.ToString() ?? string.Empty;

            if (Regex.IsMatch(_text, _reg1)) {
                _text = string.Join(":", new[] { _text.Substring(0, 2), _text.Substring(2, 2), _text.Length > 4 ? _text.Substring(4, 2) : string.Empty }).Trim(':');
            } else if (Regex.IsMatch(_text, _reg2)) {
                _text = string.Join(":", _text.Split(new[] { ':' }, StringSplitOptions.RemoveEmptyEntries));
            }

            TimeSpan.TryParse(_text, out _ts);

            return _ts;
        }

        public override object ProvideValue(IServiceProvider serviceProvider) {
            return this;
        }
    }
}
