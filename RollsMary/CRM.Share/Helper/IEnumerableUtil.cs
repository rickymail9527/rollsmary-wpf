using System;
using System.Collections.Generic;

namespace CRM {
    public static class IEnumerableUtil {
        public static void Foreach<T>(this IEnumerable<T> source, Action<T> action) {
            if (source != null) {
                foreach (var item in source)
                    action?.Invoke(item);
            }
        }
    }
}
