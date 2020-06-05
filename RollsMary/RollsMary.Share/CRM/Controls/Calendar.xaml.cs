using System;
using System.Collections.ObjectModel;
using System.Globalization;
using System.Linq;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Data;
using System.Windows.Input;

namespace RollsMary.Share.CRM.Controls {
    [TemplatePart(Name = "PART_LastMonthButton", Type = typeof(Button))]
    [TemplatePart(Name = "PART_NextMonthButton", Type = typeof(Button))]
    [TemplatePart(Name = "PART_CalendarModeButton", Type = typeof(Button))]
    [TemplatePart(Name = "PART_Days", Type = typeof(ListBox))]
    [TemplatePart(Name = "PART_YearOrMonths", Type = typeof(ListBox))]
    public class Calendar : Control {
        private Button __lastMonthButton;
        private Button __nextMonthButton;
        private Button __calendarModeButton;
        private ListBox __daysListBox;
        private ListBox __yearOrMothsListBox;
        private bool __setSelectedDate; // 是否可以更新選中日期（當更新Items，唔可以update選中日期，此時默認選中第一個，會多次觸發不對應的選中日期）

        private ICommand __changeYearOrMonthCommand;
        public ICommand ChangeYearOrDecadeCommand {
            get {
                return __changeYearOrMonthCommand ?? (__changeYearOrMonthCommand = new Command<int>(yearOrMonth => {
                    switch (this.CalendarMode) {
                        case CalendarMode.Decade:
                            this.SetValue(SelectedYearMonthProperty, new DateTime(yearOrMonth, this.SelectedYearMonth.Month, 1));
                            this.SetValue(CalendarModeProperty, CalendarMode.Year);
                            this.UpdateCalendar(this.SelectedYearMonth, CalendarMode.Year);
                            break;
                        case CalendarMode.Year:
                            this.SetValue(SelectedYearMonthProperty, new DateTime(this.SelectedYearMonth.Year, yearOrMonth, 1));
                            this.SetValue(CalendarModeProperty, CalendarMode.Month);
                            this.UpdateCalendar(this.SelectedYearMonth, CalendarMode.Month);
                            break;
                        default:
                            break;
                    }
                }));
            }
        }

        public DateTime Today => (DateTime)this.GetValue(TodayProperty);
        public static readonly DependencyProperty TodayProperty = DependencyProperty.Register(
            "Today", typeof(DateTime), typeof(Calendar), new FrameworkPropertyMetadata(DateTime.Today, (sender, e) => {

            }));

        public DateTime MinYearMonth {
            get { return (DateTime)this.GetValue(MinYearMonthProperty); }
            set { this.SetValue(MinYearMonthProperty, value); }
        }
        public static readonly DependencyProperty MinYearMonthProperty = DependencyProperty.Register(
            "MinYearMonth", typeof(DateTime), typeof(Calendar), new FrameworkPropertyMetadata(new DateTime(1900, 1, 1)));

        public DateTime MaxYearMonth {
            get { return (DateTime)this.GetValue(MaxYearMonthProperty); }
            set { this.SetValue(MaxYearMonthProperty, value); }
        }
        public static readonly DependencyProperty MaxYearMonthProperty = DependencyProperty.Register(
            "MaxYearMonth", typeof(DateTime), typeof(Calendar), new FrameworkPropertyMetadata(new DateTime(2099, 12, 31)));

        public DateTime SelectedYearMonth => (DateTime)this.GetValue(SelectedYearMonthProperty);
        public static readonly DependencyProperty SelectedYearMonthProperty = DependencyProperty.Register("SelectedYearMonth", typeof(DateTime), typeof(Calendar));

        public DateTime SelectedDate {
            get { return (DateTime)this.GetValue(SelectedDateProperty); }
            set { this.SetValue(SelectedDateProperty, value); }
        }
        public static readonly DependencyProperty SelectedDateProperty = DependencyProperty.Register(
            "SelectedDate", typeof(DateTime), typeof(Calendar), new FrameworkPropertyMetadata((sender, e) => {
                var _calendar = sender as Calendar;
                if (!_calendar.IsLoaded && ((DateTime)e.NewValue).Date == DateTime.MinValue.Date) {
                    _calendar.SelectedDate = (DateTime)e.OldValue;
                } else {
                    var _item = _calendar.Items?.FirstOrDefault(item => item.Date == (DateTime)e.NewValue);
                    if (_item != null) {
                        _calendar.SelectedItem = _item;
                    }
                }
            }));

