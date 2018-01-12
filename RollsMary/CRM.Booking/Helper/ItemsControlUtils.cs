using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;
using System.Windows.Media;

namespace CRM.Booking.Helper {
    public static class ItemsControlUtils {
        public static bool GetCanResizeColumn(DependencyObject obj) => (bool)obj.GetValue(ItemsControlUtils.CanResizeColumnProperty);
        public static void SetCanResizeColumn(DependencyObject obj, bool value) => obj.SetValue(ItemsControlUtils.CanResizeColumnProperty, value);
        public static readonly DependencyProperty CanResizeColumnProperty = DependencyProperty.RegisterAttached("CanResizeColumn", typeof(bool), typeof(ItemsControlUtils), new FrameworkPropertyMetadata(false, (sender, e) => {

        }));

        public static bool GetRaisePreviewMouseWheelEvent(DependencyObject obj) => (bool)obj.GetValue(ItemsControlUtils.RaisePreviewMouseWheelEventProperty);
        public static void SetRaisePreviewMouseWheelEvent(DependencyObject obj, bool value) => obj.SetValue(ItemsControlUtils.RaisePreviewMouseWheelEventProperty, value);
        public static readonly DependencyProperty RaisePreviewMouseWheelEventProperty = DependencyProperty.RegisterAttached("RaisePreviewMouseWheelEvent", typeof(bool), typeof(ItemsControlUtils), new FrameworkPropertyMetadata(false, (sender, e) => {
            var fe = sender as FrameworkElement;

            if (fe != null && (bool)e.NewValue) {
                fe.PreviewMouseWheel += OnPreviewMouseWheel;
            } else {
                fe.PreviewMouseWheel -= OnPreviewMouseWheel;
            }
        }));

        private static void OnPreviewMouseWheel(object sender, MouseWheelEventArgs e) {
            if (sender is ItemsControl || sender is ScrollViewer) {
                var s = sender as ScrollViewer;
                if (s == null || s.ScrollableHeight <= 0) {
                    var parentScrollViewer = GetParent<ScrollViewer>(sender as DependencyObject);

                    parentScrollViewer?.RaiseEvent(new MouseWheelEventArgs(e.MouseDevice, e.Timestamp, e.Delta) {
                        RoutedEvent = UIElement.MouseWheelEvent,
                        Source = sender
                    });
                }
            }
        }

        private static T GetParent<T>(DependencyObject obj) where T : FrameworkElement {
            var parent = VisualTreeHelper.GetParent(obj);
            var TParent = parent as T;

            return parent == null ? null : (TParent != null ? TParent : GetParent<T>(parent));
        }
    }
}
