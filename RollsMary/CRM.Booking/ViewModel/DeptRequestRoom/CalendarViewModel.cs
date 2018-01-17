using CRM.Booking.BookingService;
using CRM.Booking.Helper;
using CRM.Booking.Model;
using CRM.Booking.Service;
using Microstar.Navigator.MvvmSharp;
using RollsMary.Share.Global;
using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.ComponentModel;
using System.Linq;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Controls;

namespace CRM.Booking.ViewModel.DeptRequestRoom {
    public sealed class CalendarViewModel : MvvmObserver {
        private bool __isUpdating;
        private string __deptCd;
        private BackgroundWorker __bgWorker;
        private IBookingRepository __bookingRepositoty;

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
            private set { this.SetValue(ref __selectedDate, value); }
        }

        private Option __selectedHotel;
        public Option SelectedHotel {
            get { return __selectedHotel; }
            set { this.SetValue(ref __selectedHotel, value); }
        }

        public CalendarViewModel() : this(DateTime.Today.Year, DateTime.Today.Month) { }

        public CalendarViewModel(int year, int month) {
            this.MinYearMonth = new DateTime(1900, 1, 1);
            this.MaxYearMonth = new DateTime(2099, 12, 1);
            this.SystemDate = DateTime.Now.Date;
            this.YearMonth = DateTime.Now.Date;
            // 在此处初始化Calendar，不要放在OnLoaded
            this.SetYearMonth(year, month);

            this.__bookingRepositoty = new BookingRepository();
        }

        public void OnLoaded(object sender, RoutedEventArgs e) {
            this.LoadData();
        }

        public void SetRequestDepartment(string deptCd) {
            this.__deptCd = deptCd;
        }

        public void SetRequestHotel(Option hotel) {
            if (this.SelectedHotel != hotel) {
                this.SelectedHotel = hotel;
                this.LoadData();
            }
        }

        public void AddMonths(int months) {
            if (!__isUpdating) {
                this.YearMonth = this.YearMonth.AddMonths(months);
                this.UpdateCalendar(this.YearMonth);
                this.LoadData();
            }
        }

        public void Calendar_SelectionChanged(object sender, SelectionChangedEventArgs e) {
            if (this.SelectedScheduleDate != null && (this.SelectedScheduleDate.Date.Year != this.YearMonth.Year || this.SelectedScheduleDate.Date.Month != this.YearMonth.Month)) {
                if (!__isUpdating) {
                    this.YearMonth = new DateTime(this.SelectedScheduleDate.Date.Year, this.SelectedScheduleDate.Date.Month, 1);
                    this.UpdateCalendar(this.YearMonth);
                    this.LoadData();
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

        public void LoadData() {
            GetDeptRoomCalendarSummaryRp _calendarSummaryRp = null;
            GetEventLstForCalendarRp _eventLstForCalendar = null;
            this.__bgWorker?.CancelAsync();
            this.__bgWorker = BgWorker.DoWork(
                () => {
                    Parallel.Invoke(
                        () => _calendarSummaryRp = this.LoadCalendarSummary(this.SelectedHotel?.KeyID),
                        () => _eventLstForCalendar = this.LoadEventLstForCalendar()
                        );
                },
                () => {
                    this.LoadCalendarSummaryCallback(_calendarSummaryRp);
                    this.LoadGetEventLstForCalendarCallback(_eventLstForCalendar);
                },
                e => {

                });
        }

        private GetEventLstForCalendarRp LoadEventLstForCalendar() {
            var _rt = new GetEventLstForCalendarRt {
                pStartDate = this.Dates != null && this.Dates.Count > 0 ? this.Dates[0].Date : DateTime.Now.Date,
                pEndDate = this.Dates != null && this.Dates.Count > 0 ? this.Dates[this.Dates.Count() - 1].Date : DateTime.Now.Date,
                pType = "MD"
            };
            return this.__bookingRepositoty.GetEventLstForCalendar(_rt);
        }

        private void LoadGetEventLstForCalendarCallback(GetEventLstForCalendarRp rp) {
            this.Dates.Foreach(dates => dates.SpecialDay.Clear());
            if (rp.wLst != null && rp.wLst.Count() > 0) {
                foreach (var item in this.Dates) {
                    List<SpecialDayModel> lst = rp.wLst.Where(result => result.wStartDate.Date <= item.Date && item.Date <= result.wEndDate.Date).Select(group => new SpecialDayModel { Color = group.wColorRGB, Date = item.Date, Title = group.wName }).ToList();
                    item.SpecialDay.AddRange(lst);
                }
            }
        }

        private GetDeptRoomCalendarSummaryRp LoadCalendarSummary(long? hotelRid) {
            var _rt = new GetDeptRoomCalendarSummaryRt {
                pDept = this.__deptCd ?? (LoginInfo.wDept != "Room" ? "DEVELOP" : "ROOM"),
                pHotelRid = hotelRid ?? -1,
                pStartDate = this.Dates != null && this.Dates.Count > 0 ? this.Dates[0].Date : DateTime.Now.Date,
                pEndDate = this.Dates != null && this.Dates.Count > 0 ? this.Dates[this.Dates.Count() - 1].Date : DateTime.Now.Date,
            };
            return this.__bookingRepositoty.GetDeptRoomCalendarSummary(_rt);
        }

        private void LoadCalendarSummaryCallback(GetDeptRoomCalendarSummaryRp rp) {
            if (rp != null && rp.wLst?.Count() > 0) {
                foreach (var item in this.Dates) {
                    //清空原來的數據
                    item.Schedule.AllotmentRoomAmt = 0;
                    item.Schedule.RequestRoomAmt = 0;
                    item.Schedule.ProvidedRoomAmt = 0;
                    //item.SpecialDay.Clear();

                    foreach (var result in rp.wLst) {
                        if (item.Date == result.wDate) {
                            item.Schedule.AllotmentRoomAmt += result.wAllotmentQty ?? 0;
                            item.Schedule.RequestRoomAmt += result.wRequestCount;
                            item.Schedule.ProvidedRoomAmt += result.wCompletedCount;
                        }
                    }
                }
            }
        }
    }
}
