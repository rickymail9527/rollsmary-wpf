using System;
using System.Globalization;
using System.Linq;
using System.Windows.Data;
using System.Windows.Markup;

namespace RollsMary.Share.CRM.Converter {
    public class MultiBooleanOperatorExtension : MarkupExtension, IMultiValueConverter {
        public OperationConditionType Operation { get; set; }

        public object Convert(object[] values, Type targetType, object parameter, CultureInfo culture) {
            var _result = false;

            if (values?.Length > 0 && values.All(item => item is bool)) {
                switch (Operation) {
                    case OperationConditionType.And:
                        _result = values.All(item => (bool)item);
                        break;
                    case OperationConditionType.Or:
                        _result = values.Any(item => (bool)item);
                        break;
                    default:
                        break;
                }
            }

            return _result;
        }

        public object[] ConvertBack(object value, Type[] targetTypes, object parameter, CultureInfo culture) {
            throw new NotImplementedException();
        }

        public override object ProvideValue(IServiceProvider serviceProvider) {
            return this;
        }
    }

    public enum OperationConditionType {
        And,
        Or
    }
}
