using RollsMary.Share.Global;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Globalization;
using System.Windows.Data;
using System.Windows.Media;
using System.Windows.Media.Imaging;

namespace RollsMary.Share.Helper.Converters {
    /// <summary>
    /// 用於Schedule日程或Calendar
    /// </summary>
    public class ScheduleConverter : IValueConverter {

        public object Convert(object value, Type targetType, object parameter, CultureInfo culture) {
            if (value == null) return "";
            string _param = (parameter ?? "").ToString();
            if (_param == "MD_APPOINTMENT_STATUS_TO_IMAGE") {
                if (!(value is string) || targetType != typeof(ImageSource)) {
                    return null;
                }
                string _status = (value ?? "").ToString();
                BitmapImage image = null;
                Dictionary<string, BitmapImage> _imagesTable = SysInfo.MDAgentTripListStatusIconList;
                if (_imagesTable.TryGetValue(_status, out image))
                    return image;
            } else if (_param == "MD_APPOINT_COLOR") {
                //Status: L = Low = clock,  H = Hight = waring,  N = None = Person
                string _status = (value ?? "").ToString();
                if (_status == "L") {
                    return "#F5A623";  //橙色
                } else if (_status == "H") {
                    return "#D0021B";  //紅色
                } else if (_status == "N") {
                    return "#E5E5E5";  //灰色
                } else {
                    return "#F4A522"; ;
                }
            } else if (_param == "DAYOFWEEK") {
                if (value == null) {
                    return string.Empty;
                }
                if (parameter.ToString() == "DAYOFWEEK" && value is DayOfWeek) {
                    DayOfWeek _day = (DayOfWeek)value;
                    switch (_day) {
                        case DayOfWeek.Monday:
                            return Lang.txtCalender_Monday;
                        case DayOfWeek.Tuesday:
                            return Lang.txtCalender_Tuesday;
                        case DayOfWeek.Wednesday:
                            return Lang.txtCalender_Wednesday;
                        case DayOfWeek.Thursday:
                            return Lang.txtCalender_Thursday;
                        case DayOfWeek.Friday:
                            return Lang.txtCalender_Friday;
                        case DayOfWeek.Saturday:
                            return Lang.txtCalender_Saturday;
                        case DayOfWeek.Sunday:
                            return Lang.txtCalender_Sunday;
                        default:
                            break;
                    }
                }


            }
            return "";
        }

        public object ConvertBack(object value, Type targetType, object parameter, CultureInfo culture) {
            return value;
        }
    }
}