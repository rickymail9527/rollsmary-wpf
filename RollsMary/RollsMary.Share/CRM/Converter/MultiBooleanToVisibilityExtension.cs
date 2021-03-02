using System;
using System.Globalization;
using System.Linq;
using System.Windows;
using System.Windows.Data;
using System.Windows.Markup;

namespace RollsMary.Share.CRM.Converter {
    public class MultiBooleanToVisibilityExtension : MarkupExtension, IMultiValueConverter {
        public OperationConditionType Operation { get; set; }

        public VisibleMode VisibleMode { get; set; }

        public object Convert(object[] values, Type targetType, object parameter, CultureInfo culture) {
            bool _result = false;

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

            return _result ? Visibility.Visible : (VisibleMode == VisibleMode.VisibleOrCollapsed ? Visibility.Collapsed : Visibility.Hidden);
        }


        public object[] ConvertBack(object value, Type[] targetTypes, object parameter, CultureInfo culture) {
            throw new NotImplementedException();
        }

        public override object ProvideValue(IServiceProvider serviceProvider) {
            return this;
        }
    }
}