        public CalendarItem SelectedItem {
            get { return (CalendarItem)this.GetValue(SelectedItemProperty); }
            set { this.SetValue(SelectedItemProperty, value); }
        }
        public static readonly DependencyProperty SelectedItemProperty = DependencyProperty.Register("SelectedItem", typeof(CalendarItem), typeof(Calendar), new FrameworkPropertyMetadata((sender, e) => {
            var _calendar = sender as Calendar;
            var _newValue = e.NewValue as CalendarItem;
            if (_calendar.IsLoaded && _newValue != null && _calendar.__setSelectedDate) { // 更新Items，自動選中的第一個日期，唔可以update選中日期
                _calendar.SelectedDate = _newValue.Date;
            }
        }));

        public int SelectedYearOrMonthIndex => (int)this.GetValue(SelectedYearOrMonthIndexProperty);
        public static readonly DependencyProperty SelectedYearOrMonthIndexProperty = DependencyProperty.Register("SelectedYearOrMonthIndex", typeof(int), typeof(Calendar), new FrameworkPropertyMetadata(0));

        public ObservableCollection<int> YearOrMonths => (ObservableCollection<int>)this.GetValue(YearOrMonthsProperty);
        public static readonly DependencyProperty YearOrMonthsProperty = DependencyProperty.Register("YearOrMonths", typeof(ObservableCollection<int>), typeof(Calendar), new FrameworkPropertyMetadata(new ObservableCollection<int>(new int[12])));

        public ReadOnlyObservableCollection<CalendarItem> Items => (ReadOnlyObservableCollection<CalendarItem>)this.GetValue(ItemsProperty);
        public static readonly DependencyProperty ItemsProperty = DependencyProperty.Register(
            "Items", typeof(ReadOnlyObservableCollection<CalendarItem>), typeof(Calendar), new FrameworkPropertyMetadata((sender, e) => {
                var _calendar = sender as Calendar;
                var _oldValue = e.OldValue as ReadOnlyObservableCollection<CalendarItem>;
                var _newValue = e.NewValue as ReadOnlyObservableCollection<CalendarItem>;
            }));

        public CalendarMode CalendarMode => (CalendarMode)this.GetValue(CalendarModeProperty);
        public static readonly DependencyProperty CalendarModeProperty = DependencyProperty.Register("CalendarMode", typeof(CalendarMode), typeof(Calendar), new FrameworkPropertyMetadata(CalendarMode.Month));

        public Style CalendarDayStyle {
            get { return (Style)this.GetValue(CalendarDayStyleProperty); }
            set { this.SetValue(CalendarDayStyleProperty, value); }
        }
        public static readonly DependencyProperty CalendarDayStyleProperty = DependencyProperty.Register(
            "CalendarDayStyle", typeof(Style), typeof(Calendar), new FrameworkPropertyMetadata((sender, e) => {
                var _calendar = sender as Calendar;
                var _style = (Style)e.NewValue;
                if (_calendar?.__daysListBox != null) {
                    _calendar.__daysListBox.ItemContainerStyle = _style;
                }
            }));

        public Style CalendarYearMonthStyle {
            get { return (Style)this.GetValue(CalendarYearMonthStyleProperty); }
            set { this.SetValue(CalendarYearMonthStyleProperty, value); }
        }
        public static readonly DependencyProperty CalendarYearMonthStyleProperty = DependencyProperty.Register(
            "CalendarYearMonthStyle", typeof(Style), typeof(Calendar), new FrameworkPropertyMetadata((sender, e) => {
                var _calendar = sender as Calendar;
                var _style = (Style)e.NewValue;
                if (_calendar?.__yearOrMothsListBox != null) {
                    _calendar.__yearOrMothsListBox.ItemContainerStyle = _style;
                }
            }));

        public Visibility CalendarVisibility {
            get { return (Visibility)this.GetValue(CalendarVisibilityProperty); }
            set { this.SetValue(CalendarVisibilityProperty, value); }
        }
        public static readonly DependencyProperty CalendarVisibilityProperty = DependencyProperty.Register("CalendarVisibility", typeof(Visibility), typeof(Calendar), new FrameworkPropertyMetadata(Visibility.Visible));

        static Calendar() {
            DefaultStyleKeyProperty.OverrideMetadata(typeof(Calendar), new FrameworkPropertyMetadata(typeof(Calendar)));
        }

        public Calendar() {
            this.SetYearMonth(DateTime.Today);
        }

