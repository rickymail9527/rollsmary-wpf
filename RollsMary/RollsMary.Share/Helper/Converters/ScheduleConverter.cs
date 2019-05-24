using RollsMary.Share.Global;
using RollsMary.Share.Resources;
using System;
using System.Globalization;
using System.Text.RegularExpressions;
using System.Windows;
using System.Windows.Data;
using System.Windows.Media;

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

                switch (_status) {
                    case "N":
                        return @"/RollsMary.Share;Component/Resources/images/Marketing/icon_md_person.png";
                    case "L":
                        return @"/RollsMary.Share;Component/Resources/images/Marketing/icon_md_clock.png";
                    case "H":
                        return @"/RollsMary.Share;Component/Resources/images/Marketing/icon_md_waring.png";
                    default:
                        break;
                }


                //BitmapImage image = null;
                //Dictionary<string, BitmapImage> _imagesTable = SysInfo.MDAgentTripListStatusIconList;
                //if (_imagesTable.TryGetValue(_status, out image))
                //    return image;
            } else if (_param == "MD_APPOINT_COLOR") {
                //Status: L = Low = clock,  H = Hight = waring,  N = None = Person
                string _status = (value ?? "").ToString();
                if (_status == "L") {
                    return "#F5A623";  //橙色
                } else if (_status == "H") {
                    return "#D0001A";  //紅色
                } else if (_status == "N") {
                    return "#E5E5E5";  //灰色
                } else {
                    return "#F4A522"; ;
                }
            } else if (_param == "DAYOFWEEK") {
                if (value == null) {
                    return string.Empty;
                }
                if (value is DayOfWeek) {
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
            } else if (_param == "MMdd") {
                if (value == null) {
                    return "";
                }
                if (value is DateTime) {
                    return ((DateTime)value).ToString(string.Format("MM {0} dd {1}", Lang.month, Lang.wDay));
                }
            } else if (_param == "TITLE1_TITLE") {
                if (value == null) {
                    return "";
                }
                string _type = (value ?? "").ToString();
                if (_type.Contains("ROOMIN")) {
                    return Lang.Hotel + Lang.txtRoomCheckIn;
                } else if (_type.Contains("ROOMOUT")) {
                    return Lang.Hotel + Lang.Action_CheckOut;
                } else if (_type.Contains("PP")) {
                    return Lang.SMS_CRM_PRIVATEPLANEBOOKING;
                } else if (_type.Contains("CHKINSVC")) {
                    return Lang.wFlightBoarding;
                } else if (_type.Contains("PICKUPSERVICE")) {
                    return Lang.txtMD_PickupService;
                } else if (_type.Contains("AIRTICKET")) {
                    return Lang.txtAirTicketBooking;
                } else if (_type.Contains("SHOWTICKET")) {
                    return Lang.txt_ShowTicketBooking;
                } else if (_type.Contains("FERRY")) {
                    return Lang.wBookingFerry;
                } else if (_type.Contains("HELI")) {
                    return Lang.wHelicopter + Lang.global_btnBook;
                } else if (_type.Contains("RESTAURANT")) {
                    return Lang.wBookingRestaurant;
                } else if (_type.Contains("LEADINGSERVICE")) {
                    return Lang.SMS_CRM_LEADINGBOOKING;
                } else if (_type.Contains("TOUR")) {
                    return Lang.wIsTourGuide;
                } else if (_type.Contains("ETRAINOP")) {
                    return Lang.wVehicle + Lang.global_btnBook;
                } else if (_type.Contains("CUSTWINLOSSTRAN")) {
                    return Lang.txtPlayRecord;


                }
            } else if (_param == "MD_APPOINTMENT_STATUS_TO_TOOLTIP") {
                string _status = (value ?? "").ToString();
                if (string.IsNullOrEmpty(_status)) {
                    return null;
                }
                switch (_status) {
                    case "H":
                        return Lang.txtNeedContactBeforehand;
                    default:
                        break;
                }

            } else if (_param == "LOCATION_VISIMAGE") {
                if (string.IsNullOrEmpty((value ?? "").ToString())) {
                    return Visibility.Collapsed;
                }
                string[] _strs = Regex.Split(value.ToString(), "_");
                string _type = _strs[0];
                if ((_type.Contains("CHKINSVC") || _type.Contains("SHOWTICKET") || _type.Contains("FERRY") || _type.Contains("HELI"))) {
                    return Visibility.Collapsed;
                }
                return Visibility.Visible;
            } else if (_param == "INTERVALSTART_FG") {
                if (value is DateTime) {
                    DateTime _dt = (DateTime)value;
                    if (_dt.Day == 1) {
                        return _dt.ToString("MM/dd");
                    }
                    return _dt.ToString("dd");
                }

            } else if (_param == "INTERVALSTART_FGCO") {
                if (value is DateTime) {
                    DateTime _dt = (DateTime)value;
                    DateTime _currDt = new DateTime();
                    if (SysInfo.UcMDMthSchdleCurrMth != null) {
                        _currDt = SysInfo.UcMDMthSchdleCurrMth.Value;
                    }
                    if (_dt.Month == _currDt.Month) {
                        return "#000000";
                    }
                    return "#A7A3A8";
                }
            } else if (_param.Contains("_CONTENT")) {
                if (string.IsNullOrEmpty((value ?? "").ToString())) {
                    return "";
                }
                string[] _strs = Regex.Split(value.ToString(), "_");
                string _type = _strs[0];
                if ((_type == "RESTAURANT" && _param == "TITLE2_CONTENT")) {
                    _strs[1] = string.IsNullOrEmpty(_strs[1]) ? "" : (_strs[1] + " " + Lang.txtPerson);
                } else if (_type == "ETRAINOP" && _param == "TITLE3_CONTENT") {
                    _strs[1] = string.IsNullOrEmpty(_strs[1]) ? "" : ("(" + _strs[1] + " " + Lang.txtPerson + ")");

                }

                return _strs[1] ?? "";
            } else if (_param.Contains("_IMAGE")) {
                if (string.IsNullOrEmpty((value ?? "").ToString())) {
                    return "";
                }
                string[] _strs = Regex.Split(value.ToString(), "_");
                string _type = _strs[0];
                if (_type.Contains("ROOMIN") || _type.Contains("ROOMOUT")) {
                    switch (_param) {
                        case "TITLE1_IMAGE":
                            return null;
                        case "TITLE2_IMAGE":
                            //門牌icon
                            // return @"&#xf236;";  //return @"/RollsMary.Share;Component/Resources/images/Marketing/fa_hotel.png";
                            return "\uf236";  //return @"/RollsMary.Share;Component/Resources/images/Marketing/fa_hotel.png";

                        case "TITLE3_IMAGE":
                            //人頭icon
                            //  return @"&#xf1ae;"; // return @"/RollsMary.Share;Component/Resources/images/Marketing/fa_child.png";
                            return "\uf1ae"; // return @"/RollsMary.Share;Component/Resources/images/Marketing/fa_child.png";

                        default:
                            break;
                    }
                } else if (_type.Contains("PP") || _type.Contains("AIRTICKET")) { // 私人飛機  //機票預訂
                    switch (_param) {
                        case "TITLE1_IMAGE":

                            return null;
                        case "TITLE2_IMAGE":
                            //箭頭icon
                            // return @"&#xf061;";//  return @"/RollsMary.Share;Component/Resources/images/Marketing/fa_arrow_right.png";
                            return "\uf061";//  return @"/RollsMary.Share;Component/Resources/images/Marketing/fa_arrow_right.png";
                        case "TITLE3_IMAGE":
                            //人頭icon
                            // return @"&#xf1ae;";// return @"/RollsMary.Share;Component/Resources/images/Marketing/fa_child.png";
                            return "\uf1ae";// return @"/RollsMary.Share;Component/Resources/images/Marketing/fa_child.png";
                        default:
                            break;
                    }


                } else if (_type.Contains("CHKINSVC")) { //（流動登機）
                    switch (_param) {
                        case "TITLE1_IMAGE":
                            //人頭icon
                            // return @"&#xf1ae;";// return @"/RollsMary.Share;Component/Resources/images/Marketing/fa_child.png";
                            return "\uf1ae";// return @"/RollsMary.Share;Component/Resources/images/Marketing/fa_child.png";
                        default:
                            break;
                    }

                } else if (_type.Contains("PICKUPSERVICE")) {
                    switch (_param) {
                        case "TITLE1_IMAGE":
                            return null;
                        case "TITLE2_IMAGE":
                            //地點icon
                            //return @"&#xf041;";//  return @"/RollsMary.Share;Component/Resources/images/Marketing/fa_map_marker.png";
                            return "\uf041";//  return @"/RollsMary.Share;Component/Resources/images/Marketing/fa_map_marker.png";
                        case "TITLE3_IMAGE":
                            //人頭icon
                            return "\uf1ae";//   return @"/RollsMary.Share;Component/Resources/images/Marketing/fa_child.png";
                        default:
                            break;
                    }
                } else if (_type.Contains("SHOWTICKET")) {//門票預訂
                    switch (_param) {
                        case "TITLE1_IMAGE":
                            //門票icon
                            return "\uf145";// return @"/RollsMary.Share;Component/Resources/images/Marketing/fa-ticket.png";
                        default:
                            break;
                    }
                } else if (_type.Contains("FERRY") || _type.Contains("HELI")) { //船票//直昇機預訂
                    switch (_param) {
                        case "TITLE1_IMAGE":
                            //地點icon 
                            return "\uf041";// return @"/RollsMary.Share;Component/Resources/images/Marketing/fa_map_marker.png";
                        default:
                            break;
                    }

                } else if (_type.Contains("RESTAURANT") || _type.Contains("LEADINGSERVICE") || _type.Contains("TOUR") || _type.Contains("ETRAINOP")) {//餐廳;警察開路;導遊服務 
                    switch (_param) {
                        case "TITLE1_IMAGE":
                            //地點icon
                            return "\uf041"; //return @"/RollsMary.Share;Component/Resources/images/Marketing/fa_map_marker.png";
                        case "TITLE2_IMAGE":
                            //人頭icon
                            return "\uf1ae";//  return @"/RollsMary.Share;Component/Resources/images/Marketing/fa_child.png";
                        default:
                            break;
                    }
                } else if (_type.Contains("CUSTWINLOSSTRAN")) {
                    switch (_param) {
                        case "TITLE1_IMAGE":
                            //地點icon
                            return "\uf041";
                        case "TITLE2_IMAGE":
                            //人頭icon
                            return "\uf1ae";

                    }
                }
            } else if (_param.Contains("_VISLINE")) {

                if (string.IsNullOrEmpty((value ?? "").ToString())) {
                    return Visibility.Collapsed;
                }
                string[] _strs = Regex.Split(value.ToString(), "_");
                string _type = _strs[0];
                if (((_type.Contains("AIRTICKET") || _type.Contains("PP")) && _param == "TITLE2_VISLINE") || (_type.Contains("ETRAINOP") && _param == "TITLE3_VISLINE")) {
                    return Visibility.Collapsed;
                }
                return Visibility.Visible;
            }


            return "";
        }

        public object ConvertBack(object value, Type targetType, object parameter, CultureInfo culture) {
            return value;
        }
    }
}