using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;

namespace CRM {
    public static class IEnumerableUtil {
        public static IEnumerable<T> Foreach<T>(this IEnumerable<T> source, Action<T> action) {
            if (source != null && action != null) {
                foreach (var item in source)
                    action.Invoke(item);
            }

            return source;
        }

        public static ICollection<T> AddRange<T>(this Collection<T> source, IEnumerable<T> collection) {
            if (source != null && collection != null) {
                foreach (var item in collection)
                    source.Add(item);
            }

            return source;
        }
    }
}
