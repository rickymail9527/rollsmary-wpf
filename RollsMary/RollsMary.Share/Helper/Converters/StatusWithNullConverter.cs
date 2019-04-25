using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.ComponentModel;
using System.Windows.Data;

namespace RollsMary.Share.Helper.Converters {

    public class StatusWithNullConverter : IValueConverter, INotifyPropertyChanged {

        public event PropertyChangedEventHandler PropertyChanged = delegate { };

        public object Convert(object value, Type targetType, object parameter, System.Globalization.CultureInfo culture) {
            string _statusStr = "";
            if (value is Option) _statusStr = ((Option)value).Key;
            else if (value != null) _statusStr = value.ToString();

            if (_statusStr == null || value == null) return "[ignore]";

            List<Option> _statusLst = parameter as List<Option>;
            if (_statusLst != null) {
                foreach (Option _status in _statusLst) {
                    if (_status.Key == _statusStr)
                        return (value is Option) ? _statusStr : (object)_status;
                }
            }
            return (value is string) ? (object)_statusLst[0] : _statusStr;
        }

        public object ConvertBack(object value, Type targetType, object parameter, System.Globalization.CultureInfo culture) {
            if (value == null) return "";
            return (value is string) ? value : ((Option)value).Key;
        }

        private void NotifyPropertyChanged(string propName) {
            PropertyChanged(this, new PropertyChangedEventArgs(propName));
        }
    }
}