using System;
using System.Reflection;

namespace RollsMary.Share.Helper {
    public static class ValueTypeUtils {
        public static T TryParse<T>(this string value, T defaultValue = default(T)) where T : struct, IComparable, IConvertible, IComparable<T>, IEquatable<T> {
            var TryParse = typeof(T).GetMethod("TryParse", BindingFlags.Instance | BindingFlags.Public | BindingFlags.Static, null, new Type[] { typeof(string), typeof(T).MakeByRefType() }, null);
            var values = new object[] { value, null };
            var result = TryParse?.Invoke(null, values) ?? false;
            return (bool)result ? (T)values[1] : defaultValue;
        }

        public static string IsNull(this string value, string defaultValue = "") {
            return string.IsNullOrWhiteSpace(value) ? defaultValue : value;
        }
    }
}
