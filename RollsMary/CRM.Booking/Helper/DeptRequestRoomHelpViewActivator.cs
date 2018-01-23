using CRM.Booking.View;
using System;
using System.Globalization;
using System.Windows.Data;

namespace CRM.Booking.Helper {
    public sealed class DeptRequestRoomHelpViewActivator : IValueConverter {
        public object Convert(object value, Type targetType, object parameter, CultureInfo culture) {
            return Activator.CreateInstance<DeptRequestRoomHelpView>();
        }

        public object ConvertBack(object value, Type targetType, object parameter, CultureInfo culture) {
            throw new NotImplementedException();
        }
    }
}
