using System;
using System.Globalization;
using System.Threading;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Controls.Primitives;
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
            var datePicker = sender as DatePicker;
            if (datePicker != null) {
                if ((bool)e.NewValue) {
                    datePicker.SelectedDateChanged += OnSelectedDateChanged;
                } else {
                    datePicker.SelectedDateChanged -= OnSelectedDateChanged;
                }
            }
        }));

        private static void OnSelectedDateChanged(object sender, SelectionChangedEventArgs e) {
            var datePicker = sender as DatePicker;
            if (datePicker != null) {
                System.Windows.Forms.Application.DoEvents();
                var tb = datePicker.Template.FindName("PART_TextBox", datePicker) as TextBox;
                tb?.Dispatcher.Invoke(new Action(() => {
                    tb.UpdateLayout();
                    tb.SelectionStart = tb.Text.Length;
                }));

                tb = datePicker.Template.FindName("PART_SolarTextBox", datePicker) as TextBox;
                tb?.Dispatcher.Invoke(new Action(() => {
                    tb.UpdateLayout();
                    tb.SelectionStart = tb.Text.Length;
                }));

                tb = datePicker.Template.FindName("PART_LunarTextBox", datePicker) as TextBox;
                tb?.Dispatcher.Invoke(new Action(() => {
                    tb.UpdateLayout();
                    tb.SelectionStart = tb.Text.Length;
                }));
            }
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

        // 輸入框顯示農曆
        public static bool GetIsChineseFormat(DependencyObject obj) => (bool)obj.GetValue(IsChineseFormatProperty);
        public static void SetIsChineseFormat(DependencyObject obj, bool value) => obj.SetValue(IsChineseFormatProperty, value);
        public static readonly DependencyProperty IsChineseFormatProperty = DependencyProperty.RegisterAttached("IsChineseFormat", typeof(bool), typeof(CalendarSkin));

        // 聚焦
        public static bool GetIsFocused(DependencyObject obj) => (bool)obj.GetValue(IsFocusedProperty);
        public static void SetIsFocused(DependencyObject obj, bool value) => obj.SetValue(IsFocusedProperty, value);
        public static readonly DependencyProperty IsFocusedProperty = DependencyProperty.RegisterAttached("IsFocused", typeof(bool), typeof(CalendarSkin));

        #region 日曆顯示模式
        //public static CalendarMode GetDisplayMode(DependencyObject obj) => (CalendarMode)obj.GetValue(DisplayModeProperty);
        public static void SetDisplayMode(DependencyObject obj, CalendarMode value) => obj.SetValue(DisplayModeProperty, value);
        public static readonly DependencyProperty DisplayModeProperty = DependencyProperty.RegisterAttached("DisplayMode", typeof(CalendarMode), typeof(CalendarSkin),
            new FrameworkPropertyMetadata(CalendarMode.Month, (sender, e) => {
                var datePicker = sender as DatePicker;
                if (datePicker != null) {
                    datePicker.CalendarOpened -= OnCalendarOpened;
                    datePicker.CalendarClosed -= OnCalendarClosed;
                    datePicker.CalendarOpened += OnCalendarOpened;
                    datePicker.CalendarClosed += OnCalendarClosed;
                }
            }));

        private static void OnCalendarOpened(object sender, RoutedEventArgs e) {
            var datePicker = sender as DatePicker;
            var calendar = GetCalendar(datePicker);
            if (calendar != null) {
                calendar.DisplayMode = (CalendarMode)datePicker.GetValue(DisplayModeProperty);

                calendar.DisplayModeChanged -= OnDisplayModeChanged;
                calendar.DisplayModeChanged += OnDisplayModeChanged;
            }
        }

        private static void OnCalendarClosed(object sender, RoutedEventArgs e) {
            var datePicker = sender as DatePicker;
            var calendar = GetCalendar(datePicker);
            if (calendar != null) {
                var date = calendar.DisplayDate;
                var displayMode = (CalendarMode)datePicker.GetValue(DisplayModeProperty);
                if (displayMode == CalendarMode.Year)
                    datePicker.SelectedDate = new DateTime(date.Year, date.Month, 1);
                else if (displayMode == CalendarMode.Decade)
                    datePicker.SelectedDate = new DateTime(date.Year, 1, 1);

                calendar.DisplayModeChanged -= OnDisplayModeChanged;
            }
        }

        private static void OnDisplayModeChanged(object sender, CalendarModeChangedEventArgs e) {
            var calendar = sender as System.Windows.Controls.Calendar;
            if (calendar != null) {
                var datePicker = GetParent<DatePicker>(calendar);
                if (datePicker != null) {
                    var displayMode = (CalendarMode)datePicker.GetValue(DisplayModeProperty);
                    if (displayMode > e.NewMode) {
                        datePicker.IsDropDownOpen = false;
                    }
                }
            }
        }

        private static System.Windows.Controls.Calendar GetCalendar(DatePicker datePicker) {
            System.Windows.Controls.Calendar calendar = null;
            if (datePicker != null) {
                var popup = datePicker.Template.FindName("PART_Popup", datePicker) as Popup;
                if (popup != null) {
                    calendar = popup.Child as System.Windows.Controls.Calendar;
                }
            }

            return calendar;
        }

        private static T GetParent<T>(FrameworkElement child) where T : FrameworkElement {
            T parent = null;
            if (child != null)
                parent = ((child.Parent ?? child.TemplatedParent) as T) ?? (GetParent<T>((child.Parent ?? child.TemplatedParent) as FrameworkElement));

            return parent;
        }
        #endregion

    }
}