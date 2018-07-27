using System;
using System.Globalization;
using System.Windows;
using System.Windows.Data;
using System.Windows.Markup;

namespace RollsMary.Share.CRM.Converter {
    public class ElementActivatorExtension : MarkupExtension, IValueConverter, IMultiValueConverter {
        public Type TagetType { get; set; }

        public bool WithParameter { get; set; } = true;

        public object Convert(object[] values, Type targetType, object parameter, CultureInfo culture) {
            return Activator.CreateInstance(this.TagetType, WithParameter ? values : null) as FrameworkElement;
        }

        public object Convert(object value, Type targetType, object parameter, CultureInfo culture) {
            return this.Convert(new[] { value }, targetType, parameter, culture);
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

