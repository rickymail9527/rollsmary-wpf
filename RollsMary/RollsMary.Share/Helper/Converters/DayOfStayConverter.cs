using System;
using System.Globalization;
using System.Linq;
using System.Windows.Data;

namespace RollsMary.Share.Helper.Converters {
    public sealed class DayOfStayConverter : IMultiValueConverter {
        public object Convert(object[] values, Type targetType, object parameter, CultureInfo culture) {
            string _dateofstaychange = string.Empty;
            if (values.Any() == true && values.Length == 5) {
                string type = (string)values[0];
                DateTime CheckInDate = (DateTime)values[1];
                DateTime CheckOutDate = (DateTime)values[2];
                DateTime CheckInDateAfter = (DateTime)values[3];
                DateTime CheckOutDateAfter = (DateTime)values[4];
                if (type == "完成") {
                    return _dateofstaychange = ((int)Math.Ceiling((CheckOutDate - CheckInDate).TotalDays)).ToString();
                } else if (type == "退款") {
                    return _dateofstaychange = ((int)Math.Ceiling((CheckOutDateAfter - CheckOutDate).TotalDays)).ToString();
                }
                if (CheckInDateAfter > CheckInDate) {//延遲入住負數
                    return _dateofstaychange = ((int)Math.Ceiling((CheckInDate - CheckInDateAfter).TotalDays)).ToString();
                } else if (CheckInDateAfter < CheckInDate) {//提早入住
                    return _dateofstaychange = ((int)Math.Ceiling((CheckInDate - CheckInDateAfter).TotalDays)).ToString();
                } else if (CheckOutDateAfter < CheckOutDate) {//早退負數
                    return _dateofstaychange = ((int)Math.Ceiling((CheckOutDateAfter - CheckOutDate).TotalDays)).ToString();
                } else if (CheckOutDateAfter > CheckOutDate) {//續費
                    return _dateofstaychange = ((int)Math.Ceiling((CheckOutDateAfter - CheckOutDate).TotalDays)).ToString();
                }
            }
            return string.Empty;
        }

        public object[] ConvertBack(object value, Type[] targetTypes, object parameter, CultureInfo culture) {
            throw new NotImplementedException();
        }
    }
}
