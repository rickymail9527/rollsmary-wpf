using System;
using System.Globalization;
using System.Threading;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;

namespace CRM.Booking.Helper {
    public static class CalendarUtils {
        #region 釋放鼠標佔用（年、月選擇）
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
        #endregion

        #region 選擇日期后，光標自動到輸入框最後
        public static bool GetAutoSetCursorPosition(DependencyObject obj) => (bool)obj.GetValue(AutoSetCursorPositionProperty);
        public static void SetAutoSetCursorPosition(DependencyObject obj, bool value) => obj.SetValue(AutoSetCursorPositionProperty, value);
        public static readonly DependencyProperty AutoSetCursorPositionProperty = DependencyProperty.RegisterAttached("AutoSetCursorPosition", typeof(bool), typeof(CalendarUtils), new FrameworkPropertyMetadata((sender, e) => {
            var dp = sender as DatePicker;
            if (dp != null) {
                if ((bool)e.NewValue) {
                    dp.SelectedDateChanged += OnSelectedDateChanged;
                } else {
                    dp.SelectedDateChanged -= OnSelectedDateChanged;
                }
            }
        }));

        private static void OnSelectedDateChanged(object sender, SelectionChangedEventArgs e) {
            var dp = sender as DatePicker;
            var tb = dp?.Template.FindName("PART_TextBox", dp) as TextBox;
            tb?.Dispatcher.BeginInvoke(new Action(() => tb.SelectionStart = tb.Text.Length));
        }
        #endregion

        #region 日曆只讀
        public static bool GetIsReadOnly(DependencyObject obj) => (bool)obj.GetValue(IsReadOnlyProperty);
        public static void SetIsReadOnly(DependencyObject obj, bool value) => obj.SetValue(IsReadOnlyProperty, value);
        public static readonly DependencyProperty IsReadOnlyProperty = DependencyProperty.RegisterAttached("IsReadOnly", typeof(bool), typeof(CalendarUtils), new FrameworkPropertyMetadata(false));
        #endregion

        #region 禁用鼠標PreviewMouseWeel
        public static bool GetIsPreviewMouseWheelEnabled(DependencyObject obj) => (bool)obj.GetValue(IsPreviewMouseWheelEnabledProperty);
        public static void SetIsPreviewMouseWheelEnabled(DependencyObject obj, bool value) => obj.SetValue(IsPreviewMouseWheelEnabledProperty, value);
        public static readonly DependencyProperty IsPreviewMouseWheelEnabledProperty = DependencyProperty.RegisterAttached("IsPreviewMouseWheelEnabled", typeof(bool), typeof(CalendarUtils), new FrameworkPropertyMetadata(true, (sender, e) => {
            var fe = (sender as FrameworkElement);
            if (fe != null) {
                fe.PreviewMouseWheel -= OnPreviewMouseWheel;
                fe.PreviewMouseWheel += OnPreviewMouseWheel;
            }
        }));

        private static void OnPreviewMouseWheel(object sender, MouseWheelEventArgs e) {
            e.Handled = !GetIsPreviewMouseWheelEnabled(sender as DependencyObject);
        }
        #endregion

        #region 日期格式
        public static string GetStringFormat(DependencyObject obj) => (string)obj.GetValue(StringFormatProperty);
        public static void SetStringFormat(DependencyObject obj, string value) => obj.SetValue(StringFormatProperty, value);
        public static readonly DependencyProperty StringFormatProperty = DependencyProperty.RegisterAttached("StringFormat", typeof(string), typeof(CalendarUtils), new FrameworkPropertyMetadata((sender, e) => {
            var newValue = (string)e.NewValue;
            if (!string.IsNullOrWhiteSpace(newValue)) {
                Thread.CurrentThread.CurrentCulture = (CultureInfo)Thread.CurrentThread.CurrentCulture.Clone();
                Thread.CurrentThread.CurrentCulture.DateTimeFormat.ShortDatePattern = newValue;
            }
        }));
        #endregion
    }
}
