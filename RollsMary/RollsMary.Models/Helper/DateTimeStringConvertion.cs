using System;

namespace RollsMary.Models {

    public static class DateTimeStringConvertion {
        public const string STR_DATETIME = "yyyy-MM-dd HH:mm:ss";

        public static string DateTimeToString(DateTime? pDateTime) {
            return (pDateTime == null) ? "" : ((DateTime)pDateTime).ToString(STR_DATETIME);
        }

        public static DateTime? StringToDateTime(string pDateTimeStr) {
            DateTime _d;
            bool _s = DateTime.TryParseExact(pDateTimeStr, STR_DATETIME, null, System.Globalization.DateTimeStyles.None, out _d);
            return _s ? _d : (DateTime?)null;
        }
    }
}