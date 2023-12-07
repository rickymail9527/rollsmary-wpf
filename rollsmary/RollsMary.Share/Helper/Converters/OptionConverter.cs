using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Globalization;
using System.Linq;
using System.Windows.Data;
using System.Windows.Media;

namespace RollsMary.Share.Helper.Converters {
    /// <summary>
    /// 合併 StatusIDToStrConverter, StatusToColorConverter, StatusToStrConverter,
    /// </summary>
    public class OptionConverter : IValueConverter {
        public object Convert(object value, Type targetType, object parameter, CultureInfo culture) {
            if (targetType == typeof(Brush)) {
                List<Option> _optionLst = new List<Option>();
                if (parameter is List<Option>)
                    _optionLst = parameter as List<Option>;
                else if (parameter is ReadOnlyCollection<Option>)
                    _optionLst.AddRange(parameter as ReadOnlyCollection<Option>);
                if (_optionLst != null) {
                    if (value != null) {
                        foreach (Option _opt in _optionLst) {
                            if (_opt.Key == value.ToString())
                                return _opt.Color ?? new SolidColorBrush(Colors.Black);
                        }
                    }
                    else if (_optionLst.Where(q => q.Key == null).Any()) {
                        return _optionLst.Where(q => q.Key == null).FirstOrDefault().Color;
                    }
                }
                return _optionLst.Where(w => w.Key == "").Select(s => s.Color).FirstOrDefault() ?? new SolidColorBrush(Colors.Black);
            }
            else {
                List<Option> _optionLst = parameter as List<Option>;
                if (_optionLst != null && value != null) {
                    if (value is long?)
                        return _optionLst.Where(p => p.KeyID == (long?)value).Select(p => p.Title).FirstOrDefault() ?? string.Empty;
                    else
                        return _optionLst.Where(p => p.Key == value.ToString()).Select(p => p.Title).FirstOrDefault() ?? string.Empty;
                }
            }
            return string.Empty;
        }

        public object ConvertBack(object value, Type targetType, object parameter, CultureInfo culture) {
            if (value == null)
                return Binding.DoNothing;
            else if (value is string)
                return value;
            else if (targetType == typeof(long?))
                return ((Option)value).KeyID;
            else
                return ((Option)value).Key;
        }
    }
}
