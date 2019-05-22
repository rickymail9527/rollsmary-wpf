using RollsMary.Share.Global.Constants;
using System;
using System.Globalization;
using System.Linq;
using System.Windows.Data;
using System.Windows.Markup;
using System.Windows.Media;

namespace RollsMary.Share.Helper.Converters {
    /// <summary>
    /// 合併 BoldTransparentConverter, ZeroToNullConverter, SmallerGreenElseRedConverter, EmptyBlackElseRedConverter, MatchedInGreenElseRedConverter, MatchedInBlueElseRedConverter,
    /// ZeroOneToBoolConverter, MatchedInGreenElseBlackConverter, StringToZeroEmptyConverter, HideMismatchedStrConverter, ZeroToStringEmptyConverter, SmallerRedElseGreenConverter
    /// 
    /// Convert comparison to custom values, return TrueValue/FalseValue/NullEmptyValue depends on the comparison
    /// </summary>
    public class ComparisonToValueConverter : MarkupExtension, IValueConverter {

        public CompareType CompareType { get; set; }
        public bool IsInverse { get; set; } = false;
        public object TrueValue { get; set; }
        public object FalseValue { get; set; }
        public object NullEmptyValue { get; set; }

        public object Convert(object value, Type targetType, object parameter, CultureInfo culture) {
            bool result = true;
            int _compare = 0;
            decimal _val = 0;

            if ((parameter == null || string.IsNullOrEmpty(value?.ToString())) && NullEmptyValue != null)
                return NullEmptyValue;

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

                //in case NotEqualsIgnoreCase, please specify IsInverse = true.
                case CompareType.EqualsIgnoreCase:
                    result = value?.ToString().ToLower() == parameter?.ToString().ToLower();
                    break;

                case CompareType.ColorEquals:
                    SolidColorBrush _color = value as SolidColorBrush;
                    if (_color == null || _color.Color == (Color)parameter || _color.Color.A == ((Color)parameter).A)
                        result = true;
                    else
                        result = false;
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

            return result ? TrueValue : (FalseValue != null ? FalseValue : value);
        }

        public object ConvertBack(object value, Type targetType, object param, CultureInfo culture) {
            return value;
        }

        public override object ProvideValue(IServiceProvider serviceProvider) {
            return this;
        }
    }
}
