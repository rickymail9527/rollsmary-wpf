using System;
using System.Reflection;

namespace CRM {
    public static class ValueTypeUtils {
        public static T TryParse<T>(this string value, T defaultValue = default(T)) where T : struct, IComparable, IConvertible, IComparable<T>, IEquatable<T> {
            var TryParse = typeof(T).GetMethod("TryParse", BindingFlags.Instance | BindingFlags.Public | BindingFlags.Static, null, new Type[] { typeof(string), typeof(T).MakeByRefType() }, null);
            var values = new object[] { value, null };
            var result = TryParse?.Invoke(null, values) ?? false;
            return (bool)result ? (T)values[1] : defaultValue;
        }
    }
}
