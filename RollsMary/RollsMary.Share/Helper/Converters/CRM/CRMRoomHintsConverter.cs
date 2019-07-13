using RollsMary.Share.Global.OptionLst;
using System;
using System.Globalization;
using System.Linq;
using System.Windows.Data;

namespace RollsMary.Share.Helper.Converters {
    public sealed class CRMRoomHintsConverter : IValueConverter {
        public object Convert(object value, Type targetType, object parameter, CultureInfo culture) {
            string _hintsTitle = string.Empty;


            if (value != null && CRMRoomHintsLst.OptionsAll != null && CRMRoomHintsLst.OptionsAll.Count() > 0) {

                if (value.ToString() == "Y" || (value.ToString() == "True" && parameter.ToString() == "IsExtension"))
                    if (CRMRoomHintsLst.OptionsAll.SingleOrDefault(x => x.Key == parameter.ToString()) != null)
                        _hintsTitle = CRMRoomHintsLst.OptionsAll.SingleOrDefault(x => x.Key == parameter.ToString()).Title + ",";
            }
            return _hintsTitle;
        }

        public object ConvertBack(object value, Type targetType, object parameter, CultureInfo culture) {
            return null;
        }
    }
}
