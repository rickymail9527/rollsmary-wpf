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

        public static DateTime TryParse(this string s, DateTime defaultValue) {
            DateTime value;
            if (DateTime.TryParse(s, out value))
                defaultValue = value;

            return defaultValue;
        }

        public static DateTime? TryParse(this string s, DateTime? defaultValue) {
            DateTime value;
            if (DateTime.TryParse(s, out value))
                defaultValue = value;

            return defaultValue;
        }

        public static long? TryParse(this string s, long? defaultValue) {
            long value;
            if (long.TryParse(s, out value))
                defaultValue = value;

            return defaultValue;
        }

        public static int? TryParse(this string s, int? defaultValue) {
            int value;
            if (int.TryParse(s, out value))
                defaultValue = value;

            return defaultValue;
        }

        public static string ToDateTimeString(this DateTime dateTime) {
            return dateTime.ToString("yyyy-MM-dd HH:mm:ss");
        }

        public static string ToDateString(this DateTime dateTime) {
            return dateTime.ToString("yyyy-MM-dd");
        }
    }
}
