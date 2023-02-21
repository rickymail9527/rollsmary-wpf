using System;
using System.Globalization;
using System.Linq;
using System.Windows.Data;

namespace RollsMary.Share.Helper.Converters {
    /// <summary>
    /// 合併DayOfStayConverter，DateChangeConverter
    /// </summary>
    public sealed class HotelChangeCheckInConverter : IMultiValueConverter {
        public object Convert(object[] values, Type targetType, object parameter, CultureInfo culture) {
            string _datechange = string.Empty;
            string _dateofstaychange = string.Empty;
            if (values.Any() == true && values.Length == 5) {
                string type = (string)values[0];
                DateTime CheckInDate = (DateTime)values[1];
                DateTime CheckOutDate = (DateTime)values[2];
                DateTime CheckInDateAfter = (DateTime)values[3];
                DateTime CheckOutDateAfter = (DateTime)values[4];
                if (parameter != null && parameter.ToString().ToUpperInvariant() == "STAY") {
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
                } else {
                    if (type == "完成") {
                        return _datechange = CheckInDate.GetDateTimeFormats('D')[0] + "至" + CheckOutDate.GetDateTimeFormats('D')[0];
                    }
                    if (CheckInDateAfter > CheckInDate) {
                        return _datechange = CheckInDate.GetDateTimeFormats('D')[0] + "至" + CheckInDateAfter.GetDateTimeFormats('D')[0];
                    } else if (CheckInDateAfter < CheckInDate) {
                        return _datechange = CheckInDateAfter.GetDateTimeFormats('D')[0] + "至" + CheckInDate.GetDateTimeFormats('D')[0];
                    } else if (CheckOutDateAfter < CheckOutDate) {
                        return _datechange = CheckOutDateAfter.GetDateTimeFormats('D')[0] + "至" + CheckOutDate.GetDateTimeFormats('D')[0];
                    } else if (CheckOutDateAfter > CheckOutDate) {
                        return _datechange = CheckOutDate.GetDateTimeFormats('D')[0] + "至" + CheckOutDateAfter.GetDateTimeFormats('D')[0];
                    }
                }

            }
            return string.Empty;
        }

        public object[] ConvertBack(object value, Type[] targetTypes, object parameter, CultureInfo culture) {
            throw new NotImplementedException();
        }
    }
}
