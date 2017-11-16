//using System;
//using System.Windows.Data;

//namespace RollsMary.Share.Helper.Converters {

//    public class RadioButtonCheckedConverter : IValueConverter {

//        public object Convert(object value, Type targetType, object parameter,
//            System.Globalization.CultureInfo culture) {
//            if (value == null || parameter == null) return false;
//            if (parameter.ToString().Contains(value.ToString())) return true;
//            else return false;
//        }

//        public object ConvertBack(object value, Type targetType, object parameter,
//            System.Globalization.CultureInfo culture) {
//            return value;
//        }
//    }
//}