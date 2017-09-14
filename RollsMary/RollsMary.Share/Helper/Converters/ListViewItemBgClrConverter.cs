using RollsMary.Share.OptionItem;
using System;
using System.Windows.Controls;
using System.Windows.Data;
using System.Windows.Media;

namespace RollsMary.Share.Helper.Converters {

    public class ListViewItemBgClrConverter : IValueConverter {
        private static SolidColorBrush __colorChipTranBDesc = new SolidColorBrush(Color.FromArgb(255, 255, 255, 102));
        private static SolidColorBrush __colorStoreMarkerDesc = new SolidColorBrush(Color.FromArgb(255, 255, 204, 51));
        private static SolidColorBrush __colorPayDesc = new SolidColorBrush(Color.FromArgb(255, 204, 255, 0));

        public object Convert(object value, Type targetType, object parameter, System.Globalization.CultureInfo culture) {
            ListViewItem item = value as ListViewItem;
            string wType = string.Empty;
            if (item != null) {
                object obj = item.DataContext;
                wType = (Utils.GetObjProperty(obj, "wType") ?? string.Empty).ToString();
            }
            if (wType == ENUM_REMOTE_OPERATION_TYPE.CHIP_B.ToString()) {
                return __colorChipTranBDesc;
            }
            else if (wType == ENUM_REMOTE_OPERATION_TYPE.STORE_M.ToString()) {
                return __colorStoreMarkerDesc;
            }
            else if (wType == ENUM_REMOTE_OPERATION_TYPE.COMM.ToString()) {
                return __colorPayDesc;
            }
            else {
                return Brushes.White;
            }
        }

        public object ConvertBack(object value, Type targetType, object parameter, System.Globalization.CultureInfo culture) {
            throw new NotImplementedException();
        }
    }
}