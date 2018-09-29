using RollsMary.Share.OptionItem;
using System;
using System.ComponentModel;
using System.Globalization;
using System.Windows;
using System.Windows.Data;

namespace RollsMary.Share.Helper {

    public class ValueToLabel : IValueConverter {

        public object Convert(object value, Type targetType, object parameter, CultureInfo culture) {
            if (value == null) return "";
            try {
                return value.ToString() + " : ";
            }
            catch { return ""; }
        }

        public object ConvertBack(object value, Type targetType, object parameter, CultureInfo culture) {
            return value;
        }

        public class ShowMatchedStrConverter : IValueConverter {

            public object Convert(object value, Type targetType, object parameter, CultureInfo culture) {
                if (value == null || parameter == null) return Visibility.Collapsed;
                if (parameter.ToString().Contains(value.ToString())) return Visibility.Visible;
                else return Visibility.Collapsed;
            }

            public object ConvertBack(object value, Type targetType, object parameter, CultureInfo culture) {
                if (value is bool && parameter != null) return ((bool)value) ? parameter : "";
                return value;
            }
        }

        public class StatusToStr : IValueConverter, INotifyPropertyChanged {

            public event PropertyChangedEventHandler PropertyChanged = delegate { };

            public object Convert(object value, Type targetType, object parameter, CultureInfo culture) {
                string _statusStr = "";
                StatusLst _statusLst = parameter as StatusLst;
                if (_statusLst != null && value != null) {
                    _statusStr = value.ToString();
                    foreach (GeneralStatus _status in _statusLst) {
                        if (_status.Key == _statusStr) return _status.Title;
                    }
                }
                return "";
            }

            public object ConvertBack(object value, Type targetType, object parameter, CultureInfo culture) {
                return (value is string) ? value : ((GeneralStatus)value).Key;
            }

            private void NotifyPropertyChanged(string propName) {
                PropertyChanged(this, new PropertyChangedEventArgs(propName));
            }
        }

    }
    

    
}
