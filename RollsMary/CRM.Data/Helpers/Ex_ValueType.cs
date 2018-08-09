using System;
using System.Text.RegularExpressions;

namespace CRM.Data {
    static class DateTimeUtils {
        public static bool IsNumber(this string s) {
            return string.IsNullOrWhiteSpace(s) ? false : Regex.IsMatch(s, "^[0-9]+$");
        }

        public static bool IsDateTime(this string s) {
            DateTime dt;
            return DateTime.TryParse(s, out dt);
        }

        public static DateTime TryParse(this string s, DateTime defaultDateTime) {
            DateTime dt;
            if (DateTime.TryParse(s, out dt))
                defaultDateTime = dt;

            return defaultDateTime;
        }

        public static DateTime? TryParse(this string s, DateTime? defaultDateTime) {
            DateTime dt;
            if (DateTime.TryParse(s, out dt))
                defaultDateTime = dt;

            return defaultDateTime;
        }

        public static string ToDateTimeString(this DateTime dateTime) {
            return dateTime.ToString("yyyy-MM-dd HH:mm:ss");
        }

        public static string ToDateString(this DateTime dateTime) {
            return dateTime.ToString("yyyy-MM-dd");
        }
    }
}
