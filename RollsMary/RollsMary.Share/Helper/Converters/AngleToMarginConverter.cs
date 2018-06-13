using System;
using System.Windows.Data;

namespace RollsMary.Share.Helper.Converters {

    public sealed class AngleToMarginConverter : IValueConverter {

        public object Convert(object value, Type targetType, object parameter, System.Globalization.CultureInfo culture) {
            System.Windows.Thickness _rtn = new System.Windows.Thickness(0, 0, 0, 0);
            double _angle = 0;
            double _length = 0;

            if (double.TryParse((value ?? "").ToString(), out _angle) && double.TryParse((parameter ?? "").ToString(), out _length)) {
                //double _angleY = _angle - 90;

                //if (_angleY > 360)
                //    _angleY -= 360;
                //else if (_angleY < -360)
                //    _angleY += 360;


                if (_length > 0 && _angle >= -360 && _angle <= 360) {
                    _rtn = new System.Windows.Thickness(
                        (int)(Math.Cos(_angle * (Math.PI / 180.0)) * _length),
                        (int)(Math.Sin(_angle * (Math.PI / 180.0)) * _length) * -1,
                        0,
                        0);
                }
            }

            return _rtn;
        }

        public object ConvertBack(object value, Type targetType, object parameter, System.Globalization.CultureInfo culture) {
            return value;
        }
    }
}