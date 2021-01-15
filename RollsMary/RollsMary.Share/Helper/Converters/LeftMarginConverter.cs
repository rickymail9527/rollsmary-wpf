using System.Windows;
using System.Windows.Data;

namespace RollsMary.Share.Helper.Converters {

    public class LeftMarginConverter : IValueConverter {

        public object Convert(object value, System.Type targetType, object parameter, System.Globalization.CultureInfo culture) {
            double _width = 1;
            double _size = 1;
            try {
                _width = System.Convert.ToDouble(value);
                if (parameter != null) {
                    double.TryParse(parameter.ToString(), out _size);
                }
            }
            catch { }
            _width = _width * _size;
            return new Thickness(_width, 0, 0, 0);
        }

        public object ConvertBack(object value, System.Type targetType, object parameter, System.Globalization.CultureInfo culture) {
            return null;
        }
    }
}