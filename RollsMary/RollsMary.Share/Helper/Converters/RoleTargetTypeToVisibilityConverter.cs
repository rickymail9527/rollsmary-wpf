using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst;
using System;
using System.Globalization;
using System.Linq;
using System.Windows.Data;

namespace RollsMary.Share.Helper.Converters {
    public class RoleTargetTypeToVisibilityConverter : IValueConverter {
        public object Convert(object value, Type targetType, object parameter, CultureInfo culture) {
            if (value != null && !string.IsNullOrEmpty(value.ToString()) && RoleTargetTypeLst.AllOptions.Where(s => s.Key == value.ToString()).Select(s => s.wDescr).FirstOrDefault() == TeamTargetTypeUnit.TenK.ToString())
                return true;

            return false;
        }

        public object ConvertBack(object value, Type targetType, object parameter, CultureInfo culture) {
            throw new NotImplementedException();
        }

    }

    public class RoleTargetTypeRatioToVisibilityConverter : IValueConverter {
        public object Convert(object value, Type targetType, object parameter, CultureInfo culture) {
            if (value != null && !string.IsNullOrEmpty(value.ToString()) && RoleTargetTypeLst.AllOptions.Where(s => s.Key == value.ToString()).Select(s => s.wDescr).FirstOrDefault() == TeamTargetTypeUnit.Ratio.ToString())
                return true;

            return false;
        }

        public object ConvertBack(object value, Type targetType, object parameter, CultureInfo culture) {
            throw new NotImplementedException();
        }
    }
}
