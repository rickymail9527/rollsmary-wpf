using CRM.Booking.BookingService;
using CRM.Booking.Model;
using CRM.Booking.Service;
using Microstar.Navigator.MvvmSharp;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using System;
using System.Collections.ObjectModel;
using System.ComponentModel;
using System.Linq;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;

namespace CRM.Booking.ViewModel.DeptRequestRoom {
    public sealed class CalendarViewModel : RollsMary.Base.ViewModel.MvvmObserver {
        private bool __isUpdating;
        private bool __isInitial = true;
        private string __deptCd;
        private BackgroundWorker __bgWorker;
        private IBookingRepository __repositoty;

        private bool __canShowBusyCtrl = true;
        public bool CanShowBusyCtrl {
            get { return __canShowBusyCtrl; }
            set { this.SetValue(ref __canShowBusyCtrl, value); }
        }

        private CalendarMode __displayMode = CalendarMode.Month;
        public CalendarMode DisplayMode {
            get { return __displayMode; }
            set { this.SetValue(ref __displayMode, value); }
        }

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

        private int? __selectedYearOrMonth;
        public int? SelectedYearOrMonth {
            get { return __selectedYearOrMonth; }
            set { this.SetValue(ref __selectedYearOrMonth, value); }
        }

        private ObservableCollection<int> __yearOrMonths;
        public ObservableCollection<int> YearOrMonths {
            get { return __yearOrMonths ?? (__yearOrMonths = new ObservableCollection<int>(new int[12])); }
        }