        public override void OnApplyTemplate() {
            base.OnApplyTemplate();

            this.__lastMonthButton = this.GetTemplateChild("PART_LastMonthButton") as Button;
            this.__nextMonthButton = this.GetTemplateChild("PART_NextMonthButton") as Button;
            this.__calendarModeButton = this.GetTemplateChild("PART_CalendarModeButton") as Button;
            this.__daysListBox = this.GetTemplateChild("PART_Days") as ListBox;
            this.__yearOrMothsListBox = this.GetTemplateChild("PART_YearOrMonths") as ListBox;

            if (this.__lastMonthButton != null) {
                this.__lastMonthButton.Click -= this.LastMonthButton_Click;
                this.__lastMonthButton.Click += this.LastMonthButton_Click;
            }

            if (this.__nextMonthButton != null) {
                this.__nextMonthButton.Click -= this.NextMonthButton_Click;
                this.__nextMonthButton.Click += this.NextMonthButton_Click;
            }

            if (this.__calendarModeButton != null) {
                this.__calendarModeButton.Click -= this.CalendarModeButton_Click;
                this.__calendarModeButton.Click += this.CalendarModeButton_Click;
            }

            if (this.__daysListBox != null) {
                this.__daysListBox.SetBinding(ListBox.SelectedItemProperty, new Binding(nameof(this.SelectedItem)) { Source = this });
                this.__daysListBox.SelectionChanged -= DaysListBox_SelectionChanged;
                this.__daysListBox.SelectionChanged += DaysListBox_SelectionChanged;

                if (this.CalendarDayStyle != null)
                    this.__daysListBox.ItemContainerStyle = this.CalendarDayStyle;
            }

            if (this.__yearOrMothsListBox != null) {
                this.__yearOrMothsListBox.ItemContainerStyle = this.CalendarYearMonthStyle;
            }
        }

        private void DaysListBox_SelectionChanged(object sender, SelectionChangedEventArgs e) {
            if (this.SelectedItem != null && (this.SelectedItem.Date.Year != this.SelectedYearMonth.Year || this.SelectedItem.Date.Month != this.SelectedYearMonth.Month)) {
                this.SetValue(SelectedYearMonthProperty, new DateTime(this.SelectedItem.Date.Year, this.SelectedItem.Date.Month, 1));
                this.UpdateCalendar(this.SelectedYearMonth, CalendarMode.Month);
            }
        }

        private void CalendarModeButton_Click(object sender, RoutedEventArgs e) {
            var _calendarMode = this.CalendarMode + 1;
            if (Enum.IsDefined(typeof(CalendarMode), _calendarMode)) {
                this.SetValue(CalendarModeProperty, _calendarMode);
                this.UpdateCalendar(this.SelectedYearMonth, _calendarMode);
            }
        }

        private void LastMonthButton_Click(object sender, RoutedEventArgs e) {
            this.AddYearMonths(-1);
        }

        private void NextMonthButton_Click(object sender, RoutedEventArgs e) {
            this.AddYearMonths(1);
        }

        private void AddYearMonths(int value) {
            switch (this.CalendarMode) {
                case CalendarMode.Month:
                    this.SetValue(SelectedYearMonthProperty, this.SelectedYearMonth.AddMonths(value));
                    this.UpdateCalendar(this.SelectedYearMonth, CalendarMode.Month);
                    break;
                case CalendarMode.Year:
                    this.SetValue(SelectedYearMonthProperty, this.SelectedYearMonth.AddYears(value));
                    this.UpdateCalendar(this.SelectedYearMonth, CalendarMode.Year);
                    break;
                case CalendarMode.Decade:
                    this.UpdateCalendar(new DateTime(value > 0 ? this.YearOrMonths.Last() : this.YearOrMonths.First(), 1, 1), CalendarMode.Decade);
                    break;
            }
        }

        public void SetYearMonth(DateTime defaultDate) {
            // 年或月不一樣，更新數據
            if ((this.SelectedYearMonth.Year != defaultDate.Year || this.SelectedYearMonth.Month != defaultDate.Month)) {
                this.SetValue(SelectedYearMonthProperty, new DateTime(defaultDate.Year, defaultDate.Month, 1));
                this.UpdateCalendar(this.SelectedYearMonth, CalendarMode.Month);
                this.SelectedDate = defaultDate;
            } else {
                this.SelectedDate = defaultDate;
            }
        }

