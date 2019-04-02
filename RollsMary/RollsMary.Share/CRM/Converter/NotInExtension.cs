using System;
using System.Globalization;
using System.Linq;
using System.Windows.Data;
using System.Windows.Markup;

namespace RollsMary.Share.CRM.Converter {
    public class NotInExtension : MarkupExtension, IValueConverter {
        public string List { get; set; }

        public object Convert(object value, Type targetType, object parameter, CultureInfo culture) {
            var _value = value?.ToString();
            var _result = true;

            if (_value != null && List != null) {
                var _items = List.Split(new[] { ',' }, StringSplitOptions.RemoveEmptyEntries).Select(item => item.Trim()).Distinct();

                _result = _items.Count(item => item == _value) == 0;
            }

            return _result;
        }

        public object ConvertBack(object value, Type targetType, object parameter, CultureInfo culture) {
            throw new NotImplementedException();
        }

        public override object ProvideValue(IServiceProvider serviceProvider) {
            return this;
        }
    }
}
