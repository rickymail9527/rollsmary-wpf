using System;
using System.Globalization;
using System.Windows.Data;

namespace RollsMary.Share.Helper.Converters {
    public sealed class CRMHotelRoomRidConverter : IValueConverter {
        public object Convert(object value, Type targetType, object parameter, CultureInfo culture) {
            if (value == null) return null;

            if ((long)value > 0) {
                return value;
            } else {
                return null;
            }
        }

        public object ConvertBack(object value, Type targetType, object parameter, CultureInfo culture) {
            if (value == null) return -1;

            if ((long)value > 0) {
                return value;
            } else {
                return -1;
            }
        }
    }
}
