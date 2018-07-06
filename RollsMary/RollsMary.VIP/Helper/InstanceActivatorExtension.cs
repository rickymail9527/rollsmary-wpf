using System;
using System.Globalization;
using System.Windows;
using System.Windows.Data;
using System.Windows.Markup;

namespace RollsMary.VIP.Helper {
    public class InstanceActivatorExtension : MarkupExtension, IMultiValueConverter, IValueConverter {
        public Type TagetType { get; set; }

        public object Convert(object[] values, Type targetType, object parameter, CultureInfo culture) {
            return Activator.CreateInstance(this.TagetType, values) as FrameworkElement;
        }

        public object Convert(object value, Type targetType, object parameter, CultureInfo culture) {
            return Activator.CreateInstance(this.TagetType, value) as FrameworkElement;
        }

        public object[] ConvertBack(object value, Type[] targetTypes, object parameter, CultureInfo culture) {
            throw new NotImplementedException();
        }

        public object ConvertBack(object value, Type targetType, object parameter, CultureInfo culture) {
            throw new NotImplementedException();
        }

        public override object ProvideValue(IServiceProvider serviceProvider) {
            return this;
        }
    }
}
