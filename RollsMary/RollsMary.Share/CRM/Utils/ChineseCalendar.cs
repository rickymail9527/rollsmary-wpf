using System;
using System.Collections.Generic;
using System.Globalization;

namespace RollsMary.Share.CRM.Utils {
    public static class ChineseCalendar {
        private static ChineseLunisolarCalendar __chineseCalendar = new ChineseLunisolarCalendar();
        //农历月
        private static string[] months = { "正", "二", "三", "四", "五", "六", "七", "八", "九", "十", "十一", "十二" };
        // 农历日
        private static string[] days1 = { "初", "十", "廿", "三" };
        // 农历日
        private static string[] days = { "一", "二", "三", "四", "五", "六", "七", "八", "九", "十" };

        // 返回农历月
        public static string GetLunarMonth(int month) {
            return month >= 1 && month <= 12 ? months[month - 1] : string.Empty;
        }

        //返回农历日
        public static string GetLunarDay(int day) {
            if (day >= 1 && day < 31) {
                if (day != 20 && day != 30) {
                    return string.Concat(days1[(day - 1) / 10], days[(day - 1) % 10]);
                } else {
                    return string.Concat(days[(day - 1) / 10], days1[1]);
                }
            } else {
                return string.Empty;
            }
        }

        /// <summary>
        /// 公历转农历
        /// </summary>
        /// <param name="datetime">公历日期，范围：1901-02-19 至 2101-01-28(包括这两个日期)</param>
        /// <returns>农历日</returns>
        public static string GetLunarDay(DateTime datetime) {
            if (datetime >= __chineseCalendar.MinSupportedDateTime && datetime <= __chineseCalendar.MaxSupportedDateTime) {
                int _year = __chineseCalendar.GetYear(datetime);
                int _month = __chineseCalendar.GetMonth(datetime);
                int _day = __chineseCalendar.GetDayOfMonth(datetime);
                //获取闰月， 0 则表示没有闰月
                int _leapMonth = __chineseCalendar.GetLeapMonth(_year);

                bool _isleap = false;

                // 闰月，多一个月，大于等于闰月，应该要减一个月
                if (_leapMonth > 0) {
                    if (_leapMonth == _month) {
                        //闰月
                        _isleap = true;
                        _month--;
                    } else if (_month > _leapMonth) {
                        _month--;
                    }
                }

                if (_day == 1)
                    return string.Concat(_isleap ? "(閏)" : string.Empty, GetLunarMonth(_month), "月");
                else
                    return GetLunarDay(_day);
            } else {
                return string.Empty;
            }
        }

        /// <summary>
        /// 公历转农历
        /// </summary>
        /// <param name="datetime">公历日期，范围：1901-02-19 至 2101-01-28(包括这两个日期)</param>
        /// <param name="year">农历年</param>
        /// <param name="month">农历月</param>
        /// <param name="day">农历日</param>
        /// <param name="isleap">是否闰月</param>
        /// <returns></returns>
        public static bool GetLunarDay(DateTime datetime, out int year, out int month, out int day, out bool isleap) {
            year = 0;
            month = 0;
            day = 0;
            isleap = false;

            if (datetime >= __chineseCalendar.MinSupportedDateTime && datetime <= __chineseCalendar.MaxSupportedDateTime) {
                year = __chineseCalendar.GetYear(datetime);
                month = __chineseCalendar.GetMonth(datetime);
                day = __chineseCalendar.GetDayOfMonth(datetime);
                //获取闰月， 0 则表示没有闰月
                int _leapMonth = __chineseCalendar.GetLeapMonth(year);

                // 闰月，多一个月，大于等于闰月，应该要减一个月
                if (_leapMonth > 0) {
                    if (_leapMonth == month) {
                        //闰月
                        isleap = true;
                        month--;
                    } else if (month > _leapMonth) {
                        month--;
                    }
                }

                return true;
            }

            return false;
        }

        /// <summary>
        /// 公历转农历
        /// </summary>
        /// <param name="datetime">公历日期，范围：1901-02-19 至 2101-01-28(包括这两个日期)</param>
        /// <returns>农历年月日</returns>
        public static string GetLunarYearMonthDay(DateTime datetime) {
            datetime = datetime.Date;
            if (datetime >= __chineseCalendar.MinSupportedDateTime && datetime <= __chineseCalendar.MaxSupportedDateTime) {
                int _year = __chineseCalendar.GetYear(datetime);
                int _month = __chineseCalendar.GetMonth(datetime);
                int _day = __chineseCalendar.GetDayOfMonth(datetime);
                //获取闰月， 0 则表示没有闰月
                int _leapMonth = __chineseCalendar.GetLeapMonth(_year);

                bool _isleap = false;

                // 闰月，多一个月，大于等于闰月，应该要减一个月
                if (_leapMonth > 0) {
                    if (_leapMonth == _month) {
                        //闰月
                        _isleap = true;
                        _month--;
                    } else if (_month > _leapMonth) {
                        _month--;
                    }
                }

                return $"{_year}年{string.Concat(_isleap ? "(閏)" : string.Empty, GetLunarMonth(_month))}月{GetLunarDay(_day)}";
            } else {
                return string.Empty;
            }
        }

