using CRM.Booking.Model;
using Microstar.Navigator.MvvmSharp;
using System;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows;
using System.Windows.Controls;

namespace CRM.Booking.ViewModel.DeptRequestRoom {
    public sealed class CalendarViewModel : MvvmObserver {
        private bool __isUpdating;
        private string __deptCd;

        private DateTime __sysDate;
        public DateTime SystemDate {
            get { return __sysDate.Date; }
            private set { this.SetValue(ref __sysDate, value.Date); }
        }

        private DateTime __minYearMonth;
        public DateTime MinYearMonth {
            get { return __minYearMonth.Date; }
            private set { this.SetValue(ref __minYearMonth, value.Date); }
        }

        private DateTime __maxYearMonth;
        public DateTime MaxYearMonth {
            get { return __maxYearMonth.Date; }
            private set { this.SetValue(ref __maxYearMonth, value.Date); }
        }

        private DateTime __yearMonth;
        public DateTime YearMonth {
            get { return __yearMonth.Date; }
            private set { this.SetValue(ref __yearMonth, value.Date); }
        }

        private ReadOnlyObservableCollection<CalendarModel> __dates;
        public ReadOnlyObservableCollection<CalendarModel> Dates {
            get { return __dates; }
            private set { this.SetValue(ref __dates, value); }
        }

        private CalendarModel __selectedScheduleDate;
        public CalendarModel SelectedScheduleDate {
            get { return __selectedScheduleDate; }
            set {
                this.SetValue(ref __selectedScheduleDate, value);
                this.SelectedDate = value?.Date;
            }
        }

        private DateTime? __selectedDate;
        public DateTime? SelectedDate {
            get { return __selectedDate; }
            private set {
                DateTime? oldValue = __selectedDate;
                if (this.SetValue(ref __selectedDate, value) || oldValue != value) {
                    this.LoadData();
                }
            }
        }

        public CalendarViewModel() : this(DateTime.Today.Year, DateTime.Today.Month) { }

        public CalendarViewModel(int year, int month) {
            this.MinYearMonth = new DateTime(1900, 1, 1);
            this.MaxYearMonth = new DateTime(2099, 12, 1);
            this.SystemDate = DateTime.Now.Date;
            this.YearMonth = DateTime.Now.Date;
            // 在此处初始化Calendar，不要放在OnLoaded
            this.SetYearMonth(year, month);
        }

        public void OnLoaded(object sender, RoutedEventArgs e) {

        }

        public void SetDepartment(string deptCd) {
            this.__deptCd = deptCd;
        }

        public void AddMonths(int months) {
            if (!__isUpdating) {
                this.YearMonth = this.YearMonth.AddMonths(months);
                this.UpdateCalendar(this.YearMonth);
            }
        }

        public void Calendar_SelectionChanged(object sender, SelectionChangedEventArgs e) {
            if (this.SelectedScheduleDate != null && this.SelectedScheduleDate.Date.Month != this.YearMonth.Month) {
                if (!__isUpdating) {
                    this.YearMonth = new DateTime(this.SelectedScheduleDate.Date.Year, this.SelectedScheduleDate.Date.Month, 1);
                    this.UpdateCalendar(this.YearMonth);
                }
            }
        }

        public void SetYearMonth(int year, int month) {
            if (year < this.MinYearMonth.Year || year > this.MaxYearMonth.Year)
                throw new ArgumentOutOfRangeException($"Invalid year which must between {this.MinYearMonth.Year} and {this.MaxYearMonth.Year}.");

            if (month < 1 || month > 12)
                throw new ArgumentOutOfRangeException("Invalid month which must between 1 and 12.");

            if (!__isUpdating) {
                this.YearMonth = new DateTime(year, month, 1);
                this.UpdateCalendar(this.YearMonth);
            }
        }

        private void UpdateCalendar(DateTime yearMonth) {
            __isUpdating = true;
            var dateTimes = new DateTime[42];
            var dt = new DateTime(yearMonth.Year, yearMonth.Month, 1);
            var startDateTime = dt.AddDays(-(int)dt.DayOfWeek);
            // 顯示6周的數據（一個月最多可能出現6周，一般是5周）
            for (int i = 0; i < dateTimes.Length; i++) {
                dateTimes[i] = startDateTime.AddDays(i);
            }

            // 此處要用update的方式，否則界面更新時看起來會一閃閃
            if (this.Dates?.Count > 0) {
                for (int i = 0; i < 6 * 7; i++) {
                    this.Dates[i].YearMonth = yearMonth;
                    this.Dates[i].Date = dateTimes[i].Date;
                }
            } else {
                this.Dates = new ReadOnlyObservableCollection<CalendarModel>(new ObservableCollection<CalendarModel>(dateTimes.Select(date => new CalendarModel(yearMonth) { Date = date.Date })));
            }

            if (this.SelectedDate == null)
                this.SelectedScheduleDate = this.Dates.FirstOrDefault(item => item.Date == DateTime.Now.Date && item.Date.Month == yearMonth.Month) ?? this.Dates.FirstOrDefault(item => item.Date == dt);
            else
                this.SelectedScheduleDate = this.Dates.FirstOrDefault(item => item.Date == this.SelectedDate) ?? (this.Dates.FirstOrDefault(item => item.Date == DateTime.Now.Date && item.Date.Month == yearMonth.Month) ?? this.Dates.FirstOrDefault(item => item.Date == dt));

            __isUpdating = false;
        }

        private void LoadData() {
            foreach (var item in this.Dates) {
                item.SpecialDay.Clear();
                if (item.Date == new DateTime(2018, 2, 15))
                    item.SpecialDay.Add(new SpecialDayModel { Title = "除夕", Date = item.Date, Color = "Red" });
            }
        }
    }
}
