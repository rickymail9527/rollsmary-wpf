using System;
using System.Globalization;
using System.Windows.Data;
using System.Windows.Markup;

namespace RollsMary.Share.Helper.Converters {
    /// <summary>
    /// TrueFalseFullNameConverter,InverseCharYOrNToBoolConverter,InverseBoolConverter,CharYOrNToBoolConverter
    /// </summary>
    public class BoolYNConverter : MarkupExtension, IValueConverter {
        public bool IsInverse { get; set; }

        public object Convert(object value, Type targetType, object parameter, CultureInfo culture) {
            return ConversionCore(value, targetType);
        }

        public object ConvertBack(object value, Type targetType, object parameter, CultureInfo culture) {
            return ConversionCore(value, targetType);
        }

        private object ConversionCore(object value, Type targetType) {
            bool result = false;
            if (value == null)
                return false;
            if (value is bool) {
                result = (bool)value;
            } else if (value is string || value is char) {
                result = value.ToString() == "Y";
            }
            if (IsInverse)
                result = !result;
            if (targetType == typeof(string)) {
                return result ? "Y" : "N";
            } else if (targetType == typeof(char) || targetType == typeof(char?)) {
                return result ? 'Y' : 'N';
            }
            return result;
        }

        public override object ProvideValue(IServiceProvider serviceProvider) {
            return this;
        }
    }
}
