using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;

namespace RollsMary.Share.CRM.Skins {
    public static class CalendarSkin {
        public static void SetAutoReleaseCapture(DependencyObject obj, bool value) => obj.SetValue(CalendarSkin.AutoReleaseCaptureProperty, value);
        public static bool GetAutoReleaseCapture(DependencyObject obj) => (bool)obj.GetValue(CalendarSkin.AutoReleaseCaptureProperty);
        public static readonly DependencyProperty AutoReleaseCaptureProperty = DependencyProperty.RegisterAttached(
            "AutoReleaseCapture", typeof(bool), typeof(CalendarSkin), new PropertyMetadata(false, (sender, e) => {
                var element = sender as Calendar;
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
