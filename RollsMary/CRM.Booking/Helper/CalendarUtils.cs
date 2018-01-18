using System.Windows;
using System.Windows.Input;

namespace CRM.Booking.Helper {
    public static class CalendarUtils {
        public static void SetIsReleaseCapture(DependencyObject obj, bool value) => obj.SetValue(CalendarUtils.IsReleaseCaptureProperty, value);
        public static bool GetIsReleaseCapture(DependencyObject obj) => (bool)obj.GetValue(CalendarUtils.IsReleaseCaptureProperty);
        public static readonly DependencyProperty IsReleaseCaptureProperty = DependencyProperty.RegisterAttached(
            "IsReleaseCapture", typeof(bool), typeof(CalendarUtils), new FrameworkPropertyMetadata(false, (sender, e) => {
                UIElement element = sender as UIElement;
                if (element != null) {
                    if ((bool)e.NewValue) {
                        element.PreviewMouseUp += OnPreviewMouseUp;
                    } else {
                        element.PreviewMouseUp -= OnPreviewMouseUp;
                    }
                }
            }));

        private static void OnPreviewMouseUp(object sender, MouseButtonEventArgs e) {
            FrameworkElement element = e.OriginalSource as FrameworkElement;
            if (element != null && element.Name != "PART_PreviousButton" && element.Name != "PART_HeaderButton" && element.Name != "PART_NextButton") {
                element.ReleaseAllTouchCaptures();
                element.ReleaseMouseCapture();
                element.ReleaseStylusCapture();
            }
        }
    }
}
