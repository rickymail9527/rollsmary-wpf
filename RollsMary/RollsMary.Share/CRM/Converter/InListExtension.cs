using System;
using System.Collections.Generic;
using System.Globalization;
using System.Linq;
using System.Windows.Data;
using System.Windows.Markup;

namespace RollsMary.Share.CRM.Converter {
    public class InListExtension : MarkupExtension, IValueConverter, IMultiValueConverter {
        public object Convert(object value, Type targetType, object parameter, CultureInfo culture) {
            var _result = false;

            if (value != null && parameter != null) {
                _result = (bool)this.Convert(new[] { value, parameter }, targetType, null, culture);
            }

            return _result;
        }

        public object Convert(object[] values, Type targetType, object parameter, CultureInfo culture) {
            var _result = false;

            if (values?.Length == 2 && values[0] != null && values[1] != null && (values[0] is string || values[0] is char) && (values[1] is string || values[1] is char || values[1] is IEnumerable<string>)) {
                var _value = values[0]?.ToString();

                var _items = default(IEnumerable<string>);

                if (values[1] is IEnumerable<string>)
                    _items = values[1] as IEnumerable<string>;
                else
                    _items = values[1].ToString().Split(new[] { ',' }, StringSplitOptions.RemoveEmptyEntries).Select(item => item.Trim()).Distinct();

                _result = _items.Count(item => item == _value) > 0;
            }

            return _result;
        }

        public object[] ConvertBack(object value, Type[] targetTypes, object parameter, CultureInfo culture) {
            throw new NotImplementedException();
        }

        public object ConvertBack(object value, Type targetType, object parameter, CultureInfo culture) {
            throw new NotImplementedException();
        }

        public override object ProvideValue(IServiceProvider serviceProvider) {
            return this;
        }
    }
}
