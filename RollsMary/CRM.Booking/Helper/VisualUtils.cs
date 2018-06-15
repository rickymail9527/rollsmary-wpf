using System.Windows;
using System.Windows.Media;

namespace CRM.Booking.Helper {
    public static class VisualUtils {
        public static T GetParent<T>(this DependencyObject obj) where T : FrameworkElement {
            if (obj == null) return null;

            var parent = VisualTreeHelper.GetParent(obj);
            var TParent = parent as T;

            return parent == null ? null : (TParent != null ? TParent : GetParent<T>(parent));
        }
    }
}
