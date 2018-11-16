using Microsoft.Expression.Interactivity.Core;
using System;
using System.Globalization;
using System.Windows;
using System.Windows.Data;
using System.Windows.Markup;

namespace RollsMary.Share.CRM.Converter {
    public class ValueToVisibilityExtension : MarkupExtension, IValueConverter, IMultiValueConverter {
        public ComparisonConditionType Operator { get; set; }

        public VisibleMode VisibleMode { get; set; }

        public object Convert(object value, Type targetType, object parameter, CultureInfo culture) {
            return this.Convert(new[] { value, parameter }, targetType, parameter, culture);
        }

        public object Convert(object[] values, Type targetType, object parameter, CultureInfo culture) {
            bool _result = false;

            if (values?.Length == 2) {
                if (values[0] == null && values[1] == null)
                    _result = this.Operator == ComparisonConditionType.Equal;
                else {
                    try {
                        var comparison = new ComparisonCondition() {
                            LeftOperand = values[0],
                            Operator = this.Operator,
                            RightOperand = values[1]
                        };

                        _result = comparison.Evaluate();
                    } catch {

                    }
                }
            }


            return _result ? Visibility.Visible : (VisibleMode == VisibleMode.VisibleOrCollapsed ? Visibility.Collapsed : Visibility.Hidden);
        }

        public object ConvertBack(object value, Type targetType, object parameter, CultureInfo culture) {
            throw new NotImplementedException();
        }

        public object[] ConvertBack(object value, Type[] targetTypes, object parameter, CultureInfo culture) {
            throw new NotImplementedException();
        }

        public override object ProvideValue(IServiceProvider serviceProvider) {
            return this;
        }
    }

    public enum VisibleMode {
        VisibleOrCollapsed,
        VisibleOrHidden
    }
}