        private ObservableCollection<CalendarModel> __dates;
        public ObservableCollection<CalendarModel> Dates {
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

        private long __oldSelectedEventRid;
        private long __selectedEventRid;
        public long SelectedEventRid {
            get { return __selectedEventRid; }
            private set { this.SetValue(ref __selectedEventRid, value); }
        }

        private Option __selectedRegion;
        public Option SelectedRegigon {
            get { return __selectedRegion; }
            private set { this.SetValue(ref __selectedRegion, value); }
        }

        private Option __hotelType;
        public Option SelectedHotelType {
            get { return __hotelType; }
            private set { this.SetValue(ref __hotelType, value); }
        }

        private Option __selectedHotel;
        public Option SelectedHotel {
            get { return __selectedHotel; }
            private set { this.SetValue(ref __selectedHotel, value); }
        }

        private Option __selectedRoom;
        public Option SelectedRoom {
            get { return __selectedRoom; }
            private set { this.SetValue(ref __selectedRoom, value); }
        }

        private ICommand __changeYearOrMonthCommand;
        public ICommand ChangeYearOrDecadeCommand {
            get {
                return __changeYearOrMonthCommand ?? (__changeYearOrMonthCommand = new Command<int>(yearOrMonth => {
                    switch (this.DisplayMode) {
                        case CalendarMode.Decade:
                            this.YearMonth = new DateTime(yearOrMonth, 1, 1);
                            this.DisplayMode = CalendarMode.Year;
                            this.UpdateCalendar(this.YearMonth, CalendarMode.Year);
                            break;
                        case CalendarMode.Year:
                            this.YearMonth = new DateTime(this.YearMonth.Year, yearOrMonth, 1);
                            this.DisplayMode = CalendarMode.Month;
                            this.UpdateCalendar(this.YearMonth, CalendarMode.Month);
                            this.LoadData();
                            break;
                        default:
                            break;
                    }
                }));
            }
        }

        public CalendarViewModel() : this(DateTime.Today.Year, DateTime.Today.Month) { }

        public CalendarViewModel(int year, int month) {
            this.__repositoty = new BookingRepository();

            this.MinYearMonth = new DateTime(1900, 1, 1);
            this.MaxYearMonth = new DateTime(2099, 12, 1);
            this.SystemDate = DateTime.Now.Date;
            // 在此处初始化Calendar，不要放在OnLoaded
            this.SetYearMonth(year, month);
        }

        public void OnLoaded(object sender, RoutedEventArgs e) {

        }

        public void SetRequestDepartment(string deptCd) {
            if (deptCd != this.__deptCd) {
                this.__deptCd = deptCd;
                if (!this.__isInitial)
                    this.LoadData();
            }
        }

        public void SetEvent(long eventRid) {
            this.SelectedEventRid = eventRid;
        }

        public void SetHotelRegion(Option region) {
            this.SelectedRegigon = region;
        }

        public void SetHotelType(Option hotelType) {
            this.SelectedHotelType = hotelType;
        }

        public void SetRequestHotelRoom(Option hotel, Option roomType) {
            if (hotel != null && this.SelectedHotel?.KeyID != hotel.KeyID) {
                this.SelectedHotel = hotel;
                this.SelectedRoom = roomType;
                // 首次加載
                this.LoadData();
            }
        }

        public void ChangeDisplayMode() {
            var _displayModel = this.DisplayMode + 1;
            if (Enum.IsDefined(typeof(CalendarMode), _displayModel)) {
                this.DisplayMode = _displayModel;
                this.UpdateCalendar(this.YearMonth, _displayModel);
            }
        }

        public void AddYearMonths(int value) {
            switch (this.DisplayMode) {
                case CalendarMode.Month:
                    if (!__isUpdating) {
                        this.YearMonth = this.YearMonth.AddMonths(value);
                        this.UpdateCalendar(this.YearMonth, CalendarMode.Month);
                        this.LoadData();
                    }
                    break;
                case CalendarMode.Year:
                    this.YearMonth = this.YearMonth.AddYears(value);
                    this.UpdateCalendar(this.YearMonth, CalendarMode.Year);
                    break;
                case CalendarMode.Decade:
                    this.UpdateCalendar(new DateTime(value > 0 ? this.YearOrMonths.Last() : this.YearOrMonths.First(), 1, 1), CalendarMode.Decade);
                    break;
            }
        }

        public void Calendar_SelectionChanged(object sender, SelectionChangedEventArgs e) {
            if (this.SelectedScheduleDate != null && (this.SelectedScheduleDate.Date.Year != this.YearMonth.Year || this.SelectedScheduleDate.Date.Month != this.YearMonth.Month)) {
                if (!__isUpdating) {
                    this.YearMonth = new DateTime(this.SelectedScheduleDate.Date.Year, this.SelectedScheduleDate.Date.Month, 1);
                    this.UpdateCalendar(this.YearMonth, CalendarMode.Month);
                    this.LoadData();
                }
            }
        }

        public void SetYearMonth(int year, int month, DateTime? defaultDate = null) {
            bool _shouldUpdateData = this.SelectedEventRid != this.__oldSelectedEventRid;

            if (year < this.MinYearMonth.Year || year > this.MaxYearMonth.Year)
                throw new ArgumentOutOfRangeException($"Invalid year which must between {this.MinYearMonth.Year} and {this.MaxYearMonth.Year}.");

            if (month < 1 || month > 12)
                throw new ArgumentOutOfRangeException("Invalid month which must between 1 and 12.");

            if (!__isUpdating && (defaultDate == null || defaultDate != this.SelectedDate)) {
                // 年或月不一樣，更新數據
                if ((this.YearMonth.Year != year || this.YearMonth.Month != month)) {
                    this.YearMonth = new DateTime(year, month, 1);
                    this.SelectedDate = defaultDate;
                    this.UpdateCalendar(this.YearMonth, CalendarMode.Month);

                    _shouldUpdateData = true;
                } else {
                    this.SelectedScheduleDate = this.Dates.FirstOrDefault(item => item.Date == defaultDate?.Date);
                }
            }

            this.__oldSelectedEventRid = this.SelectedEventRid;
            if (!this.__isInitial && _shouldUpdateData)
                this.LoadData();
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
            var startYear = yearMonth.AddYears(-(yearMonth.Year % 10 + 1));
            for (int i = 0; i < this.YearOrMonths.Count; i++)
                this.YearOrMonths[i] = startYear.AddYears(i).Year;

            this.SelectedYearOrMonth = this.YearOrMonths.IndexOf(this.SystemDate.Year);
        }

        private void UpdateYear() {
            for (int i = 0; i < this.YearOrMonths.Count; i++)
                this.YearOrMonths[i] = i + 1;

            this.SelectedYearOrMonth = this.YearOrMonths.IndexOf(this.SystemDate.Year == this.YearMonth.Year ? this.SystemDate.Month : -1);
        }

        private void UpdateMonth(DateTime yearMonth) {
            __isUpdating = true;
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

            // 此處要用update的方式，否則界面更新時看起來會一閃閃
            if (this.Dates?.Count > 0) {
                while (this.Dates.Count > dateTimes.Length) {
                    this.Dates.RemoveAt(this.Dates.Count - 1);
                }

                for (int i = 0; i < dateTimes.Length; i++) {
                    if (i < this.Dates.Count) {
                        this.Dates[i].YearMonth = yearMonth;
                        this.Dates[i].Date = dateTimes[i].Date;

                        this.Dates[i].SpecialDay.Clear();
                        this.Dates[i].Schedule.AllotmentRoomAmt = 0;
                        this.Dates[i].Schedule.RequestRoomAmt = 0;
                        this.Dates[i].Schedule.CompletedRoomAmt = 0;
                    } else {
                        this.Dates.Add(new CalendarModel(yearMonth) { Date = dateTimes[i].Date });
                    }
                }
            } else {
                this.Dates = new ObservableCollection<CalendarModel>(dateTimes.Select(date => new CalendarModel(yearMonth) { Date = date.Date }));
            }

            if (this.SelectedDate == null)
                this.SelectedScheduleDate = this.Dates.FirstOrDefault(item => item.Date == DateTime.Now.Date && item.Date.Month == yearMonth.Month) ?? this.Dates.FirstOrDefault(item => item.Date == dt);
            else
                this.SelectedScheduleDate = this.Dates.FirstOrDefault(item => item.Date == this.SelectedDate) ?? (this.Dates.FirstOrDefault(item => item.Date == DateTime.Now.Date && item.Date.Month == yearMonth.Month) ?? this.Dates.FirstOrDefault(item => item.Date == dt));

            __isUpdating = false;
        }

        public void LoadData(DateTime[] dateLst) {
            if (this.Dates?.Count > 0 && dateLst?.Length > 0) {
                // 如果要更新的日期在當前Calendar中有顯示才Update
                if (this.Dates.Any(item => dateLst.Any(date => date.Date == item.Date.Date))) {
                    Application.Current.Dispatcher.BeginInvoke(new Action(() => this.LoadData(false)));
                }
            }

        }

        public void LoadData(bool IsBusy = true) {
            GetDeptRoomCalendarSummaryRp _calendarSummaryRp = null;
            GetEventCalendarSummaryRp _eventSummaryRp = null;

            this.IsBusy = IsBusy;

            this.__bgWorker?.CancelAsync();
            this.__bgWorker = BgWorker.DoWork(
                () => {
                    Parallel.Invoke(
                        () => _calendarSummaryRp = this.LoadCalendarSummary(this.__deptCd, this.SelectedRegigon?.Key, this.SelectedHotelType?.Key, this.SelectedHotel?.KeyID, this.SelectedRoom?.KeyID, this.SelectedEventRid, this.Dates.First().Date.Date, this.Dates.Last().Date.Date),
                        () => _eventSummaryRp = this.LoadEventLstForCalendar()
                    );
                },
                () => {
                    this.LoadCalendarSummaryCallback(_calendarSummaryRp);
                    this.LoadEventLstForCalendarCallback(_eventSummaryRp);

                    this.__isInitial = false;
                    this.IsBusy = false;
                },
                e => {
                    this.IsBusy = false;

                    ShowMessage(DialogType.Error, e.Message);
                });
        }

        private GetEventCalendarSummaryRp LoadEventLstForCalendar() {
            var _rt = new GetEventCalendarSummaryRt {
                pDeptCd = this.__deptCd,
                pStartDate = this.Dates.FirstOrDefault()?.Date ?? DateTime.Now.Date,
                pEndDate = this.Dates.LastOrDefault()?.Date ?? DateTime.Now.Date,
                pType = "MD",
                bIp = LoginInfo.wCurrentIp
            };
            return this.__repositoty.GetEventCalendarSummary(_rt);
        }

        private void LoadEventLstForCalendarCallback(GetEventCalendarSummaryRp rp) {
            if (rp?.wLst?.Length > 0) {
                this.Dates.Foreach(item => {
                    var lst = rp.wLst.Where(result => item.Date >= result.wStartDate.Date && item.Date <= result.wEndDate.Date);
                    item.SpecialDay.Clear();
                    item.SpecialDay.AddRange(lst.Select(result => new SpecialDayModel { Date = item.Date, Title = result.wName, Color = result.wColorRGB }));
                });
            } else {
                this.Dates.Foreach(item => item.SpecialDay.Clear());
            }
        }

        private GetDeptRoomCalendarSummaryRp LoadCalendarSummary(string pDeptCd, string pRegionCd, string pHotelType, long? pHotelRid, long? pRoomRid, long? pEventRid, DateTime pStartDate, DateTime pEndDate) {
            var _filterParams = string.Empty;
            _filterParams += string.IsNullOrWhiteSpace(pDeptCd) ? string.Empty : $"pDeptCd=\"{pDeptCd}\" ";
            _filterParams += string.IsNullOrWhiteSpace(pRegionCd) ? string.Empty : $"pRegionCd=\"{pRegionCd}\" ";
            _filterParams += string.IsNullOrWhiteSpace(pHotelType) ? string.Empty : $"pHotelType=\"{pHotelType}\" ";
            _filterParams += pHotelRid.GetValueOrDefault(0) <= 0 ? string.Empty : $"pHotelRid=\"{pHotelRid}\" ";
            _filterParams += pRoomRid.GetValueOrDefault(0) <= 0 ? string.Empty : $"pRoomRid=\"{pRoomRid}\" ";
            _filterParams += pEventRid.GetValueOrDefault(0) <= 0 ? string.Empty : $"pEventRid=\"{pEventRid}\" ";
            _filterParams += $"pStartDate=\"{pStartDate.ToString("yyyy-MM-dd")}\" ";
            _filterParams += $"pEndDate=\"{pEndDate.ToString("yyyy-MM-dd")}\" ";

            var _rt = new GetDeptRoomCalendarSummaryRt {
                pFilterXML = $"<Filter {_filterParams} />",
                pLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            return this.__repositoty.GetDeptRoomCalendarSummary(_rt);
        }

        private void LoadCalendarSummaryCallback(GetDeptRoomCalendarSummaryRp rp) {
            if (rp?.wLst?.Length > 0) {
                this.Dates.Foreach(item => {
                    var result = rp.wLst.FirstOrDefault(x => x.wDate == item.Date);
                    if (result != null) {
                        item.Schedule.AllotmentRoomAmt = result.wAllotmentQty.GetValueOrDefault(0);
                        item.Schedule.RequestRoomAmt = result.wRequestCount.GetValueOrDefault(0);
                        item.Schedule.CompletedRoomAmt = result.wCompleteCount.GetValueOrDefault(0);
                    }
                });
            }
        }
    }
}
