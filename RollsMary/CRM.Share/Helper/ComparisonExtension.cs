using System;
using System.Globalization;
using System.Windows.Data;
using System.Windows.Markup;

namespace Microsoft.Expression.Interactivity.Core {
    public class ComparisonExtension : MarkupExtension, IValueConverter {
        public ComparisonConditionType Operator { get; set; }

        public object Value { get; set; }

        public object Convert(object value, Type targetType, object parameter, CultureInfo culture) {
            var comparison = new ComparisonCondition() {
                LeftOperand = value,
                Operator = this.Operator,
                RightOperand = this.Value
            };
            return comparison.Evaluate();
        }

        public object ConvertBack(object value, Type targetType, object parameter, CultureInfo culture) {
            throw new NotImplementedException();
        }

        public override object ProvideValue(IServiceProvider serviceProvider) {
            return this;
        }
    }
}
