using System;
using System.Globalization;
using System.Threading;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;

namespace RollsMary.Share.CRM.Skins {
    public static class CalendarSkin {
        #region 釋放鼠標佔用（年、月選擇）
        public static void SetIsReleaseCapture(DependencyObject obj, bool value) => obj.SetValue(CalendarSkin.IsReleaseCaptureProperty, value);
        public static bool GetIsReleaseCapture(DependencyObject obj) => (bool)obj.GetValue(CalendarSkin.IsReleaseCaptureProperty);
        public static readonly DependencyProperty IsReleaseCaptureProperty = DependencyProperty.RegisterAttached(
            "IsReleaseCapture", typeof(bool), typeof(CalendarSkin), new FrameworkPropertyMetadata(false, (sender, e) => {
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
        public static readonly DependencyProperty AutoSetCursorPositionProperty = DependencyProperty.RegisterAttached("AutoSetCursorPosition", typeof(bool), typeof(CalendarSkin), new FrameworkPropertyMetadata((sender, e) => {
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
        public static readonly DependencyProperty IsReadOnlyProperty = DependencyProperty.RegisterAttached("IsReadOnly", typeof(bool), typeof(CalendarSkin), new FrameworkPropertyMetadata(false));
        #endregion

        #region 禁用鼠標PreviewMouseWeel
        public static bool GetIsPreviewMouseWheelEnabled(DependencyObject obj) => (bool)obj.GetValue(IsPreviewMouseWheelEnabledProperty);
        public static void SetIsPreviewMouseWheelEnabled(DependencyObject obj, bool value) => obj.SetValue(IsPreviewMouseWheelEnabledProperty, value);
        public static readonly DependencyProperty IsPreviewMouseWheelEnabledProperty = DependencyProperty.RegisterAttached("IsPreviewMouseWheelEnabled", typeof(bool), typeof(CalendarSkin), new FrameworkPropertyMetadata(true, (sender, e) => {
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
        public static readonly DependencyProperty StringFormatProperty = DependencyProperty.RegisterAttached("StringFormat", typeof(string), typeof(CalendarSkin), new FrameworkPropertyMetadata((sender, e) => {
            var newValue = (string)e.NewValue;
            if (!string.IsNullOrWhiteSpace(newValue)) {
                Thread.CurrentThread.CurrentCulture = (CultureInfo)Thread.CurrentThread.CurrentCulture.Clone();
                Thread.CurrentThread.CurrentCulture.DateTimeFormat.ShortDatePattern = newValue;
            }
        }));
        #endregion

        #region 日期是否可以為空，如果不允許為空，當值為空時，選擇上一次的有效值
        private static DateTime? GetSelectedDate(DependencyObject obj) => (DateTime?)obj.GetValue(SelectedDateProperty);
        private static void SetSelectedDate(DependencyObject obj, DateTime? value) => obj.SetValue(SelectedDateProperty, value);
        private static readonly DependencyProperty SelectedDateProperty = DependencyProperty.RegisterAttached("SelectedDate", typeof(DateTime?), typeof(CalendarSkin), new FrameworkPropertyMetadata(DateTime.Now));

        public static bool GetAllowNull(DependencyObject obj) => (bool)obj.GetValue(AllowNullProperty);
        public static void SetAllowNull(DependencyObject obj, bool value) => obj.SetValue(AllowNullProperty, value);
        public static readonly DependencyProperty AllowNullProperty = DependencyProperty.RegisterAttached("AllowNull", typeof(bool), typeof(CalendarSkin), new FrameworkPropertyMetadata(true, (sender, e) => {
            var datePicker = sender as DatePicker;
            if (datePicker != null) {
                datePicker.SelectedDateChanged -= DatePicker_SelectedDateChanged;
                datePicker.LostFocus -= DatePicker_LostFocus;

                if (!(bool)e.NewValue) {
                    datePicker.SelectedDateChanged += DatePicker_SelectedDateChanged;
                    datePicker.LostFocus += DatePicker_LostFocus;
                }
            }
        }));

        private static void DatePicker_SelectedDateChanged(object sender, SelectionChangedEventArgs e) {
            if (e.AddedItems.Count > 0) {
                SetSelectedDate(sender as DependencyObject, (DateTime)e.AddedItems[0]);
            }
        }

        private static void DatePicker_LostFocus(object sender, RoutedEventArgs e) {
            var datePicker = sender as DatePicker;
            if (datePicker.SelectedDate == null)
                datePicker.SelectedDate = GetSelectedDate(datePicker);
        }
        #endregion

        // 是否顯示農曆
        public static bool GetIsChineseCalendar(DependencyObject obj) => (bool)obj.GetValue(IsChineseCalendarProperty);
        public static void SetIsChineseCalendar(DependencyObject obj, bool value) => obj.SetValue(IsChineseCalendarProperty, value);
        public static readonly DependencyProperty IsChineseCalendarProperty = DependencyProperty.RegisterAttached("IsChineseCalendar", typeof(bool), typeof(CalendarSkin));

        // 日曆輸入Enter鍵更新到數據源
        public static bool GetBindEnterKey(DependencyObject obj) => (bool)obj.GetValue(BindEnterKeyProperty);
        public static void SetBindEnterKey(DependencyObject obj, bool value) => obj.SetValue(BindEnterKeyProperty, value);
        public static readonly DependencyProperty BindEnterKeyProperty = DependencyProperty.RegisterAttached("BindEnterKey", typeof(bool), typeof(CalendarSkin),
            new FrameworkPropertyMetadata((sender, e) => {
                var _tb = sender as TextBox;
                if (_tb != null) {
                    _tb.PreviewKeyDown -= OnTextBoxPreviewKeyDown;
                    _tb.PreviewKeyDown += OnTextBoxPreviewKeyDown;
                }
            }));

        private static void OnTextBoxPreviewKeyDown(object sender, KeyEventArgs e) {
            if (e.Key == Key.Enter) {
                var _tb = sender as TextBox;
                var _exp = _tb?.GetBindingExpression(TextBox.TextProperty);
                if (_exp != null)
                    _exp.UpdateSource();
            }
        }
    }
}