using System;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Media;

namespace RollsMary.VIP.Helper {
    public static class VisualUtils {
        public static T GetParent<T>(this DependencyObject obj) where T : FrameworkElement {
            if (obj == null) return null;

            var parent = VisualTreeHelper.GetParent(obj);
            var TParent = parent as T;

            return parent == null ? null : (TParent != null ? TParent : GetParent<T>(parent));
        }
    }
    public class Visual {
        public static Visual Panel { get; } = new Visual();

        private Visual() { }

        public void AddChildren(Grid parent, Type childrenType) {
            parent.Children.Add(Activator.CreateInstance(childrenType) as FrameworkElement);
        }

        public void AddChildren<T>(Grid parent, Type childrenType, T parameter) {
            parent.Children.Add(Activator.CreateInstance(childrenType, parameter) as FrameworkElement);
        }
    }
}
