using System;
using System.Globalization;
using System.Windows;
using System.Windows.Data;
using System.Windows.Markup;

namespace RollsMary.Share.Helper.Converters {

    /// <summary>
    /// 合併YesNoToVisibilityConverter,BoolToVisibilityConverter,YNToVisibilityConverter,HideEmptyStrConverter,IntToVisibilityConverter,
    /// InverseVisibilityConverter,InverseBoolToVisibilityConverter,InverseVisibilityConverter,InverseBoolToVisibilityConverter
    /// </summary>
    public sealed class ValueToVisibilityConverter : MarkupExtension, IValueConverter {
        public bool IsInverse { get; set; } = false;

        public object Convert(object value, Type targetType, object parameter, CultureInfo culture) {
            bool result = true;
            if (value == null)
                result = false;
            else if (string.IsNullOrEmpty(value.ToString()))
                result = false;
            else if (value is bool) {
                result = (bool)value;
            }
            else if (value is string || value is char) {
                switch (value.ToString().ToUpperInvariant()) {
                    case "Y":
                        result = true;
                        break;

                    case "N":
                    default:
                        result = false;
                        break;
                }
            }

            if (IsInverse)
                result = !result;

            return result ? Visibility.Visible : Visibility.Collapsed;
        }

        public object ConvertBack(object value, Type targetType, object parameter, CultureInfo culture) {
            bool result = false;
            if (value == null)
                return DependencyProperty.UnsetValue;
            result = (Visibility)value == Visibility.Visible;

            if (IsInverse)
                result = !result;
            if (targetType == typeof(string)) {
                return result ? "Y" : "N";
            }
            else if (targetType == typeof(char)) {
                return result ? 'Y' : 'N';
            }
            return result;
        }

        public override object ProvideValue(IServiceProvider serviceProvider) {
            return this;
        }
    }
}