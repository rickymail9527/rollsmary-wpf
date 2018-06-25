using System;
using System.Globalization;
using System.Windows;
using System.Windows.Data;
using System.Windows.Markup;

namespace RollsMary.VIP.Helper {
    public class InstanceActivatorExtension : MarkupExtension, IValueConverter {
        public Type TagetType { get; set; }

        public object Convert(object value, Type targetType, object parameter, CultureInfo culture) {
            var _instance = Activator.CreateInstance(this.TagetType) as FrameworkElement;

            if (_instance != null)
                _instance.DataContext = value;

            return _instance;
        }

        public object ConvertBack(object value, Type targetType, object parameter, CultureInfo culture) {
            throw new NotImplementedException();
        }

        public override object ProvideValue(IServiceProvider serviceProvider) {
            return this;
        }
    }
}
