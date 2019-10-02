using RollsMary.Share.Global.Constants;
using System;
using System.Globalization;
using System.Windows.Data;
using System.Windows.Markup;

namespace RollsMary.Share.Helper.Converters {
    /// <summary>
    /// 合併 MultiplyValueConverter, DateTimeOperationConverter, ValueToDivisorConverter, NumberAdjustmentConverter
    /// 
    /// Convert to calculation result of value and parameter
    /// </summary>
    public class CalculationConverter : MarkupExtension, IValueConverter {
        public OperatorType OperatorType { get; set; }
        public object Convert(object value, Type targetType, object parameter, System.Globalization.CultureInfo culture) {
            double result = 0;

            int offset = 0;
            int.TryParse(parameter?.ToString(), out offset);


            double _operand = 0;
            if (parameter == null || !double.TryParse(parameter.ToString(), out _operand))
                return 0;

            double _val = 0;
            if (value == null || !double.TryParse(value.ToString(), out _val))
                return 0;

            switch (OperatorType) {
                case OperatorType.Add:
                    result = _val + _operand;
                    break;

                case OperatorType.Minus:
                    result = _val - _operand;
                    break;

                case OperatorType.Multiply:
                    result = _val * _operand;
                    break;

                case OperatorType.DividedByValue:
                    result = _operand / _val;
                    break;

                case OperatorType.DividedByParam:
                    result = _val / _operand;
                    break;

                case OperatorType.AddDays:
                    return ((DateTime)value).AddDays(offset);

                default:
                    result = (double)value;
                    break;
            }

            return result;
        }

        public object ConvertBack(object value, Type targetType, object parameter, CultureInfo culture) {
            return value;
        }

        public override object ProvideValue(IServiceProvider serviceProvider) {
            return this;
        }
    }
}
