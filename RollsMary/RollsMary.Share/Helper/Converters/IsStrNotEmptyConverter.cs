using System;
using System.ComponentModel;
using System.Globalization;
using System.Windows.Data;

namespace RollsMary.Share.Helper.Converters {

    public class IsStrNotEmptyConverter : IValueConverter, INotifyPropertyChanged {

        public event PropertyChangedEventHandler PropertyChanged = delegate { };

        public object Convert(object value, Type targetType, object parameter, CultureInfo culture) {
            if (value == null) return false;
            if (string.IsNullOrEmpty(value.ToString())) return false;
            else return true;
        }

        public object ConvertBack(object value, Type targetType, object parameter, CultureInfo culture) {
            if (value is bool) return ((bool)value) ? "Y" : "";
            return value;
        }

        private void NotifyPropertyChanged(string propName) {
            PropertyChanged(this, new PropertyChangedEventArgs(propName));
        }
    }
}