using System;
using System.Globalization;
using System.Windows.Data;
using System.Windows.Media;

namespace RollsMary.Share.Helper.Converters {

    public class MenuItemStateConverter : IValueConverter {

        /// <summary>
        /// Convert function
        /// </summary>
        /// <param name="value"> The value. </param>
        /// <param name="targetType"> The target type. </param>
        /// <param name="parameter"> The parameter. </param>
        /// <param name="culture"> The culture. </param>
        /// <returns> The <see cref="object"/>. </returns>
        public object Convert(object value, Type targetType, object parameter, CultureInfo culture) {
            var _gray = System.Drawing.Color.Gray;

            if (value == null)
                return new SolidColorBrush { Color = new Color { A = _gray.A, B = _gray.B, G = _gray.G, R = _gray.R } };

            bool _isSelected;
            bool.TryParse(value.ToString(), out _isSelected);
            if (_isSelected) {
                System.Drawing.Color _c = System.Drawing.Color.Black;
                var _brush = new SolidColorBrush {
                    Color = new Color { A = _c.A, B = _c.B, G = _c.G, R = _c.R }
                };
                return _brush;
            }

            return new SolidColorBrush { Color = new Color { A = _gray.A, B = _gray.B, G = _gray.G, R = _gray.R } };
        }

        public object ConvertBack(object value, Type targetType, object parameter, CultureInfo culture) {
            throw new NotImplementedException();
        }
    }
}