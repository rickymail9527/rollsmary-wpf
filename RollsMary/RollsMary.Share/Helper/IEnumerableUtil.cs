using System;
using System.Collections;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;

namespace RollsMary.Share.Helper {
    public static class IEnumerableUtil {
        public static IEnumerable<TSource> Foreach<TSource>(this IEnumerable<TSource> source, Action<TSource> action) {
            if (source != null && action != null) {
                IEnumerable<TSource> _lst = source.ToList();
                foreach (var item in _lst) {
                    action.Invoke(item);
                }

                return _lst;
            }

            return source;
        }

        public static ICollection<TSource> AddRange<TSource>(this Collection<TSource> source, IEnumerable<TSource> collection) {
            if (source != null && collection != null) {
                foreach (var item in collection)
                    source.Add(item);
            }

            return source;
        }

        public static IEnumerable<TSource> Remove<TSource>(this ICollection<TSource> source, Func<TSource, bool> predicate) {
            if (source != null && predicate != null) {
                foreach (var item in source.Where(predicate).ToArray())
                    source.Remove(item);
            }

            return source;
        }

        public static T To<TSource, T>(this TSource source, Func<TSource, T> predicate) {
            return predicate.Invoke(source);
        }

        public static bool IsGenericList(this object obj) {
            return obj is IList && obj.GetType().IsGenericType && obj.GetType().GetGenericTypeDefinition().IsAssignableFrom(typeof(List<>));
        }
    }
}
