using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Globalization;
using System.Linq;
using System.Windows.Data;
using System.Windows.Media;

namespace RollsMary.Share.Helper.Converters {

    public class StatusToColorConverter : IValueConverter {

        public object Convert(object value, Type targetType, object parameter, CultureInfo culture) {
            string _statusStr = "";
            List<Option> _optionLst = new List<Option>();
            if (parameter is List<Option>)
                _optionLst = parameter as List<Option>;
            else if (parameter is ReadOnlyCollection<Option>)
                _optionLst.AddRange(parameter as ReadOnlyCollection<Option>);

            if (_optionLst != null) {
                if (value != null) {
                    _statusStr = value.ToString();
                    foreach (Option _opt in _optionLst) {
                        if (_opt.Key == _statusStr) return _opt.Color ?? new SolidColorBrush(Colors.Black);
                    }
                }
                if (value == null && _optionLst.Where(q => q.Key == null).Any()) {
                    return _optionLst.Where(q => q.Key == null).FirstOrDefault().Color;
                }
            }
            return _optionLst.Where(w => w.Key == "").Select(s => s.Color).FirstOrDefault() ?? new SolidColorBrush(Colors.Black);
        }

        public object ConvertBack(object value, Type targetType, object parameter, CultureInfo culture) {
            return value;
        }
    }
}