        private void UpdateCalendar(DateTime yearMonth, CalendarMode displayMode) {
            switch (displayMode) {
                case CalendarMode.Month:
                    this.UpdateMonth(yearMonth);
                    break;
                case CalendarMode.Year:
                    this.UpdateYear();
                    break;
                case CalendarMode.Decade:
                    this.UpdateDecade(yearMonth);
                    break;
                default:
                    break;
            }
        }

        private void UpdateDecade(DateTime yearMonth) {
            if (yearMonth.Year >= this.MinYearMonth.Year && yearMonth.Year <= this.MaxYearMonth.Year) {
                var startYear = yearMonth.AddYears(-(yearMonth.Year % 10 + 1));
                for (int i = 0; i < this.YearOrMonths.Count; i++)
                    this.YearOrMonths[i] = startYear.AddYears(i).Year;

                this.SetValue(SelectedYearOrMonthIndexProperty, this.YearOrMonths.IndexOf(this.SelectedYearMonth.Year));
            }
        }

        private void UpdateYear() {
            for (int i = 0; i < this.YearOrMonths.Count; i++)
                this.YearOrMonths[i] = i + 1;

            this.SetValue(SelectedYearOrMonthIndexProperty, this.YearOrMonths.IndexOf(Today.Year == this.SelectedYearMonth.Year ? this.SelectedYearMonth.Month : -1));
        }

        private void UpdateMonth(DateTime yearMonth) {
            if (this.__daysListBox != null) {
                this.__daysListBox.SelectionChanged -= DaysListBox_SelectionChanged;
                this.__daysListBox.SelectedItem = null; // 解除綁定
            }

            var dateTimes = new DateTime[42];
            var dt = new DateTime(yearMonth.Year, yearMonth.Month, 1);
            var startDate = dt.AddDays(-(int)dt.DayOfWeek);
            // 顯示6周的數據（一個月最多可能出現6周，一般是5周）
            var endDate = startDate.AddDays(41);
            // 第6周的第一天是否在同一個月
            if (endDate.AddDays(-6).Month != dt.Month) {
                endDate = endDate.AddDays(-7);
                dateTimes = new DateTime[35];
            }

            for (int i = 0; i < dateTimes.Length; i++) {
                dateTimes[i] = startDate.AddDays(i);
            }

            var _items = new ReadOnlyObservableCollection<CalendarItem>(new ObservableCollection<CalendarItem>(dateTimes.Select(date => new CalendarItem(yearMonth, date.Date))));
            var _selectedItem = _items.FirstOrDefault(item => item.Date == this.SelectedDate) ?? (_items.FirstOrDefault(item => item.Date == DateTime.Now.Date && item.Date.Month == yearMonth.Month) ?? _items.FirstOrDefault(item => item.Date.Day == 1));

            this.__setSelectedDate = false; // 禁止update選中日期
            this.SetValue(ItemsProperty, _items);
            this.__setSelectedDate = true;
            this.SelectedItem = _selectedItem; // 選中日期
            this.SelectedDate = _selectedItem.Date; // 此句一定要加（如果Update Items默認選中的第一項為_selectedItem，唔會update到選中日期）

            if (this.__daysListBox != null) {
                this.__daysListBox.SetBinding(ListBox.SelectedItemProperty, new Binding(nameof(this.SelectedItem)) { Source = this, Mode = BindingMode.TwoWay }); // 綁定選中日期
                this.__daysListBox.SelectionChanged += DaysListBox_SelectionChanged;
            }
        }

        #region 內部類
        private class Command<T> : ICommand {
            private readonly Action<T> executeMethod;
            private readonly Func<T, bool> canExecuteMethod;

            public Command(Action<T> executeMethod, Func<T, bool> canExecuteMethod = null) {
                if (executeMethod == null)
                    throw new ArgumentNullException("Null executeMethod");

                this.executeMethod = executeMethod;
                this.canExecuteMethod = canExecuteMethod;
            }

            public bool CanExecute(object parameter) {
                if (parameter == null && typeof(T).IsValueType)
                    return this.canExecuteMethod == null;

                return this.CanExecute((T)parameter);
            }

            private bool CanExecute(T parameter) {
                return this.canExecuteMethod != null ? this.canExecuteMethod(parameter) : true;
            }

            public void Execute(object parameter) {
                this.Execute((T)parameter);
            }

            private void Execute(T parameter) {
                this.executeMethod?.Invoke(parameter);
            }

            public event EventHandler CanExecuteChanged {
                add { CommandManager.RequerySuggested += value; }
                remove { CommandManager.RequerySuggested -= value; }
            }
        }
        #endregion
    }

