using System;
using System.Globalization;
using System.Reflection;
using System.Windows.Data;
using System.Windows.Markup;

namespace RollsMary.Share.CRM.Converter {
    public class DigitalValidatorExtension : MarkupExtension, IValueConverter {
        public object Convert(object value, Type targetType, object parameter, CultureInfo culture) {
            return value != null ? value : "0";
        }

        public object ConvertBack(object value, Type targetType, object parameter, CultureInfo culture) {
            while (targetType.GenericTypeArguments?.Length > 0)
                targetType = targetType.GenericTypeArguments[0];

            var TryParse = targetType.GetMethod("TryParse", BindingFlags.Instance | BindingFlags.Public | BindingFlags.Static, null, new Type[] { typeof(string), targetType.MakeByRefType() }, null);
            var values = new object[] { value, null };
            var result = TryParse?.Invoke(null, values) ?? false;
            return (bool)result ? values[1] : "0";
        }

        public override object ProvideValue(IServiceProvider serviceProvider) {
            return this;
        }
    }
}
