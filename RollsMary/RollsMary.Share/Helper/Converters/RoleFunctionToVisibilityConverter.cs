using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Windows;
using System.Windows.Data;

namespace RollsMary.Share.Helper.Converters {

    public sealed class RoleFunctionToVisibilityConverter : IValueConverter {

        public object Convert(object value, Type targetType, object parameter, System.Globalization.CultureInfo culture) {
            if (value is List<RoleFunctionModel>) {
                List<RoleFunctionModel> _roleList = value as List<RoleFunctionModel>;

                if (parameter == null)
                    return Visibility.Collapsed;

                string[] _typeArr = parameter.ToString().Split('|');

                if (_typeArr.Count() == 0)
                    return Visibility.Collapsed;

                //Default ActionType Checking, ie. Any ActionType except "MENU"
                if(_typeArr.Count() == 1) {
                    if (_roleList.Where(q => q.wFunctionCd == parameter.ToString() && q.wActionType != "MENU").Any())
                        return Visibility.Visible;
                    else
                        return Visibility.Collapsed;
                }

                //Custom ActionType Checking
                if (_roleList.Where(q => q.wFunctionCd == _typeArr[0] && _typeArr.Contains(q.wActionType)).Any())
                    return Visibility.Visible;
                else
                    return Visibility.Collapsed;
            }
            else
                return Visibility.Collapsed;
        }

        public object ConvertBack(object value, Type targetType, object parameter, System.Globalization.CultureInfo culture) {
            return value;
        }
    }
}