    public sealed class CalendarItem : DependencyObject {
        internal CalendarItem(DateTime yearMonth, DateTime date) {
            this.SetYearMonthDay(yearMonth, date);
        }

        internal void SetYearMonthDay(DateTime yearMonth, DateTime date) {
            this.SetValue(YearMonthProperty, new DateTime(yearMonth.Year, yearMonth.Month, 1));
            this.SetValue(DateProperty, date);

            this.SetValue(ChineseDateProperty, ChineseCalendar.GetChineseDate(date));
            this.SetValue(IsInactiveProperty, this.Date.Year != this.YearMonth.Year || this.Date.Month != this.YearMonth.Month);
            this.SetValue(IsTodayProperty, this.Date.Date == DateTime.Now.Date);
        }

        // 當前年月，用來判斷當前日期是否在此年月中
        public DateTime YearMonth => (DateTime)this.GetValue(YearMonthProperty);
        public static readonly DependencyProperty YearMonthProperty = DependencyProperty.Register(
            "YearMonth", typeof(DateTime), typeof(CalendarItem), new FrameworkPropertyMetadata(new DateTime(DateTime.Today.Year, DateTime.Today.Month, 1)));

        public DateTime Date => (DateTime)this.GetValue(DateProperty);
        public static readonly DependencyProperty DateProperty = DependencyProperty.Register(
            "Date", typeof(DateTime), typeof(CalendarItem), new FrameworkPropertyMetadata(DateTime.Now));

        public string ChineseDate => (string)this.GetValue(ChineseDateProperty);
        public static readonly DependencyProperty ChineseDateProperty = DependencyProperty.Register("ChineseDate", typeof(string), typeof(CalendarItem));

        public bool IsToday => (bool)this.GetValue(IsTodayProperty);
        public static readonly DependencyProperty IsTodayProperty = DependencyProperty.Register("IsToday", typeof(bool), typeof(CalendarItem));

        // 不是同一個月的日期IsInactive = True
        public bool IsInactive => (bool)this.GetValue(IsInactiveProperty);
        public static readonly DependencyProperty IsInactiveProperty = DependencyProperty.Register("IsInactive", typeof(bool), typeof(CalendarItem));

        // 行程安排
        public object Schedule {
            get { return this.GetValue(ScheduleProperty); }
            set { this.SetValue(ScheduleProperty, value); }
        }
        public static readonly DependencyProperty ScheduleProperty = DependencyProperty.Register("Schedule", typeof(object), typeof(CalendarItem));

        #region 內部類
        private static class ChineseCalendar {
            private static ChineseLunisolarCalendar __chineseCalendar = new ChineseLunisolarCalendar();
            //农历月
            private static string[] months = { "正", "二", "三", "四", "五", "六", "七", "八", "九", "十", "十一", "十二" };
            // 农历日
            private static string[] days1 = { "初", "十", "廿", "三" };
            // 农历日
            private static string[] days = { "一", "二", "三", "四", "五", "六", "七", "八", "九", "十" };


            // 返回农历月
            private static string GetLunisolarMonth(int month) {
                return 1 <= month && month <= 12 ? months[month - 1] : string.Empty;
            }

            //返回农历日
            private static string GetLunisolarDay(int day) {
                if (1 <= day && day < 31) {
                    if (day != 20 && day != 30) {
                        return string.Concat(days1[(day - 1) / 10], days[(day - 1) % 10]);
                    } else {
                        return string.Concat(days[(day - 1) / 10], days1[1]);
                    }
                } else {
                    return string.Empty;
                }
            }

            public static string GetChineseDate(DateTime datetime) {
                int year = __chineseCalendar.GetYear(datetime);
                int month = __chineseCalendar.GetMonth(datetime);
                int day = __chineseCalendar.GetDayOfMonth(datetime);
                //获取闰月， 0 则表示没有闰月
                int leapMonth = __chineseCalendar.GetLeapMonth(year);

                bool isleap = false;

                // 闰月，多一个月，大于等于闰月，应该要减一个月
                if (leapMonth > 0) {
                    if (leapMonth == month) {
                        //闰月
                        isleap = true;
                        month--;
                    } else if (month > leapMonth) {
                        month--;
                    }
                }

                var _day = GetLunisolarDay(day);
                var _month = GetLunisolarMonth(month);

                if (_day == "初一")
                    return string.Concat(isleap ? "(閏)" : string.Empty, _month, "月");
                else
                    return _day;
            }
        }
        #endregion
    }
}
