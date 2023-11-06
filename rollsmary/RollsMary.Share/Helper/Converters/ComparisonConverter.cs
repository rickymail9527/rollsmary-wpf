using RollsMary.Share.Global.Constants;
using System;
using System.Globalization;
using System.Linq;
using System.Windows;
using System.Windows.Data;
using System.Windows.Markup;
using System.Windows.Media;

namespace RollsMary.Share.Helper.Converters {
    /// <summary>
    /// 合併 HideTransparentConverter, IsTextNotMatchedConverter, IsStrNullNotMatchedConverter, LargerThanHiddenConverter, LargerThanOrEqualHiddenConverter, MatchedStrToFalseConverter,
    /// IsNullConverter, ParamNotMatchToVisibilityConverter, SmallerThanOrEqualHiddenConverter, ShowNotNullConverter, StringNotEmptyToYNConverter, IsContainedStrToTrueConverter,
    /// ShowContainedStringConverter, IsStrNotEmptyConverter, ParamMatchToVisibilityConverter, SmallerThanHiddenConverter, IsNonZeroValueConverter, IsStrNotNullConverter,
    /// ShowMatchedUnitStrConverter, IsStrMatchedConverter, MatchedStrToTrueConverter, HideMatchedStrConverter, ShowMatchedStrConverter
    /// 
    /// Convert to bool/Visibility/"Y","N"
    /// Conversion results: 
    /// true = Visibility.Visible = "Y"
    /// false = Visibility.Collapse = "N"
    /// </summary>
    public class ComparisonConverter : MarkupExtension, IValueConverter {

        public CompareType CompareType { get; set; }
        public bool IsInverse { get; set; } = false;

        public object Convert(object value, Type targetType, object parameter, CultureInfo culture) {
            bool result = true;
            int _compare = 0;
            decimal _val = 0;

            switch (CompareType) {
                //in case NotContains, please specify IsInverse = true.
                case CompareType.Contains:
                    if (parameter.ToString().Split('|').Count() > 1)
                        result = parameter.ToString().Split('|').Contains(value?.ToString());
                    else
                        result = parameter.ToString().Split(',').Contains(value?.ToString());
                    break;

                //in case NotEquals, please specify IsInverse = true.                
                case CompareType.Equals:
                    result = value?.ToString() == parameter?.ToString();
                    break;

                case CompareType.ColorEquals:
                    SolidColorBrush _color = value as SolidColorBrush;
                    if (_color == null || _color.Color == (Color)parameter || _color.Color.A == ((Color)parameter).A)
                        result = true;
                    else
                        result = false;
                    break;

                //in case NotEqualsIgnoreCase, please specify IsInverse = true.
                case CompareType.EqualsIgnoreCase:
                    result = value?.ToString().ToLower() == parameter?.ToString().ToLower();
                    break;

                case CompareType.NullOrEmpty:
                    result = string.IsNullOrEmpty(value?.ToString());
                    break;

                case CompareType.GT:
                    if (parameter == null || !int.TryParse(parameter.ToString(), out _compare))
                        result = false;
                    try {
                        _val = decimal.Parse((value ?? 0).ToString());
                    }
                    catch { }
                    if (_val > _compare)
                        result = true;
                    else
                        result = false;
                    break;

                case CompareType.GE:
                    if (parameter == null || !int.TryParse(parameter.ToString(), out _compare))
                        result = false;
                    try {
                        _val = decimal.Parse((value ?? 0).ToString());
                    }
                    catch { }
                    if (_val >= _compare)
                        result = true;
                    else
                        result = false;
                    break;

                case CompareType.LT:
                    if (parameter == null || !int.TryParse(parameter.ToString(), out _compare))
                        result = false;
                    try {
                        _val = decimal.Parse((value ?? 0).ToString());
                    }
                    catch { }
                    if (_val < _compare)
                        result = true;
                    else
                        result = false;
                    break;

                case CompareType.LE:
                    if (parameter == null || !int.TryParse(parameter.ToString(), out _compare))
                        result = false;
                    try {
                        _val = decimal.Parse((value ?? 0).ToString());
                    }
                    catch { }
                    if (_val <= _compare)
                        result = true;
                    else
                        result = false;
                    break;

                default:
                    break;
            }

            if (IsInverse)
                result = !result;
            if (targetType == typeof(Visibility))
                return result ? Visibility.Visible : Visibility.Collapsed;
            else if (targetType == typeof(string))
                return result ? "Y" : "N";
            else
                return result;
        }

        public object ConvertBack(object value, Type targetType, object param, CultureInfo culture) {
            if (value is bool && param != null)
                return ((bool)value) ? param : "0";
            return value;
        }

        public override object ProvideValue(IServiceProvider serviceProvider) {
            return this;
        }
    }
}