        /// <summary>
        /// 公历转农历
        /// </summary>
        /// <param name="datetime">公历日期，范围：1901-02-19 至 2101-01-28(包括这两个日期)</param>
        /// <returns>农历月日</returns>
        public static string GetLunarMonthDay(DateTime datetime) {
            datetime = datetime.Date;
            if (datetime >= __chineseCalendar.MinSupportedDateTime && datetime <= __chineseCalendar.MaxSupportedDateTime) {
                int _year = __chineseCalendar.GetYear(datetime);
                int _month = __chineseCalendar.GetMonth(datetime);
                int _day = __chineseCalendar.GetDayOfMonth(datetime);
                //获取闰月， 0 则表示没有闰月
                int _leapMonth = __chineseCalendar.GetLeapMonth(_year);

                bool _isleap = false;

                // 闰月，多一个月，大于等于闰月，应该要减一个月
                if (_leapMonth > 0) {
                    if (_leapMonth == _month) {
                        //闰月
                        _isleap = true;
                        _month--;
                    } else if (_month > _leapMonth) {
                        _month--;
                    }
                }

                return $"{string.Concat(_isleap ? "(閏)" : string.Empty, GetLunarMonth(_month))}月{GetLunarDay(_day)}";
            } else {
                return string.Empty;
            }
        }

        /// <summary>
        /// 农历转公历
        /// </summary>
        /// <param name="year">农历年，范围：1901 至 2100(包括这两个值)</param>
        /// <param name="month">农历月，范围：1 至 12</param>
        /// <param name="day">农历日，范围：1 至 29(小月), 1 至 30(大月)</param>
        /// <param name="isLeapMonth">是否是农历閏月</param>
        /// <returns></returns>
        public static DateTime? GetSolarDate(int year, int month, int day, bool isLeapMonth) {
            if (year >= __chineseCalendar.MinSupportedDateTime.Year && year <= __chineseCalendar.MaxSupportedDateTime.Year) {
                bool _isleap = __chineseCalendar.IsLeapYear(year);
                // 閏年大於等於閏月+1
                if (_isleap) {
                    // 農曆閏月
                    int _leapMonth = __chineseCalendar.GetLeapMonth(year) - 1;
                    if ((isLeapMonth && month == _leapMonth) || month > _leapMonth)
                        month++;
                }

                if (month >= 1 && month <= (_isleap ? 13 : 12)) {
                    int _dayLength = __chineseCalendar.GetDaysInMonth(year, month);
                    if (day >= 1 && day <= _dayLength)
                        return __chineseCalendar.ToDateTime(year, month, day, 0, 0, 0, 0);
                }
            }

            return default(DateTime?);
        }

        /// <summary>
        /// 1901 至 2100(包括这两个值)所有農曆年月及天數
        /// </summary>
        /// <returns></returns>
        public static List<string> GetLunarYearMonth() {
            var _lst = new List<string>();

            var _minYear = __chineseCalendar.MinSupportedDateTime.Year;
            var _maxYear = __chineseCalendar.MaxSupportedDateTime.Year;

            for (int i = _minYear; i < _maxYear; i++) {
                int _year = i;
                //获取闰月， 0 则表示没有闰月
                int _leapMonth = __chineseCalendar.GetLeapMonth(_year);
                for (int j = 1; j <= (_leapMonth == 0 ? 12 : 13); j++) {
                    int _month = j;
                    int _days = __chineseCalendar.GetDaysInMonth(_year, _month);

                    bool _isleap = false;

                    // 闰月，多一个月，大于等于闰月，应该要减一个月
                    if (_leapMonth > 0) {
                        if (_leapMonth == _month) {
                            //闰月
                            _isleap = true;
                            _month--;
                        } else if (_month > _leapMonth) {
                            _month--;
                        }
                    }

                    _lst.Add($"{_year}-{_month.ToString("D2")}-{(_isleap ? 'Y' : 'N')}-{_days}");
                }
            }

            return _lst;
        }
    }
}
